-- cycle neocodeium's suggestions when one is showing (blink keymap below)
local function ai_cycle(n)
    local neocodeium = package.loaded['neocodeium']
    if neocodeium and neocodeium.visible() then
        vim.schedule(function() neocodeium.cycle(n) end)
        return true
    end
end

return {
    {
        'neovim/nvim-lspconfig',
        event = { "BufReadPre", "BufNewFile" },
        config = function()
            require('lsp_setup').setup()
        end,
    }, -- Required
    {
        'mason-org/mason.nvim',
        cmd = { "Mason", "MasonInstall", "MasonUpdate", "MasonLog", "MasonUninstall", "MasonUninstallAll" },
        opts = {},
    },
    { 'williamboman/mason-lspconfig.nvim' }, -- Optional

    -- Snippets engine (loaded by blink via dependency)
    {
        "L3MON4D3/LuaSnip",
        version = "v2.*",
        build = "make install_jsregexp",
        dependencies = {
            "rafamadriz/friendly-snippets",
        },
        config = function()
            require("luasnip.loaders.from_vscode").lazy_load()
        end,
    },

    -- Compat shim for nvim-cmp sources without native blink support (e.g. cmp-conjure)
    {
        'saghen/blink.compat',
        version = '2.*',
        lazy = true,
        opts = {},
    },

    -- Autocompletion
    {
        'saghen/blink.cmp',
        version = '1.*',
        event = "InsertEnter",
        dependencies = {
            'L3MON4D3/LuaSnip',
            'folke/lazydev.nvim',
            'saghen/blink.compat',
        },
        ---@module 'blink.cmp'
        ---@type blink.cmp.Config
        opts = {
            -- <Tab> and <CR> are left alone. Menu: <C-y> accept, <C-n>/<C-p> move,
            -- <C-e> open/close. AI (neocodeium, on demand): <C-l> ask/accept,
            -- <C-j> accept one line, <C-n>/<C-p> cycle. <C-n>/<C-p> also jump
            -- snippet placeholders while the menu is closed.
            keymap = {
                preset = 'none',
                ['<C-e>'] = { 'hide', 'show' },
                ['<C-y>'] = { 'select_and_accept', 'fallback' },
                ['<C-n>'] = { 'select_next', 'snippet_forward', function() return ai_cycle(1) end, 'fallback_to_mappings' },
                ['<C-p>'] = { 'select_prev', 'snippet_backward', function() return ai_cycle(-1) end, 'fallback_to_mappings' },
                ['<Down>'] = { 'select_next', 'fallback' },
                ['<Up>'] = { 'select_prev', 'fallback' },
                ['<C-b>'] = { 'scroll_documentation_up', 'fallback' },
                ['<C-f>'] = { 'scroll_documentation_down', 'fallback' },
                ['<C-k>'] = { 'show_signature', 'hide_signature', 'fallback' },
                -- AI only (the menu is <C-y>'s): accept the AI text if it's showing,
                -- otherwise close the menu and ask neocodeium for a suggestion
                ['<C-l>'] = {
                    function(cmp)
                        local ok, neocodeium = pcall(require, 'neocodeium')
                        if not ok then return end
                        cmp.hide()
                        if neocodeium.visible() then
                            -- safe under blink's textlock: neocodeium inserts via
                            -- feedkeys and a scheduled set_lines
                            neocodeium.accept()
                        else
                            vim.schedule(neocodeium.cycle_or_complete)
                        end
                        return true
                    end,
                },
                ['<C-j>'] = {
                    function(cmp)
                        local neocodeium = package.loaded['neocodeium']
                        if neocodeium and neocodeium.visible() then
                            cmp.hide()
                            neocodeium.accept_line()
                            return true
                        end
                    end,
                    'fallback',
                },
            },

            appearance = {
                nerd_font_variant = 'mono',
            },

            completion = {
                menu = {
                    border = 'single',
                },
                documentation = {
                    auto_show = true,
                    window = { border = 'single' },
                },
            },

            snippets = { preset = 'luasnip' },

            sources = {
                -- lite (lua/lite.lua) has no LSP / lazydev / conjure
                default = vim.g.lite and { 'path', 'snippets', 'buffer' }
                    or { 'lsp', 'path', 'snippets', 'buffer', 'lazydev', 'conjure' },
                per_filetype = not vim.g.lite and {
                    lua = { inherit_defaults = true, 'lazydev' },
                } or nil,
                providers = {
                    lazydev = {
                        name = 'LazyDev',
                        module = 'lazydev.integrations.blink',
                        score_offset = 100,
                    },
                    conjure = {
                        name = 'conjure',
                        module = 'blink.compat.source',
                    },
                    buffer = {
                        min_keyword_length = 3,
                    },
                    snippets = {
                        min_keyword_length = 2,
                    },
                },
            },

            fuzzy = { implementation = 'prefer_rust_with_warning' },
        },
    },

    -- null-ls yay still alive!
    {
        "nvimtools/none-ls.nvim",
        event = { "BufReadPre", "BufNewFile" },
    },
    {
        "jay-babu/mason-null-ls.nvim",
        event = { "BufReadPre", "BufNewFile" },
    },

    { "rcarriga/nvim-dap-ui",                  dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" } },

    -- neovim API setup
    {
        "folke/lazydev.nvim",
        ft = "lua", -- only load on lua files
        opts = {
            library = {
                -- See the configuration section for more details
                -- Load luvit types when the `vim.uv` word is found
                { path = "luvit-meta/library", words = { "vim%.uv" } },
            },
        },
    },
    { "Bilal2453/luvit-meta",                  lazy = true }, -- optional `vim.uv` typings

    -- better renaming
    {
        "smjonas/inc-rename.nvim",
        opts = {},
    },

    -- better code actions window
    {
        "aznhe21/actions-preview.nvim",
        event = "LspAttach"
    },
}
