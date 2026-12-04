local M = {}

-- Servers that lint or navigate but must never answer `gw`: one formatter per
-- buffer (prettier via none-ls for markdown, tinymist for typst, texlab for tex).
local NO_FORMAT = { harper_ls = true, marksman = true }

-- Where two clients can format a filetype, the one `gw` uses. C/C++: clangd
-- (it reads .clang-format too; none-ls's clang_format has no style of its own here).
local PREFERRED_FORMATTER = { c = 'clangd', cpp = 'clangd' }

local function can_format(client, buf)
    return not NO_FORMAT[client.name] and client:supports_method('textDocument/formatting', buf)
end

function M.format(opts)
    opts = opts or {}
    local buf = vim.api.nvim_get_current_buf()
    local preferred = PREFERRED_FORMATTER[vim.bo[buf].filetype]
    if preferred and not vim.iter(vim.lsp.get_clients({ bufnr = buf, name = preferred }))
            :any(function(c) return can_format(c, buf) end) then
        preferred = nil
    end
    vim.lsp.buf.format(vim.tbl_extend('force', opts, {
        filter = function(client)
            if preferred then return client.name == preferred end
            return not NO_FORMAT[client.name]
        end,
    }))
end

-- harper's diagnostic namespaces in buf: each client's push one, plus any pull
-- ones (named nvim.lsp.harper_ls.<id>[.<pull id>])
local function harper_namespaces(buf)
    local ns_ids = {}
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf, name = 'harper_ls' })) do
        ns_ids[vim.lsp.diagnostic.get_namespace(client.id, false)] = true
    end
    for ns_id, ns in pairs(vim.diagnostic.get_namespaces()) do
        if ns.name:match('^nvim%.lsp%.harper_ls%.') then ns_ids[ns_id] = true end
    end
    return ns_ids
end

local function harper_show(buf, show)
    for ns_id in pairs(harper_namespaces(buf)) do
        vim.diagnostic.enable(show, { bufnr = buf, ns_id = ns_id })
    end
end

-- harper's grammar/spelling diagnostics on/off for one buffer (drafting mode);
-- its code actions stay available. Other servers' diagnostics are untouched.
-- The mute is b:harper_muted, re-applied when harper (re)attaches.
function M.toggle_harper(buf)
    buf = (buf == nil or buf == 0) and vim.api.nvim_get_current_buf() or buf
    if #vim.lsp.get_clients({ bufnr = buf, name = 'harper_ls' }) == 0 then
        return vim.notify('harper-ls is not attached here', vim.log.levels.WARN)
    end
    local show = vim.b[buf].harper_muted == true
    harper_show(buf, show)
    vim.b[buf].harper_muted = not show
    vim.notify('Grammar/spelling ' .. (show and 'on' or 'off'))
end

-- Clients whose LspAttach maps are limited: harper (prose linter) and none-ls
-- (formatters/linters) get no navigation maps; marksman only what it supports,
-- minus `gc` (its TOC actions are on z= with harper's). So `gw` (reflow),
-- `gc` (comment), `gi`, `gr`… stay vim's own where no real language server is
-- attached: text, gitcommit, and `gc`/`gw` in markdown.
local NO_NAV = { harper_ls = true, ['null-ls'] = true }
local CAPABILITY_GATED = { marksman = { gc = true } } -- value: maps it never gets

local function on_lsp_attach(event)
    local buf = event.buf
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if not client then return end
    local function map(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
    end

    if not NO_NAV[client.name] then
        local gated = CAPABILITY_GATED[client.name]
        for _, m in ipairs({
            { 'K',  'textDocument/hover',          vim.lsp.buf.hover,           'LSP: hover' },
            { 'gd', 'textDocument/definition',     vim.lsp.buf.definition,      'LSP: definition' },
            { 'gD', 'textDocument/declaration',    vim.lsp.buf.declaration,     'LSP: declaration' },
            { 'gi', 'textDocument/implementation', vim.lsp.buf.implementation,  'LSP: implementation' },
            { 'go', 'textDocument/typeDefinition', vim.lsp.buf.type_definition, 'LSP: type definition' },
            { 'gr', 'textDocument/references',     vim.lsp.buf.references,      'LSP: references' },
            { 'gh', 'textDocument/signatureHelp',  vim.lsp.buf.signature_help,  'LSP: signature help' },
            { 'gn', 'textDocument/rename',         ':IncRename ',               'LSP: rename' },
            { 'gc', 'textDocument/codeAction',     require("actions-preview").code_actions, 'LSP: code actions' },
        }) do
            if not gated or (not gated[m[1]] and client:supports_method(m[2], buf)) then
                map('n', m[1], m[3], m[4])
            end
        end
    end

    -- real servers map it unconditionally: some (tinymist) register formatting
    -- only after attaching; none-ls only when it has a formatter for this filetype
    if not NO_FORMAT[client.name] and (client.name ~= 'null-ls' or can_format(client, buf)) then
        map({ 'n', 'x' }, 'gw', function() M.format({ async = true }) end, 'LSP: format')
    end

    if client.name == 'harper_ls' then
        map('n', '<leader>ma', function() M.toggle_harper(buf) end, 'Writing: toggle grammar/spelling (harper)')
        -- harper's fixes + add to dictionary, on vim's spelling key ('spell' is off)
        map('n', 'z=', require("actions-preview").code_actions, 'Writing: spelling/grammar fixes (harper)')
        if vim.b[buf].harper_muted then harper_show(buf, false) end -- restarted while muted
    end

    if client:supports_method('textDocument/inlayHint') then
        vim.lsp.inlay_hint.enable(true, { bufnr = buf })
    end
end

-- shared client capabilities (blink + folding + codelens), also for the
-- clients started outside vim.lsp.enable: nvim-jdtls (java.lua), metals (metals.lua)
local capabilities
function M.capabilities()
    if not capabilities then
        capabilities = require('blink.cmp').get_lsp_capabilities()
        capabilities.textDocument.foldingRange = {
            dynamicRegistration = false,
            lineFoldingOnly = true
        }
        -- enable codelens capability
        capabilities.textDocument.codeLens = { dynamicRegistration = true }
    end
    return capabilities
end

function M.setup()
-- diagnostic keybinds
vim.keymap.set('n', 'gl', vim.diagnostic.open_float)
vim.keymap.set('n', '[d', function() vim.diagnostic.jump({ count = -1 }) end)
vim.keymap.set('n', ']d', function() vim.diagnostic.jump({ count = 1 }) end)

-- diagnostic signs
vim.diagnostic.config({
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = " ",
            [vim.diagnostic.severity.WARN]  = " ",
            [vim.diagnostic.severity.INFO]  = " ",
            [vim.diagnostic.severity.HINT]  = "",
        },
    },
})

