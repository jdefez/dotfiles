--------------------------------------------------------------------------------
-- move
--------------------------------------------------------------------------------

vim.pack.add({
    {
        src = "https://github.com/A7Lavinraj/fyler.nvim",
        version = "stable"
    },
    { src = "https://github.com/nvim-mini/mini.pick" },
    { src = "https://github.com/folke/flash.nvim" },
    { src = "https://github.com/stevearc/quicker.nvim" },
    { src = "https://github.com/hedyhli/outline.nvim" },
})

require("fyler").setup({
    hooks = {
        -- Replaces fyler's default, which renames the open buffer with
        -- nvim_buf_set_name() only: Nvim then marks it "not edited", every
        -- later :write fails with E13 and auto-save's `silent! write` drops
        -- the edits silently. `write!` re-associates the buffer with the new
        -- file (content is unchanged: auto-save already saved on BufLeave).
        -- Buffers are matched by exact path (the default used bufnr(), a pattern).
        -- NOTE: renaming a directory does not update buffers of files inside it.
        on_rename = function(old_path, new_path)
            old_path = vim.fn.fnamemodify(old_path, ':p')
            for _, buf in ipairs(vim.api.nvim_list_bufs()) do
                if vim.api.nvim_buf_is_loaded(buf)
                    and vim.api.nvim_buf_get_name(buf) == old_path
                then
                    vim.api.nvim_buf_set_name(buf, new_path)
                    vim.api.nvim_buf_call(buf, function() vim.cmd('silent write!') end)
                end
            end
        end,
    },
    integrations = { icon = 'mini_icons' },
    extensions = {
        git = { enabled = true }
    },
    ui = {
        hidden_items = {
            switches = {}
        }
    }
})
require("mini.pick").setup()
require("flash").setup({
    modes = {
        char = { enabled = false },
    }
})
require("quicker").setup({})
require("outline").setup({
    outline_window = {
        auto_close = true,
    }
})
