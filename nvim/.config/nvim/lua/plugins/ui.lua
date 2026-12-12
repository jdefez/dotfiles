--------------------------------------------------------------------------------
-- ui
--------------------------------------------------------------------------------

vim.pack.add({
    { src = "https://github.com/nvim-mini/mini.extra" },
    { src = "https://github.com/xiyaowong/virtcolumn.nvim" },
    { src = "https://github.com/okuuva/auto-save.nvim" },
    { src = "https://github.com/nvim-mini/mini.bufremove" },
    { src = "https://github.com/nvim-mini/mini.animate" },
    { src = "https://github.com/nvim-mini/mini.statusline" },
    { src = "https://github.com/nvim-mini/mini.sessions" },
    { src = "https://github.com/nvim-mini/mini.cmdline" },
    { src = "https://github.com/nvim-mini/mini.clue" },
    -- winbar breadcrumbs; enabled by its plugin/ file, no setup() needed
    { src = "https://github.com/Bekaboo/dropbar.nvim", version = vim.version.range('*') },
    { src = "https://github.com/MeanderingProgrammer/render-markdown.nvim" },
})

--------------------------------------------------------------------------------
-- ui2: built-in message + cmdline UI (:h ui2). Experimental in 0.13 and the
-- module path looks private: re-check `:h ui2` after each Nvim upgrade.
-- Messages stay on the cmdline row; progress messages (LSP, slow :write) go to
-- the floating "msg" window. Full history: `g<` or `:messages` (`q` closes).
-- NOTE: cmdheight=0 was tried and dropped: in real use the completion doc
-- popup did not show with it (see .local/plans/neovim-0.13-alignment.md).
--------------------------------------------------------------------------------

vim.o.cmdheight = 1
vim.o.messagesopt = 'hit-enter,history:500,progress:c'

require('vim._core.ui2').enable({
    enable = true,
    msg = { targets = { default = 'cmd', progress = 'msg' } },
})

--------------------------------------------------------------------------------

require('mini.extra').setup()
-- auto-save: pause when the file changed on disk since Nvim last read/wrote it,
-- so a pending save never runs into the "file has been changed since reading
-- it, write anyway (y/n)?" prompt and overwrites an external change (git
-- checkout, pint, another editor). Resolve with :e! (take disk) or :w! (keep
-- buffer); both refresh the stored mtime and auto-save resumes.
local function disk_mtime(buf)
    local name = vim.api.nvim_buf_get_name(buf)
    local stat = name ~= '' and vim.uv.fs_stat(name) or nil
    return stat and (stat.mtime.sec .. '.' .. stat.mtime.nsec) or nil
end

vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufWritePost' }, {
    group = vim.api.nvim_create_augroup('user.autosave_mtime', { clear = true }),
    callback = function(args)
        vim.b[args.buf].autosave_mtime = disk_mtime(args.buf)
        vim.b[args.buf].autosave_paused = nil
    end,
})

require("auto-save").setup({
    condition = function(buf)
        local known, current = vim.b[buf].autosave_mtime, disk_mtime(buf)
        if known and current and known ~= current then
            if not vim.b[buf].autosave_paused then
                vim.b[buf].autosave_paused = true
                vim.notify(
                    'auto-save paused: ' .. vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ':~:.')
                    .. ' changed on disk. :e! to take the disk version, :w! to keep yours.',
                    vim.log.levels.WARN)
            end
            return false
        end
        return true
    end,
})
require("mini.bufremove").setup({})
require("mini.animate").setup({
    cursor = {
        enable = false
    }
})
require("mini.statusline").setup({})
require("mini.sessions").setup({
    autoread = false,
    autowrite = true,
    hooks = {
        post = {
            read = require('modules.session_helper').find_root_dir,
        },
    }
})
require('render-markdown').setup({
    completions = { lsp = { enabled = true } },
})
require("mini.cmdline").setup({})
