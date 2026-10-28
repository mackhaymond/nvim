return {
    {
        "zbirenbaum/copilot.lua",
        cmd = "Copilot",
        event = "InsertEnter",
        init = function()
            -- hide the ghost text while blink's menu is open, so <C-l> means one thing
            vim.api.nvim_create_autocmd("User", {
                pattern = "BlinkCmpMenuOpen",
                callback = function() vim.b.copilot_suggestion_hidden = true end,
            })
            vim.api.nvim_create_autocmd("User", {
                pattern = "BlinkCmpMenuClose",
                callback = function() vim.b.copilot_suggestion_hidden = false end,
            })
        end,
        opts = {
            -- grey ghost text as you type; <C-l> accepts it (wired in blink's
            -- keymap, lua/plugins/lsp.lua), <C-]> dismisses
            suggestion = {
                enabled = true,
                auto_trigger = true,
                keymap = {
                    accept = false,
                    next = "<M-]>",
                    prev = "<M-[>",
                    dismiss = "<C-]>",
                },
            },
            panel = { enabled = false },
        },
    },

    {
        "AndreM222/copilot-lualine",
        dependencies = { "zbirenbaum/copilot.lua" },
    },
}
