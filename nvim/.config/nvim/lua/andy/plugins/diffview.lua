return {
    "dlyongemallo/diffview-plus.nvim",
    version = "*",
	config = function()
        local actions = require("diffview.actions")
        require("diffview").setup(
            {
                view = {
                    cycle_layouts = {
                        default = {"diff2_horizontal", "diff1_inline"},
                        file_history = {"diff2_horizontal", "diff1_inline"},
                    },
                    inline = {
                        style = "unified", -- or 'unified'
                        deletion_highlight = "text", -- unified: "text" | "full-width" | "hanging"
                        deletion_treesitter = true,
                        fold_unchanged = false,
                    },
                },
                keymaps = {
                    view = {{ "n", "<C-x>i", actions.cycle_layout, {desc = "Toggle inline diff"}}},
                    file_panel = {{ "n", "<C-x>i", actions.cycle_layout, {desc = "Toggle inline diff"}}},
                },
            }
        )
		vim.keymap.set("n", "<leader>go", "<cmd>DiffviewOpen<cr>")
		vim.keymap.set("n", "<leader>gc", "<cmd>DiffviewClose<cr>")
		-- if Diffview open, close with same command
	end,
}
