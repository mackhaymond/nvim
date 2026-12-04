vim.opt.nu = true
vim.opt.relativenumber = true

vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true

vim.opt.smartindent = true

vim.opt.wrap = false

vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undodir = os.getenv("HOME") .. "/.vim/undodir"
vim.opt.undofile = true

vim.opt.hlsearch = false
vim.opt.incsearch = true

vim.opt.termguicolors = true

-- Inside tmux, don't wrap redraws in synchronized output (?2026). tmux
-- answers every ?2026l with a redraw of the WHOLE pane, so each small
-- update (a toast animation frame, a diagnostic underline) went to the
-- terminal as a full-screen repaint: measured 2.5 MB vs 0.19 MB for two
-- notify toasts at 160x45, and visible flicker. tmux batches the pane's
-- output into its own synchronized client updates anyway.
if vim.env.TMUX then
    vim.opt.termsync = false
end

vim.opt.scrolloff = 15
vim.opt.isfname:append("@-@")

vim.opt.updatetime = 50

vim.schedule(function()
    vim.opt.clipboard = "unnamedplus"
end)
