return {
    "dlyongemallo/diffview-plus.nvim",
    version = "*",
    config = function()
        local actions = require("diffview.actions")

        -- Slash-fill character for empty diff padding lines (the //// bars).
        -- Diff colours are managed in colors.lua alongside the colorscheme so
        -- they stay in sync when switching themes.
        vim.opt.fillchars:append({ diff = "/" })

        require("diffview").setup({
            view = {
                cycle_layouts = {
                    default      = { "diff2_horizontal", "diff1_inline" },
                    file_history = { "diff2_horizontal", "diff1_inline" },
                },
                inline = {
                    style                = "unified",
                    deletion_highlight   = "text",
                    deletion_treesitter  = true,
                    fold_unchanged       = false,
                },
            },
            keymaps = {
                view       = { { "n", "<C-x>i", actions.cycle_layout, { desc = "Toggle inline diff" } } },
                file_panel = { { "n", "<C-x>i", actions.cycle_layout, { desc = "Toggle inline diff" } } },
            },
        })

        vim.keymap.set("n", "<leader>go", "<cmd>DiffviewOpen<cr>")
        vim.keymap.set("n", "<leader>gc", "<cmd>DiffviewClose<cr>")
    end,
}
