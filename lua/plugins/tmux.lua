return {
    {
        "christoomey/vim-tmux-navigator",
        -- the plugin's own default maps would replace the keys below when it
        -- loads (that's how C-l lost its PDF-pane branch); keep only ours
        init = function() vim.g.tmux_navigator_no_mappings = 1 end,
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
