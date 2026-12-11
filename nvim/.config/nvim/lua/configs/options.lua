--------------------------------------------------------------------------------
-- neovim options
--------------------------------------------------------------------------------

local option = vim.opt
local window = vim.wo

vim.g.mapleader = " "

option.colorcolumn = "80"
option.updatetime = 250
option.swapfile = false
option.number = true
option.signcolumn = "yes"
option.wrap = false
option.expandtab = true
option.shiftwidth = 4
option.tabstop = 4
option.winborder = "rounded"
option.clipboard = "unnamedplus"
option.termguicolors = true -- auto-detected by default, kept for tmux/ssh
option.ignorecase = true
option.fillchars = { eob = " " }
option.cursorline = true
option.scrolloff = 8
-- option.inccommand = "nosplit" -- default
option.splitbelow = true
option.splitright = true
option.completeopt = { "menu", "menuone", "noselect" }
option.complete = { ".", "w", "b", "u" }
-- ui2 (enabled in plugins/ui.lua): hidden cmdline, it overlays windows when
-- used; <CR> after a ':' command opens the pager for collapsed messages
option.cmdheight = 0
option.messagesopt:append({ "pager:<CR>", "timeout:4000" })
option.shortmess:append("u") -- no undo/redo messages
-- option.autoread = true -- default (0.13: uses file-system watchers)

window.foldmethod = 'expr'
window.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
vim.o.foldlevel = 99      -- start with all folds open
vim.o.foldlevelstart = 99 -- same, for new buffers
-- vim.o.foldenable = true -- default

-- vim.cmd.filetype("plugin indent on") -- default
