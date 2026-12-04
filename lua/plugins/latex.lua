return {
    -- LaTeX yay!
    {
        "lervag/vimtex",
        ft = { "tex", "latex" },
        init = function()
            vim.g.vimtex_view_method = 'skim'
            vim.opt.conceallevel = 2
            vim.g.vimtex_quickfix_open_on_warning = 0
        end,
        -- the shared <leader>m writing keys (table in plugins/pdfpane.lua);
        -- vimtex's own \l… maps still work
        keys = {
            { '<leader>mp', '<cmd>VimtexView<cr>',    ft = 'tex', desc = 'Writing: open PDF in Skim (VimtexView)' },
            { '<leader>mc', '<cmd>VimtexCompile<cr>', ft = 'tex', desc = 'Writing: continuous compile (toggle)' },
        },
    },
}
