return {
    -- free AI ghost text (Windsurf, formerly Codeium) as you type. <C-l>
    -- accepts it (wired in blink's keymap, lua/plugins/lsp.lua); <Tab> never does.
    -- First run: :NeoCodeium auth
    {
        "monkoose/neocodeium",
        event = "VeryLazy",
        opts = {
            -- same buffers copilot.lua used to skip, plus .env files
            filetypes = { markdown = false, yaml = false },
            filter = function(bufnr)
                return not vim.fs.basename(vim.api.nvim_buf_get_name(bufnr)):match("^%.env")
            end,
        },
    },
}
