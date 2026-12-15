vim.pack.add({
    { src = "https://github.com/nvim-mini/mini.icons" },
})

require('mini.icons').setup()
-- Serve plugins that ask for nvim-web-devicons (dropbar, fyler, render-markdown,
-- diffview, gitsigns...) from mini.icons, so devicons itself is not installed
MiniIcons.mock_nvim_web_devicons()
