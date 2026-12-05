-- snacks.nvim: one spec for every UI piece (input, picker, terminal, notifier, toggle, win).
-- image stays off while image.nvim is active (two image plugins = duplicate placements).
return {
    {
        "folke/snacks.nvim",
        priority = 1000,
        lazy = false,
        init = function()
            vim.g.snacks_animate = false -- nothing animates (tmux redraw rule)
        end,
        ---@type snacks.Config
        opts = {
            input = { enabled = true },
            picker = { enabled = true },
            terminal = {},
            notifier = {
                enabled = true,
                style = "minimal",
                timeout = 2500,
                refresh = 200, -- default 50 ms = a 20 Hz idle timer once first used
            },
            toggle = {},
            win = {},
        },
    },
}
