return {
    {
        "zbirenbaum/copilot.lua",
        cmd = "Copilot",
        event = "InsertEnter",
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
