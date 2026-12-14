local keymap = vim.keymap

keymap.set('n', 'Y', 'yy$')
keymap.set("i", "jk", "<ESC>", { desc = "Escape" })
keymap.set({ "n", "i", "v" }, "<esc>", "<ESC><cmd>:nohl<CR>")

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
keymap.set("n", "<leader>bp", '<cmd>Copypath filename<CR>', { desc = "Copy filename" })
keymap.set("n", "<leader>bP", '<cmd>Copypath relative<CR>', { desc = "Copy relative path" })
-- keymap.set("n", "<leader>bt", ':Undotree<CR>', { desc = "Open undotree" })

--------------------------------------------------------------------------------
-- [c] for cursor
--------------------------------------------------------------------------------

local mc = require("multicursor-nvim")

-- Add or skip cursor above/below the main cursor.

keymap.set({ "n", "x" }, "<up>", function() mc.lineAddCursor(-1) end, { desc = "Add up" })
keymap.set({ "n", "x" }, "<down>", function() mc.lineAddCursor(1) end, { desc = "Add down" })
keymap.set({ "n", "x" }, "<s-up>", function() mc.lineSkipCursor(-1) end, { desc = "Skip up" })
keymap.set({ "n", "x" }, "<s-down>", function() mc.lineSkipCursor(1) end, { desc = "Skip down" })

-- Add or skip adding a new cursor by matching word/selection

keymap.set({ "n", "x" }, "<leader>cj", function() mc.matchAddCursor(1) end, { desc = "Add & match next" })
keymap.set({ "n", "x" }, "<leader>ck", function() mc.matchAddCursor(-1) end, { desc = "Add & match previous" })
keymap.set({ "n", "x" }, "<leader>cJ", function() mc.matchSkipCursor(1) end, { desc = "Skip & match next" })
keymap.set({ "n", "x" }, "<leader>cK", function() mc.matchSkipCursor(-1) end, { desc = "Skip & match previous" })

-- match new cursors within visual selections by regex.

keymap.set("x", "M", mc.matchCursors)

-- Add a cursor and jump to the next/previous search result.

keymap.set("n", "<leader>c/", function() mc.searchAddCursor(1) end, { desc = "Add & search next" })
keymap.set("n", "<leader>c#", function() mc.searchAddCursor(-1) end, { desc = "Add & search previous" })

-- Jump to the next/previous search result without adding a cursor.

keymap.set("n", "<leader>cs/", function() mc.searchSkipCursor(1) end, { desc = "Skip & search next" })
keymap.set("n", "<leader>cs#", function() mc.searchSkipCursor(-1) end, { desc = "Skip & search previous" })

-- Pressing `gaip` will add a cursor on each line of a paragraph.

keymap.set("n", "ga", mc.addCursorOperator)

-- Append/insert for each line of visual selections. Similar to block selection insertion.

keymap.set("x", "<leader>cI", mc.insertVisual, { desc = "Insert visual selection" })
keymap.set("x", "<leader>cA", mc.appendVisual, { desc = "Append visual selection" })

-- Disable and enable cursors.
keymap.set({ "n", "x" }, "<c-q>", mc.toggleCursor, { desc = "Toggle cursors" })

-- Mappings defined in a keymap layer only apply when there are multiple
-- cursors. This lets you have overlapping mappings.

mc.addKeymapLayer(function(layerSet)
    -- Select a different cursor as the main one.
    layerSet({ "n", "x" }, "<left>", mc.prevCursor, { desc = "Rotate to previous cursor" })
    layerSet({ "n", "x" }, "<right>", mc.nextCursor, { desc = "Rotate to next cursor" })

    -- Delete the main cursor.
    layerSet({ "n", "x" }, "<leader>cx", mc.deleteCursor, { desc = "Delete cursor" })

    -- Enable and clear cursors using escape.
    layerSet("n", "<esc>", function()
        if not mc.cursorsEnabled() then
            mc.enableCursors()
        else
            mc.clearCursors()
        end
    end, { desc = "Enable/clear cursors" })
end)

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
        local fyler = require("fyler")
        fyler.toggle({ kind = 'split_right_most' })
        fyler.navigate(vim.fn.expand('%:p'))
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
