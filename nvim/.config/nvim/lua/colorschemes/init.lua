-- Highlight overrides applied after every colorscheme load (`:colorscheme`
-- clears highlights, so setting them before the scheme loads has no effect)
vim.api.nvim_create_autocmd('ColorScheme', {
    group = vim.api.nvim_create_augroup('user.colorscheme_overrides', { clear = true }),
    callback = function()
        vim.cmd('hi statusline guibg=NONE')
        vim.cmd('hi DiagnosticUnderlineError gui=undercurl')
        vim.cmd('hi DiagnosticUnderlineWarn gui=undercurl')
    end,
})

-- require('colorschemes.shades-of-purple')
-- require('colorschemes.monokai-pro')
require('colorschemes.rose-pine')
-- require('colorschemes.kanagawa')

-- require('colorschemes.ember-theme')
-- require('colorschemes.monochrome')
-- require('colorschemes.selenized')
-- require('colorschemes.github')
-- require('colorschemes.koda')
