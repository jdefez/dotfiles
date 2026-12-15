local keymap = vim.keymap

keymap.set('n', 'Y', 'yy$')
keymap.set("i", "jk", "<ESC>", { desc = "Escape" })

-- Clear native multicursors in the current buffer (documented API: the
-- "nvim.multicursor" extmark namespace, :h mcursor-api)
local function clear_cursors()
    local ns = vim.api.nvim_create_namespace("nvim.multicursor")
    vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
end

-- Two-step <esc> with multicursors: in Insert/Visual it leaves the mode on
-- every cursor (cursors are kept), in Normal it clears them.
keymap.set({ "i", "x" }, "<esc>", "<Esc><Cmd>nohlsearch<CR>",
    { desc = "Leave mode, clear search highlight" })
keymap.set("n", "<esc>", function()
    vim.cmd("nohlsearch")
    clear_cursors()
end, { desc = "Clear search highlight and multicursors" })

require("mini.clue").setup({
    -- Register `<Leader>` as trigger
    triggers = {
        { mode = 'n', keys = '<Leader>' },
        { mode = 'x', keys = '<Leader>' },
    },

    -- Add descriptions for mapping groups
    clues = {
        { mode = 'n', keys = '<Leader>b', desc = '+Buffers' },
        { mode = 'n', keys = '<Leader>c', desc = '+Cursors' },
        { mode = 'n', keys = '<Leader>f', desc = '+Files' },
        { mode = 'n', keys = '<Leader>g', desc = '+Git' },
        { mode = 'n', keys = '<Leader>l', desc = '+LSP' },
        { mode = 'n', keys = '<Leader>p', desc = '+Php' },
        { mode = 'n', keys = '<Leader>q', desc = '+Quickfix' },
        { mode = 'n', keys = '<Leader>s', desc = '+Sessions' },
        { mode = 'n', keys = '<Leader>t', desc = '+Terminal' },
    },
})

--------------------------------------------------------------------------------
--- Move
--------------------------------------------------------------------------------

-- NOTE: <C-l> intentionally overrides the 0.13 default (nohlsearch, diffupdate,
-- clear multicursors, redraw). Ctrl works the same on macOS and Linux, unlike
-- Alt/Option. Search highlights and multicursors are cleared by <esc> instead;
-- use :diffupdate / :redraw if ever needed.
keymap.set("n", "<C-h>", "<c-w>h", { desc = "To left split" })
keymap.set("n", "<C-l>", "<c-w>l", { desc = "To right split" })
keymap.set("n", "<C-k>", "<c-w>k", { desc = "To top split" })
keymap.set("n", "<C-j>", "<c-w>j", { desc = "To bottom split" })

--------------------------------------------------------------------------------
-- [b] for buffer
--------------------------------------------------------------------------------

keymap.set("n", "<leader>bd", function() MiniBufremove.delete() end, { desc = "Delete buffer" })
keymap.set("n", "<leader>bD", function() MiniBufremove.delete(0, true) end, { desc = "Delete! buffer" })
keymap.set("n", "<leader>bf", "<cmd>Pick buffers<CR>", { desc = "Find buffers" })
keymap.set("n", "<leader>bn", ":enew<CR>", { desc = "New buffer" })
keymap.set("n", "<leader>bo", function()
    local current = vim.api.nvim_get_current_buf()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        -- only regular file buffers: keep terminals, help, plugin buffers
        if buf ~= current and vim.bo[buf].buflisted and vim.bo[buf].buftype == "" then
            MiniBufremove.delete(buf)
        end
    end
end, { desc = "Delete other buffers" })
keymap.set("n", "<leader>br", ":update<CR> :source<CR>", { desc = "Update and source" })
-- Full reload: :restart saves/restores the session (layout, buffers, cwd) and
-- keeps v:this_session, so mini.sessions autowrite still targets the right
-- session. Same as the built-in ZR, but writes modified buffers first.
keymap.set("n", "<leader>bR", "<Cmd>wall<Bar>restart<CR>", { desc = "Restart nvim (keep session)" })
keymap.set("n", "<leader>bp", '<cmd>Copypath filename<CR>', { desc = "Copy filename" })
keymap.set("n", "<leader>bP", '<cmd>Copypath relative<CR>', { desc = "Copy relative path" })
-- keymap.set("n", "<leader>bt", ':Undotree<CR>', { desc = "Open undotree" })

