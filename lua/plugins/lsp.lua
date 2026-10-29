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
            keymap = {
                preset = 'super-tab',
                ['<C-e>'] = { 'hide', 'fallback' },
                ['<C-y>'] = { 'select_and_accept', 'fallback' },
                -- <C-l> takes neocodeium's ghost text first (<Tab>/<C-y> take the menu),
                -- and accepts the menu item when there's no ghost text
                ['<C-l>'] = {
                    function(cmp)
                        local neocodeium = package.loaded['neocodeium']
                        if neocodeium and neocodeium.visible() then
                            cmp.hide()
                            -- safe under blink's textlock: neocodeium inserts via
                            -- feedkeys and a scheduled set_lines
                            neocodeium.accept()
                            return true
                        end
                    end,
                    'accept',
                    'fallback',
                },
                ['<CR>']  = { 'fallback' },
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
