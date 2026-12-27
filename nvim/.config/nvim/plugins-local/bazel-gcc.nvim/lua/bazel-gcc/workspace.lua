-- Bazel workspace discovery, `bazel info`, and file -> label mapping.
local config = require("bazel-gcc.config")

local M = {}
local uv = vim.uv

M.markers = { "MODULE.bazel", "WORKSPACE.bazel", "WORKSPACE", "REPO.bazel" }

---@type table<string, table> root -> workspace state
M.by_root = {}

function M.realpath(path)
	return uv.fs_realpath(path) or vim.fs.normalize(path)
end

local function exists(path)
	return uv.fs_stat(path) ~= nil
end
M.exists = exists

local function relpath(root, path)
	if path == root then
		return ""
	end
	if path:sub(1, #root + 1) == root .. "/" then
		return path:sub(#root + 2)
	end
end
M.relpath = relpath

--- True when path lies inside a Bazel output base (<output_base>/external/<repo>/...,
--- execroot, bazel-out). An output base holds both "execroot" and "external".
local output_base_cache = {} -- directory -> boolean (M.get runs on every clangd publish)
local function in_output_base(path)
	local start = vim.fs.dirname(path)
	if output_base_cache[start] == nil then
		local found = false
		for dir in vim.fs.parents(path) do
			if exists(dir .. "/execroot") and exists(dir .. "/external") then
				found = true
				break
			end
		end
		output_base_cache[start] = found
	end
	return output_base_cache[start]
end

--- Workspace for an absolute file path (or nil when the file is not in a Bazel workspace).
function M.get(path)
	if not path or path == "" then
		return nil
	end
	path = M.realpath(path)
	-- Headers of external repos open here (clangd resolves the `external` symlink). Any
	-- marker found from such a path is not the user's workspace. Running `bazel ... //...`
	-- from there would crawl Bazel's output tree.
	if in_output_base(path) then
		return nil
	end
	-- Nested list = equal priority: the nearest directory containing any marker wins.
	local root = vim.fs.root(path, { M.markers })
	if not root then
		return nil
	end
	root = M.realpath(root)
	local rel = relpath(root, path)
	-- Ignore Bazel's own output trees and external repos linked into the workspace.
	if rel and (rel:match("^bazel%-") or rel:match("^external/")) then
		return nil
	end
	local ws = M.by_root[root]
	if not ws then
		ws = {
			root = root,
			name = vim.fs.basename(root),
			info = nil, -- { execution_root, output_base }
			info_waiters = nil,
			owners = {}, -- file -> { targets }
			running = nil, -- vim.SystemObj of the current build
			pending = nil, -- set of targets for the next build
			last = nil, -- summary of the last build
		}
		M.by_root[root] = ws
	end
	return ws
end

-- Hand the result of `bazel info` to every queued caller.
local function release_info_waiters(ws, info, err)
	local waiters = ws.info_waiters
	ws.info_waiters = nil
	for _, w in ipairs(waiters) do
		w(info, err)
	end
end

--- Run `bazel info` once per workspace; calls cb(info|nil, err) on the main loop.
function M.info(ws, cb)
	if ws.info then
		return cb(ws.info)
	end
	if ws.info_waiters then
		table.insert(ws.info_waiters, cb)
		return
	end
	ws.info_waiters = { cb }
	local cmd = config.bazel("info", { "execution_root", "output_base" })
	-- vim.system throws when the executable cannot be spawned; release the waiters
	-- so later calls retry instead of queueing forever.
	local ok, spawn_err = pcall(vim.system, cmd, { cwd = ws.root, text = true }, function(res)
		vim.schedule(function()
			local info, err = {}, nil
			if res.code == 0 then
				for line in res.stdout:gmatch("[^\n]+") do
					local k, v = line:match("^(%S+): (.+)$")
					if k then
						info[k] = v
					end
				end
			end
			if not info.execution_root then
				info, err = nil, ("bazel info failed: %s"):format(vim.trim(res.stderr or ""))
			end
			ws.info = info
			release_info_waiters(ws, info, err)
		end)
	end)
	if not ok then
		release_info_waiters(ws, nil, ("cannot run %s: %s"):format(cmd[1], spawn_err))
	end
end

--- Nearest package (directory with a BUILD file) for a file; returns pkg, name.
function M.package_of(ws, file)
	file = M.realpath(file)
	local dir = vim.fs.dirname(file)
	while dir and relpath(ws.root, dir) do
		if exists(dir .. "/BUILD.bazel") or exists(dir .. "/BUILD") then
			return relpath(ws.root, dir), relpath(dir, file)
		end
		if dir == ws.root then
			break
		end
		dir = vim.fs.dirname(dir)
	end
end

--- Source label of a file, e.g. //lib:greet.cc (nil outside any package).
function M.label(ws, file)
	local pkg, name = M.package_of(ws, file)
	if pkg then
		return ("//%s:%s"):format(pkg, name), pkg
	end
end

--- Directories under the workspace that `//...` should not enter, but that are not in
--- .bazelignore yet: Bazel's output tree when it lives inside the workspace, and nested
--- Bazel modules / workspaces (e.g. git submodules with their own MODULE.bazel). Bazel loads
--- both as packages of the main repo, and their labels then fail to resolve.
--- Returns workspace-relative paths, sorted.
function M.ignore_suggestions(ws)
	local ignored = {}
	local f = io.open(ws.root .. "/.bazelignore")
	if f then
		for line in f:lines() do
			line = vim.trim(line):gsub("/+$", "")
			if line ~= "" and not line:match("^#") then
				ignored[line] = true
			end
		end
		f:close()
	end
	local function is_ignored(rel)
		for dir in pairs(ignored) do
			if rel == dir or vim.startswith(rel, dir .. "/") then
				return true
			end
		end
		return false
	end

	local found = {}
	-- Output user root (<user_root>/<hash> is the output base, <user_root>/install sits next to it).
	local ob = ws.info and ws.info.output_base
	local user_root = ob and relpath(ws.root, M.realpath(vim.fs.dirname(ob)))
	if user_root and user_root ~= "" and not is_ignored(user_root) then
		table.insert(found, user_root)
	end

	local markers = {}
	for _, m in ipairs(M.markers) do
		markers[m] = true
	end
	local function walk(dir, rel, depth)
		for name, type in vim.fs.dir(dir) do
			local sub = rel == "" and name or rel .. "/" .. name
			if type == "directory" and depth < 8 and not name:match("^%.") and not name:match("^bazel%-")
				and name ~= "node_modules" and sub ~= user_root and not is_ignored(sub) then
				local nested = false
				for m in pairs(markers) do
					if exists(dir .. "/" .. name .. "/" .. m) then
						nested = true
						break
					end
				end
				if nested then
					table.insert(found, sub) -- whole nested module; do not descend
				else
					walk(dir .. "/" .. name, sub, depth + 1)
				end
			end
		end
	end
	walk(ws.root, "", 1)
	table.sort(found)
	return found
end

function M.is_build_file(path)
	local base = vim.fs.basename(path)
	return base == "BUILD" or base == "BUILD.bazel" or base == "MODULE.bazel" or base == "WORKSPACE"
		or base == "WORKSPACE.bazel" or base:match("%.bzl$") ~= nil
end

--- Map a path printed by GCC / Bazel (usually execroot-relative) to a real file path.
function M.resolve(ws, p)
	p = p:gsub("^.-/sandbox/[^/]+/%d+/execroot/[^/]+/", "") -- path inside a sandbox
	p = p:gsub("^/proc/self/cwd/", "")
	if p:sub(1, 1) == "/" then
		return M.realpath(p)
	end
	p = p:gsub("^%./", "")
	local in_ws = ws.root .. "/" .. p
	if exists(in_ws) then
		return M.realpath(in_ws)
	end
	local execroot = ws.info and ws.info.execution_root
	if execroot and exists(execroot .. "/" .. p) then
		return M.realpath(execroot .. "/" .. p)
	end
	return vim.fs.normalize(in_ws)
end

return M
