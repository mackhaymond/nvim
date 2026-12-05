return {
    {
        "christoomey/vim-tmux-navigator",
        cmd = {
            "TmuxNavigateLeft",
            "TmuxNavigateDown",
            "TmuxNavigateUp",
            "TmuxNavigateRight",
            "TmuxNavigatePrevious",
        },
        keys = {
            { "<C-h>",  "<cmd>TmuxNavigateLeft<cr>" },
            { "<C-j>",  "<cmd>TmuxNavigateDown<cr>" },
            { "<C-k>",  "<cmd>TmuxNavigateUp<cr>" },
            { "<C-l>", function()
                -- into pdfpane.nvim's native PDF pane when nvim is at the right edge, else tmux
                local pdfpane = package.loaded["pdfpane"]
                if not (pdfpane and pdfpane.focus_right and pdfpane.focus_right()) then
                    vim.cmd("TmuxNavigateRight")
                end
            end, desc = "Navigate right (or into the PDF pane)" },
            { "<C-\\>", "<cmd>TmuxNavigatePrevious<cr>" },
        },
    },
}
