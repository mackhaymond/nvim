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
                    -- neocodeium isn't installed in lite mode (lua/lite.lua)
                    lualine_x = vim.list_extend(vim.g.lite and {} or {
                        -- require("opencode_lualine").component,
                        {
                            -- windsurf: lit when suggesting here, yellow while connecting, grey when off
                            function() return "󰚩 " end,
                            cond = function() return package.loaded["neocodeium"] ~= nil end,
                            color = function()
                                local status, server = require("neocodeium").get_status()
                                if server == 1 then return "DiagnosticWarn" end
                                if status ~= 0 or server ~= 0 then return "Comment" end
                                return "Special"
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
