function ColorMyPencils(color)
	color = color or "rose-pine"
	vim.cmd.colorscheme(color)

	vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
	vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
end

-- return {
--     {
--         "folke/tokyonight.nvim",
--         config = function()
--             require("tokyonight").setup({
--                 -- your configuration comes here
--                 -- or leave it empty to use the default settings
--                 style = "storm", -- The theme comes in three styles, `storm`, `moon`, a darker variant `night` and `day`
--                 transparent = true, -- Enable this to disable setting the background color
--                 terminal_colors = true, -- Configure the colors used when opening a `:terminal` in Neovim
--                 styles = {
--                     -- Style to be applied to different syntax groups
--                     -- Value is any valid attr-list value for `:help nvim_set_hl`
--                     comments = { italic = false },
--                     keywords = { italic = false },
--                     -- Background styles. Can be "dark", "transparent" or "normal"
--                     sidebars = "dark", -- style for sidebars, see below
--                     floats = "dark", -- style for floating windows
--                 },
--             })
--
--         vim.cmd.colorscheme("tokyonight")
--         end
--     }
-- }
--
-- return {
-- 	{
-- 		"folke/tokyonight.nvim",
-- 		config = function()
-- 			require("tokyonight").setup({
-- 				-- your configuration comes here
-- 				-- or leave it empty to use the default settings
-- 				style = "storm", -- The theme comes in three styles, `storm`, `moon`, a darker variant `night` and `day`
-- 				transparent = true, -- Enable this to disable setting the background color
-- 				terminal_colors = true, -- Configure the colors used when opening a `:terminal` in Neovim
-- 				styles = {
-- 					-- Style to be applied to different syntax groups
-- 					-- Value is any valid attr-list value for `:help nvim_set_hl`
-- 					comments = { italic = false },
-- 					keywords = { italic = false },
-- 					-- Background styles. Can be "dark", "transparent" or "normal"
-- 					sidebars = "dark", -- style for sidebars, see below
-- 					floats = "dark", -- style for floating windows
-- 				},
-- 			})
--
-- 			vim.cmd.colorscheme("tokyonight")
-- 		end,
-- 	},
-- }

-- Nordic Theme --
-- return {
-- 	"AlexvZyl/nordic.nvim",
-- 	lazy = false,
-- 	priority = 1000,
-- 	config = function()
-- 		require("nordic").load()
-- 	end,
-- }
--     "rose-pine/neovim",
-- return {
-- 	"rose-pine/neovim",
-- 	name = "rose-pine",
-- 	config = function()
-- 		require("rose-pine").setup({
-- 			disable_background = true,
-- 			styles = {
-- 				italic = false,
-- 			},
-- 		})
--
-- 		vim.cmd("colorscheme rose-pine")
--
-- 		ColorMyPencils()
-- 	end,
-- }
--
-- return {
-- 	"RostislavArts/naysayer.nvim",
-- 	priority = 1000,
-- 	lazy = false,
-- 	config = function()
-- 		vim.cmd.colorscheme("naysayer")
-- 	end,
-- }

-- return {
-- 	"maxmx03/solarized.nvim",
-- 	lazy = false,
-- 	priority = 1000,
-- 	---@type solarized.config
-- 	opts = {},
-- 	config = function(_, opts)
-- 		vim.o.termguicolors = true
-- 		vim.o.background = "dark"
-- 		require("solarized").setup(opts)
-- 		vim.cmd.colorscheme("solarized")
-- 	end,
-- }

-- return {
-- 	"scottmckendry/cyberdream.nvim",
-- 	lazy = false,
-- 	priority = 1000,
-- 	config = function()
-- 		require("cyberdream").setup({
-- 			transparent = false, -- Enable transparent background
-- 			styles = {
-- 				comments = { italic = false }, -- Disable italic for comments
-- 				keywords = { italic = false }, -- Disable italic for keywords
-- 			},
-- 			-- Add any other configuration options here
-- 		})
-- 		vim.cmd("colorscheme cyberdream")
-- 	end,
-- }

-- Neosolarized
-- return {
-- 	"Tsuzat/Neosolarized.nvim",
-- 	lazy = false,
-- 	priority = 1000,
--
-- 	config = function()
-- 		require("NeoSolarized").setup({
-- 			transparent = false, -- Enable transparent background
--
-- 			styles = {
-- 				comments = { italic = false }, -- Disable italic for comments
-- 				keywords = { italic = false }, -- Disable italic for keywords
-- 			},
-- 			-- Add any other configuration options here
-- 		})
-- 		vim.cmd("colorscheme NeoSolarized")
-- 	end,
-- }
--     "rose-pine/neovim",
-- {
--     name = "rose-pine",
--     config = function()
--         require('rose-pine').setup({
--             disable_background = true,
--             styles = {
--                 italic = false,
--             },
--         })
--
--         vim.cmd("colorscheme rose-pine")
--
--         ColorMyPencils()
--     end
-- },
--
-- }

