return {
    -- Copilot next edit suggestions. The copilot language server comes from
    -- Mason; lsp_setup.lua decides which buffers it attaches to.
    {
        "folke/sidekick.nvim",
        event = "VeryLazy",
        opts = {},
        keys = {
            {
                "<Tab>",
                function()
                    local nes = require("sidekick.nes")
                    -- <Tab> is <C-i>, so with no suggestion it still jumps forward
                    if not nes.have() then
                        return "<Tab>"
                    end
                    -- start a fresh undo block so one `u` takes back just the suggestion
                    vim.cmd("let &undolevels = &undolevels")
                    nes.apply()
                end,
                expr = true,
                desc = "Apply next edit suggestion",
            },
        },
    },
}