--------------------------------------------------------------------------------
-- [c] for multicursor (native 0.13, :h multicursor)
--------------------------------------------------------------------------------
-- Defaults (no mapping needed):
--   Q                toggle a cursor here ([count]: 1Q add, 2Q remove)
--   {Visual}Q        a cursor on each line of the selection
--   zq{motion}       cursors at every target of {motion} until end of buffer
--                      zqw every word · zq* / zqgn every match
--                      zq*gvc → change every match of the word
--   {Visual}zq{mo}   same, limited to the selection (vipzq*, <C-v>3jzql)
--   <C-LeftMouse>    toggle a cursor at the click
--   q=               toggle 'follow' mode (motions replayed at each cursor)
--   ]C / [C          jump to next / previous cursor (]CQ removes one)
--   g<C-a>           insert 1, 2, 3, … at the cursors
--   <C-l>            clear cursors (overridden by split move → <esc>)
--   gQ               restore the previous cursors
--   u                undo is atomic (all cursors at once)
-- Registers are per-cursor; yanks are joined when the session ends.


keymap.set("n", "<leader>cc", clear_cursors, { desc = "Clear cursors" })

--------------------------------------------------------------------------------
-- dropbar (winbar breadcrumbs)
--------------------------------------------------------------------------------

local dropbar_api = require("dropbar.api")

keymap.set("n", "<leader>;", dropbar_api.pick, { desc = "Pick symbols in winbar" })
keymap.set("n", "[;", dropbar_api.goto_context_start, { desc = "Go to start of current context" })
keymap.set("n", "];", dropbar_api.select_next_context, { desc = "Select next context" })

--------------------------------------------------------------------------------
-- [f] for file
--------------------------------------------------------------------------------

keymap.set("n", "<leader>ff", "<cmd>Pick files<CR>", { desc = "Find files" })
keymap.set("n", "<leader>fe", function() require("fyler").toggle({ kind = 'split_right_most' }) end,
    { desc = "File explorer" })
keymap.set("n", "<leader>fh", "<cmd>Pick help<CR>", { desc = "Find help" })
keymap.set("n", "<leader>fl", '<cmd>Pick buf_lines scope="current"<CR>', { desc = "Grep file lines" })
keymap.set("n", "<leader>fn", function() require("global-note").toggle_note() end, { desc = "Toggle global note" })

keymap.set(
    "n",
    "<leader>fo",
    function()
        require("fyler").open({ kind = 'split_right_most', follow_current_file = true })
    end,
    { desc = "Focus file" }
)

keymap.set("n", "<leader>fr", "<cmd>Pick resume<CR>", { desc = "Mini pick resume" })
keymap.set("n", "<leader>fW", "<cmd>Pick grep_live<CR>", { desc = "Grep live" })
keymap.set("n", "<leader>fw", "<cmd>Pick grep pattern='<cword>'<CR>", { desc = "Grep word" })

--------------------------------------------------------------------------------
-- [g] for git
--------------------------------------------------------------------------------

-- keymap.set("n", "<leader>gd", "<cmd>CodeDiff<CR>", { desc = "Toggle code diff" })
-- keymap.set("n", "<leader>gc", "<cmd>CodeDiff HEAD<CR>", { desc = "Code diff HEAD" })
keymap.set("n", "<leader>gh", '<cmd>Pick git_hunks path="%" scope=staged<CR>', { desc = "Pick buffer hunks" })
keymap.set("n", "<leader>gH", '<cmd>Pick git_hunks scope=staged<CR>', { desc = "Pick all hunks" })
keymap.set("n", "<leader>go", "<cmd>Neogit kind=vsplit<CR>", { desc = "Neogit open" })

--------------------------------------------------------------------------------
-- [l] for lsp
--------------------------------------------------------------------------------