-- LSP keybinds, sets when LSP attaches
vim.api.nvim_create_autocmd('LspAttach', {
    desc = 'LSP actions',
    callback = on_lsp_attach,
})

-- mason-lspconfig v2 has no `handlers`: it vim.lsp.enable()s every Mason-installed
-- server on its own, so per-server setup is plain vim.lsp.config() (merged over
-- nvim-lspconfig's lsp/<name>.lua), and '*' is what the old default handler did.
-- No on_attach here: '*' or per-server ones would replace lspconfig's own.
vim.lsp.config('*', {
    capabilities = M.capabilities(),
})

vim.lsp.config('basedpyright', {
    settings = {
        basedpyright = {
            analysis = {
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
                diagnosticMode = "openFilesOnly",
            },
        },
    },
})

-- Writing: grammar + spelling (vim's own 'spell' stays off: no double underlines).
-- Prose filetypes only; lspconfig's default list includes most code languages.
vim.lsp.config('harper_ls', {
    filetypes = { 'markdown', 'typst', 'tex', 'text', 'gitcommit' },
    settings = {
        ['harper-ls'] = {
            dialect = 'American',
            -- quietest level: grammar never outranks real errors in ]d, signs or trouble
            diagnosticSeverity = 'hint',
            -- `z=` offers fixes plus add-to-dictionary (user/workspace/file) and ignore
            codeActions = { ForceStable = false },
            markdown = { IgnoreLinkTitle = true },
            -- headings in sentence case are fine
            linters = { UseTitleCase = false },
        },
    },
})

-- tinymist formats Typst on `gw`. Settings are flat (no `tinymist` key):
-- pdfpane.nvim deep-extends client.settings at runtime (exportPdf/outputPath)
-- and restores this table afterwards, so formatterMode survives its toggling.
vim.lsp.config('tinymist', {
    settings = {
        formatterMode = 'typstyle',
    },
})

-- texlab formats LaTeX on `gw` with latexindent (Mason's, see mason-null-ls below).
vim.lsp.config('texlab', {
    settings = {
        texlab = {
            latexFormatter = 'latexindent',
            latexindent = { modifyLineBreaks = false },
        },
    },
})

require('mason-lspconfig').setup({
    ensure_installed = { 'basedpyright', 'harper_ls', 'marksman' },
    -- nvim-jdtls (plugins/java.lua) starts jdtls itself
    automatic_enable = { exclude = { 'jdtls' } },
})

-- ocamllsp installed by opam (not Mason), so enable it here; '*' gives it the
-- capabilities and lspconfig's lsp/ocamllsp.lua its on_attach
vim.lsp.enable({"ocamllsp"})


-- null-ls setup
require("mason-null-ls").setup({
    -- latexindent: the standalone Mason build, which texlab runs for `gw`
    -- (Mason's bin is first on PATH; the MiKTeX ~/bin/latexindent lacks its Perl modules)
    ensure_installed = { 'prettier', 'latexindent' },
    automatic_installation = false,
    -- {} auto-registers every installed Mason formatter/linter with its default
    -- filetypes; prettier is registered by hand below (markdown only), so not here.
    -- (latexindent has no none-ls builtin, so nothing registers it.)
    handlers = {
        prettier = function() end,
    },
})
local null_ls = require("null-ls")
null_ls.setup({
    sources = {
        null_ls.builtins.formatting.ocamlformat,
        -- Markdown's `gw`. Markdown only: elsewhere the language servers format.
        -- proseWrap preserve keeps his line breaks (soft-wrap writing).
        null_ls.builtins.formatting.prettier.with({
            filetypes = { 'markdown' },
            extra_args = { '--prose-wrap', 'preserve' },
        }),
    }
})

end

return M