return {
	"thimc/gruber-darker.nvim",
	config = function()
		local bg = "#011628"
		local bg_2 = "#000233"
		local bg_dark = "#011423"
		local bg_dark_2 = "#011100"
		local bg_highlight = "#143652"
		local bg_search = "#0A64AC"
		local bg_visual = "#275378"
		local fg = "#CBE0F0"
		local fg_dark = "#B4D0E9"
		local fg_gutter = "#627E97"
		local border = "#547998"

		require("gruber-darker").setup({
			-- OPTIONAL
			transparent = false, -- removes the background
			-- underline = false, -- disables underline fonts
			-- bold = false, -- disables bold fonts
			on_colors = function(colors)
				colors.bg = bg_2
				colors.bg_dark = bg_dark_2
				colors.bg_float = bg_dark
				colors.bg_highlight = bg_highlight
				colors.bg_popup = bg_dark
				colors.bg_search = bg_search
				colors.bg_sidebar = bg_dark
				colors.bg_statusline = bg_dark
				colors.bg_visual = bg_visual
				colors.border = border
				colors.fg = fg
				colors.fg_dark = fg_dark
				colors.fg_float = fg
				colors.fg_gutter = fg_gutter
				colors.fg_sidebar = fg_dark
                colors.VertSplit = border
			end,
		})

		-- setup ColorScheme autocommand for Diff highlights
				local function apply_diff_highlights(name)
					local hl = vim.api.nvim_set_hl
					name = name or vim.g.colors_name or ""
					if name == "gruber-darker" then
						-- Palette for the very dark gruber-darker bg (#000233).
						--
						-- Inline diff (unified style) uses these groups as follows:
						--   DiffDelete  → virt_lines echoing the old content above a changed line
						--   DiffChange  → line backdrop on the changed (new) line
						--   DiffText    → char-level overlay on the specific new chars
						--                 (DiffviewDiffTextInline derives its bg from here;
						--                  fg is stripped so treesitter colours compose through)
						--   DiffAdd     → pure-addition line highlight
						--
						-- The key contrast pair is DiffChange vs DiffText: they must be
						-- visually distinct or the char-level overlay disappears.
						hl(0, "DiffAdd",    { bg = "#1a3a22", fg = "#a0d4a8" })          -- added lines    – dark forest green
						hl(0, "DiffDelete", { bg = "#6b1f2a", fg = "#ffb3b8" })          -- deleted / old echo – saturated crimson, clearly distinct from the grey CursorLine
						hl(0, "DiffChange", { bg = "#121b2b", fg = fg })                 -- changed line   – very dark slate, kept dim so the changed chars pop
						hl(0, "DiffText",   { bg = "#2e7d3e", fg = "#c8ffd2", bold = true }) -- changed chars  – bright green, high contrast against the backdrop
						hl(0, "DiffTextAdd", { link = "DiffText" })
					elseif name:match("catppuccin") or name == "catppuccin" then
						hl(0, "DiffAdd", { bg = "#26332a", fg = "#A6E3A1" })
						hl(0, "DiffChange", { bg = "#263244", fg = "#89B4FA" })
						hl(0, "DiffDelete", { bg = "#3b2026", fg = "#F38BA8" })
						hl(0, "DiffText", { bg = "#4b2c38", fg = "#F5D0A9", bold = true })
						hl(0, "DiffTextAdd", { link = "DiffText" })
					elseif name:match("tokyonight") or name == "tokyonight" then
						hl(0, "DiffAdd", { bg = "#12333b", fg = "#B8D9F2" })
						hl(0, "DiffChange", { bg = "#26303a", fg = "#A6B8F5" })
						hl(0, "DiffDelete", { bg = "#3b1520", fg = "#F38BA8" })
						hl(0, "DiffText", { bg = "#264a5a", fg = "#CFE6FF", bold = true })
						hl(0, "DiffTextAdd", { link = "DiffText" })
					else
						-- sensible defaults and links
						hl(0, "DiffAdd", { bg = "#203225", fg = "#BCEBC5" })
						hl(0, "DiffChange", { bg = "#2a2a36", fg = "#C0C8F5" })
						hl(0, "DiffDelete", { bg = "#40262a", fg = "#F2B8C6" })
						hl(0, "DiffText", { bg = "#334b4c", fg = "#EAF6FF", bold = true })
						hl(0, "DiffTextAdd", { link = "DiffText" })
					end
					-- diffview derives DiffviewDiffTextInline from DiffText on its own
					-- ColorScheme autocmd, which can run before this function. Re-derive
					-- so the inline overlay never keeps a stale colour.
					if package.loaded["diffview.hl"] then
						pcall(require("diffview.hl").update_diff_hl)
					end
				end
				-- create autocommand so it updates when colorscheme changes
				vim.api.nvim_create_autocmd("ColorScheme", {
					callback = function()
						apply_diff_highlights(vim.g.colors_name)
					end,
				})
				-- apply for current scheme immediately
				apply_diff_highlights(vim.g.colors_name)
		
				vim.cmd.colorscheme("gruber-darker")

	end,
}
-- return {
-- 	"folke/tokyonight.nvim",
-- 	config = function()
-- 		require("tokyonight").setup({
-- 			-- your configuration comes here
-- 			-- or leave it empty to use the default settings
-- 			style = "storm", -- The theme comes in three styles, `storm`, `moon`, a darker variant `night` and `day`
-- 			transparent = true, -- Enable this to disable setting the background color
-- 			terminal_colors = true, -- Configure the colors used when opening a `:terminal` in Neovim
-- 			styles = {
-- 				-- Style to be applied to different syntax groups
-- 				-- Value is any valid attr-list value for `:help nvim_set_hl`
-- 				comments = { italic = false },
-- 				keywords = { italic = false },
-- 				-- Background styles. Can be "dark", "transparent" or "normal"
-- 				sidebars = "dark", -- style for sidebars, see below
-- 				floats = "dark", -- style for floating windows
-- 			},
-- 		})
--
-- 		--vim.cmd.colorscheme("tokyonight")
-- 	end,
-- }
--
-- return
-- { "catppuccin/nvim", name = "catppuccin", priority = 1000 }
--
-- }
