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
                    -- <Tab> is <C-i>, so with no suggestion it still jumps forward
                    if not require("sidekick").nes_jump_or_apply() then
                        return "<Tab>"
                    end
                end,
                expr = true,
                desc = "Goto/apply next edit suggestion",
            },
        },
    },
}
