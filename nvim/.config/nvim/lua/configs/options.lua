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
option.pumborder = 'rounded'
option.clipboard = "unnamedplus"
option.ignorecase = true
option.fillchars = { eob = " " }
option.cursorline = true
option.scrolloff = 8
option.splitbelow = true
option.splitright = true

option.autocomplete = true
option.completeopt = { "menu", "menuone", "noselect", "nearest", "popup", "fuzzy", "preselect" }
option.complete = { ".", "w", "b", "u" }
option.autoread = true

-- Border for the completion documentation float ("popup" in 'completeopt').
-- No option covers it ('pumborder' is the menu only), so apply 'winborder'
-- to it whenever the selected item changes.
vim.api.nvim_create_autocmd('CompleteChanged', {
    group = vim.api.nvim_create_augroup('user.completion_info_border', { clear = true }),
    callback = function()
        vim.schedule(function()
            local winid = vim.fn.complete_info({ 'selected' }).preview_winid
            if winid and winid > 0 and vim.api.nvim_win_is_valid(winid) then
                vim.api.nvim_win_set_config(winid, { border = vim.o.winborder })
            end
        end)
    end,
})

window.foldmethod = 'expr'
window.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
vim.o.foldlevel = 99      -- start with all folds open
vim.o.foldlevelstart = 99 -- same, for new buffers
vim.o.foldenable = true   -- enable folding

