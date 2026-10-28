return {
    -- statusline
    {
        "nvim-lualine/lualine.nvim",
        event = "VeryLazy",
        dependencies = { "catppuccin/nvim" },
        config = function()
          -- require("opencode_lualine").setup()
            require('lualine').setup({
                options = {
                    icons_enabled = true,
                    theme = 'catppuccin-mocha',
                    component_separators = { left = '', right = '' },
                    section_separators = { left = '', right = '' },
                    disabled_filetypes = {
                        statusline = {},
                        winbar = {},
                    },
                    ignore_focus = {},
                    always_divide_middle = true,
                    globalstatus = true,
                    refresh = {
                        statusline = 1000,
                        tabline = 1000,
                        winbar = 1000,
                    }
                },
                sections = {
                    lualine_a = { 'mode' },
                    lualine_b = { 'branch', 'diff', 'diagnostics' },
                    lualine_c = { 'filename' },
                    -- sidekick isn't installed in lite mode (lua/lite.lua)
                    lualine_x = vim.list_extend(vim.g.lite and {} or {
                        -- require("opencode_lualine").component,
                        {
                            -- copilot status: red on error, yellow while fetching a suggestion
                            function() return " " end,
                            color = function()
                                local status = require("sidekick.status").get()
                                if status then
                                    return status.kind == "Error" and "DiagnosticError"
                                        or status.busy and "DiagnosticWarn" or "Special"
                                end
                            end,
                            cond = function()
                                return require("sidekick.status").get() ~= nil
                            end,
                        },
                    }, {
                        'encoding',
                        'fileformat',
                        'filetype'
                    }),
                    lualine_y = { 'progress' },
                    lualine_z = { 'location' }
                },
                inactive_sections = {
                    lualine_a = {},
                    lualine_b = {},
                    lualine_c = { 'filename' },
                    lualine_x = { 'location' },
                    lualine_y = {},
                    lualine_z = {}
                },
                tabline = {},
                winbar = {
                },
                inactive_winbar = {},
                extensions = {}
            })
        end
    },
}