keymap.set({ 'n', 'x' }, '<leader>la', function()
    require("fastaction").code_action()
end, { desc = "Display code actions" })
keymap.set("n", "<Leader>ld", vim.lsp.buf.definition, { desc = "Source definition" })
keymap.set("n", "<leader>lf", function()
    if vim.bo.filetype == 'php' then
        require('modules.pint').format()
    else
        vim.lsp.buf.format()
    end
end, { desc = "Format buffer" })
keymap.set("n", "<leader>lh", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "Toggle inlay hints" })
keymap.set("n", "<Leader>li", vim.lsp.buf.implementation, { desc = "Implementations" })
keymap.set("n", "<Leader>lk", vim.lsp.buf.hover, { desc = "Hover" })
keymap.set("n", "<leader>lo", "<cmd>Outline<CR>", { desc = "Toggle outline" })
keymap.set("n", '<leader>lr', '<Cmd>Pick lsp scope="references"<CR>', { desc = 'References' })
keymap.set("n", '<leader>ls', '<Cmd>Pick lsp scope="workspace_symbol"<CR>', { desc = 'Symbols workspace' })
keymap.set("n", '<leader>lS', '<Cmd>Pick lsp scope="document_symbol"<CR>', { desc = 'Symbols document' })
keymap.set("n", "<Leader>lw", vim.diagnostic.open_float, { desc = "Show diagnostic" })
keymap.set("n", "<leader>lW", vim.diagnostic.setloclist, { desc = "Show diagnostic loclist" })
keymap.set("n", "[[", function() require("lsp-document-highlight").jump(-vim.v.count1, true) end,
    { desc = "Jump to next highlight" })
keymap.set("n", "]]", function() require("lsp-document-highlight").jump(vim.v.count1, true) end,
    { desc = "Jump to previous highlight" })

--------------------------------------------------------------------------------
-- [p] for php
--------------------------------------------------------------------------------

keymap.set({ "n", "v" }, "<leader>pm", function()
    require('phpactor').rpc('context_menu', {})
end, { desc = "Phpactor context menu" })

--------------------------------------------------------------------------------
-- [q] for quickfix
--------------------------------------------------------------------------------

local quicker = require("quicker")

keymap.set({ "n" }, "<leader>qt", function() quicker.toggle() end, { desc = "Toggle quickfix" })

--------------------------------------------------------------------------------
-- [s] for session
--------------------------------------------------------------------------------

keymap.set('n', '<leader>sd', function() MiniSessions.select("delete") end, { desc = 'Delete' })
keymap.set('n', '<leader>sn', function()
    vim.ui.input({ prompt = "Session name: " }, function(name)
        if name and name ~= "" then MiniSessions.write(name) end
    end)
end, { desc = 'New' })
keymap.set('n', '<leader>sr', function() MiniSessions.select("read") end, { desc = 'Read' })
keymap.set('n', '<leader>sw', function() MiniSessions.write() end, { desc = 'Write current' })

--------------------------------------------------------------------------------
-- [t] for terminal
--------------------------------------------------------------------------------

keymap.set('t', '<Esc>', "<C-\\><C-n>")
keymap.set("n", "<leader>tl", '<cmd>Term vertical<CR>', { desc = "Vertical terminal" })
keymap.set("n", "<leader>tj", '<cmd>Term horizontal<CR>', { desc = "Horizontal terminal" })

--------------------------------------------------------------------------------
-- flash
--------------------------------------------------------------------------------

local flash = require("flash")

keymap.set({ "n", "x", "o" }, "s", function() flash.jump() end, { desc = "Flash jump" })
-- NOTE: desabled conflicts with surround
-- keymap.set({ "n", "x", "o" }, "S", function() flash.treesitter() end, { desc = "Flash treesitter" })
keymap.set("o", "r", function() flash.remote() end, { desc = "Remote Flash" })
-- keymap.set({ "o", "x" }, "R", function() flash.treesitter_search() end, { desc = "Flash Treesitter search" })

--------------------------------------------------------------------------------
-- treesitter incremental selection (built-in, :h treesitter-incremental-selection)
--------------------------------------------------------------------------------
-- Defaults (Visual): an / in parent / child node (LSP selection_range fallback
-- without parser), ]n / [n next / prev node, ]N / [N extend to sibling.
-- Also al / il: whole buffer / trimmed line.

-- Normal <CR> starts a selection on the node under cursor, only in regular
-- file buffers (quickfix, plugin & terminal buffers keep their own <CR>).
keymap.set("n", "<CR>", function()
    if vim.bo.buftype ~= "" then
        return "<CR>"
    end
    return "van"
end, { expr = true, remap = true, desc = "Start node selection" })
keymap.set("x", "<CR>", "an", { remap = true, desc = "Expand to parent node" })
keymap.set("x", "<BS>", "in", { remap = true, desc = "Shrink to child node" })
