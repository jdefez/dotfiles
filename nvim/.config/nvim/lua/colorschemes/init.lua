--------------------------------------------------------------------------------
-- colorschemes
--------------------------------------------------------------------------------

-- TODO: test:
-- - https://github.com/WTFox/luna.nvim
-- - https://github.com/bytebeast/winteriscoming.nvim

-- local option = vim.opt
local cmd = vim.cmd

cmd("hi statusline guibg=NONE")
cmd("hi DiagnosticUnderlineError gui=undercurl")
cmd("hi DiagnosticUnderlineWarn gui=undercurl")

-- default colorscheme
-- cmd.colorscheme('default')
vim.o.background = 'dark'

-- require('colorschemes.shades-of-purple')
-- require('colorschemes.heritage-themes')
-- require('colorschemes.doric-themes')
-- require('colorschemes.nightingale')
-- require('colorschemes.catppuccin')
-- require('colorschemes.lumina')
-- require('colorschemes.mac-clear')
-- require('colorschemes.circadia')
-- require('colorschemes.kanagawa')
-- require('colorschemes.doom-one')
-- require('colorschemes.vscode')
-- require('colorschemes.pastel')
-- require('colorschemes.mfd')

--------------------------------------------------------------------------------
-- Installed
--------------------------------------------------------------------------------

-- require('colorschemes.rose-pine')
-- require('colorschemes.kissaten')
require('colorschemes.blade-runner')
