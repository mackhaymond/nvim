return {
    {     -- also line wrapping
        "andrewferrier/wrapping.nvim",
        ft = { "markdown", "tex", "text", "typst" },
        opts = {
            log_path = nil,
            notify_on_switch = false, -- no "Soft wrap mode." toast per buffer
        },
    },
}
