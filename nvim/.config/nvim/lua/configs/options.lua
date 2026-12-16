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
option.scrolloffpad = 1 -- keep scrolloff honoured at end of file
-- option.inccommand = "nosplit" -- default
option.splitbelow = true
option.splitright = true
option.switchbuf = { "useopen", "uselast" } -- 0.13: LSP definition & co too
-- preselect (0.13): honour LSP `CompletionItem.preselect` (wins over noselect)
option.completeopt = { "menu", "menuone", "noselect", "preselect" }
option.complete = { ".", "w", "b", "u" }
-- ui2 (enabled in plugins/ui.lua): hidden cmdline, it overlays windows when
-- used; <CR> after a ':' command opens the pager for collapsed messages
option.cmdheight = 0
option.messagesopt:append({ "pager:<CR>", "timeout:4000" })
option.shortmess:append("u") -- no undo/redo messages
-- option.autoread = true -- default (0.13: uses file-system watchers)

window.foldmethod = 'expr'
window.foldexpr = vim.treesitter.foldexpr -- 0.13: Lua function accepted
                                          -- (LSP folding on LspAttach, configs/lsp.lua)
vim.o.foldlevel = 99      -- start with all folds open
vim.o.foldlevelstart = 99 -- same, for new buffers
-- vim.o.foldenable = true -- default

-- vim.cmd.filetype("plugin indent on") -- default

--------------------------------------------------------------------------------
-- highlight yanked / put text (0.13: replaces vim.hl.on_yank())
--------------------------------------------------------------------------------

vim.api.nvim_create_autocmd({ "TextYankPost", "TextPutPost" }, {
    group = vim.api.nvim_create_augroup("hl_op", { clear = true }),
    callback = function() vim.hl.hl_op({ higroup = "Visual", timeout = 200 }) end,
})

--------------------------------------------------------------------------------
-- pinned windows: survive :only / :fclose (0.13 'winpinned')
--------------------------------------------------------------------------------

vim.api.nvim_create_autocmd("BufWinEnter", {
    group = vim.api.nvim_create_augroup("winpinned", { clear = true }),
    callback = function(args)
        if vim.bo[args.buf].filetype == "Outline" then
            vim.wo.winpinned = true
        end
    end,
})
