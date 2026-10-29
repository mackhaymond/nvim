return {
    -- free AI ghost text (Windsurf, formerly Codeium), only when asked for:
    -- <C-l> asks/accepts, <C-j> accepts one line, <C-n>/<C-p> cycle (all wired
    -- in blink's keymap, lua/plugins/lsp.lua). First run: :NeoCodeium auth
    {
        "monkoose/neocodeium",
        event = "VeryLazy",
        opts = {
            manual = true,
            show_label = false, -- the count shows in lualine instead
            -- same buffers copilot.lua used to skip, plus .env files
            filetypes = { markdown = false, yaml = false },
            filter = function(bufnr)
                return not vim.fs.basename(vim.api.nvim_buf_get_name(bufnr)):match("^%.env")
            end,
        },
        config = function(_, opts)
            require("neocodeium").setup(opts)
            -- keep the label (" * " thinking, " 0 " nothing, "1/3" showing) for lualine
            vim.api.nvim_create_autocmd("User", {
                group = vim.api.nvim_create_augroup("neocodeium_lualine", { clear = true }),
                pattern = { "NeoCodeiumLabelUpdated", "NeoCodeiumCompletionCleared", "NeoCodeiumServer*" },
                callback = function(ev)
                    if ev.match == "NeoCodeiumLabelUpdated" then
                        vim.g.neocodeium_label = vim.trim(ev.data or "")
                    elseif ev.match == "NeoCodeiumCompletionCleared" then
                        vim.g.neocodeium_label = ""
                    end
                    local ok, lualine = pcall(require, "lualine")
                    if ok then lualine.refresh() end
                end,
            })
        end,
    },
}
