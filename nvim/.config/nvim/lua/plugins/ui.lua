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
    { src = "https://github.com/SmiteshP/nvim-navic" }, -- barbecue dependency
    { src = "https://github.com/utilyre/barbecue.nvim" },
    { src = "https://github.com/MeanderingProgrammer/render-markdown.nvim" },
    { src = "https://github.com/backdround/global-note.nvim" },
})

-- Activates _ui2 module
-- @see https://www.reddit.com/r/neovim/comments/1sfmgkb/how_does_the_new_ui2_message_cmdline_replacement/
-- With cmdheight=0, messages go to the ephemeral "msg" window
-- ('messagesopt' timeout, see configs/options.lua).
require('vim._core.ui2').enable({
    msg = { targets = "msg" },
})

-- Activates undotree module
-- vim.cmd("packadd nvim.undotree")

require('mini.extra').setup()
require("auto-save").setup({})
require("mini.bufremove").setup({})
require("mini.animate").setup({
    cursor = {
        enable = false
    }
})
require("mini.statusline").setup({})
require("barbecue").setup({
    theme = "default"
})
require("global-note").setup({
    -- pinned: the note float survives :fclose (0.13 'winpinned')
    post_open = function(_, win) vim.wo[win].winpinned = true end,
})
require("mini.sessions").setup({
    autoread = false,
    autowrite = true,
    force = { read = false, write = true, delete = true },
    hooks = {
        post = {
            read = require('modules.session_helper').find_root_dir,
        },
    }
})
require('render-markdown').setup({
    completions = { lsp = { enabled = true } },
    latex = { enabled = false },
})
require("mini.cmdline").setup({})
