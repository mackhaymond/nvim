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
                            -- windsurf: "…" thinking, "1/3" suggestions showing, "none" if it had
                            -- nothing; grey when off here, yellow while connecting
                            function()
                                local label = vim.g.neocodeium_label or ""
                                if label == "*" then return "󰚩 …" end
                                if label == "0" then return "󰚩 none" end
                                if label ~= "" then return "󰚩 " .. label end
                                return "󰚩 "
                            end,
                            cond = function() return package.loaded["neocodeium"] ~= nil end,
                            color = function()
                                local status, server = require("neocodeium").get_status()
                                if server == 1 or vim.g.neocodeium_label == "*" then return "DiagnosticWarn" end
                                if status ~= 0 or server ~= 0 then return "Comment" end
                                return "Special"
                            end,
                        },
                    }, {
                        { -- ;;…;; expander jobs, e.g. "AI 2⋯ 1?" (empty when nothing is pending)
                            function() return require("notes.expand").status() end,
                            cond = function() return package.loaded["notes.expand"] ~= nil end,
                        },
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
