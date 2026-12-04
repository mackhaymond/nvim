-- Markdown writing keys (the whole <leader>m table is in plugins/pdfpane.lua)
return {
    {
        "iamcco/markdown-preview.nvim",
        cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
        ft = { "markdown" },
        build = function() vim.fn["mkdp#util#install"]() end,
        keys = {
            { "<leader>mp", "<cmd>MarkdownPreviewToggle<cr>", desc = "Writing: browser preview (toggle)", ft = "markdown" }
        }
    },
    {
        'MeanderingProgrammer/render-markdown.nvim',
        ft = { "markdown" },
        opts = { enabled = false },
        dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' }, -- if you prefer nvim-web-devicons
        keys = {
            { "<leader>mr", "<cmd>RenderMarkdown buf_toggle<cr>", desc = "Writing: render markdown in buffer (toggle)", ft = "markdown" }
        }
    }
}
