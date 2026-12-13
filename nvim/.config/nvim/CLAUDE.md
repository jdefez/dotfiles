# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with
code in this repository.

## Overview

This is a personal Neovim configuration using Lua and the built-in `vim.pack`
package manager (Nvim 0.13). The configuration is designed for PHP development
with a focus on minimal dependencies and native Neovim features.

## Neovim Installation

Neovim is installed and updated with [bob](https://github.com/MordechaiHadad/bob)
(`cargo install bob-nvim`), currently on the **stable** channel: upgrade with
`bob update stable`, switch with `bob use nightly`. The binary lives in
`~/.local/share/bob/nvim-bin` (on PATH via `fish_user_paths`). No more AppImage.

## Package Management

This configuration uses Neovim's native package manager (`vim.pack`) instead of
external plugin managers like Lazy or Packer. `vim.pack` requires Neovim 0.12+;
this config targets 0.13.

### Commands

Built into Nvim 0.13 (`:h vim.pack-commands`), no custom commands:
- **Update all plugins**: `:packupdate` - downloads updates and opens a review
  tabpage: `:write` confirms, `:quit` discards (`:packupdate!` skips the review)
- **Update specific plugins**: `:packupdate <name> ...`
- **Sync to the lockfile**: `:packupdate ++lockfile` (`++offline` skips downloading)
- **Delete plugins**: `:packdel <name> ...` (only inactive plugins: remove the
  `vim.pack.add` spec and restart first, or use `:packdel!`); `:packdel ++all`
  removes all inactive plugins

### Adding New Plugins

Plugins are declared in `lua/plugins/*.lua` files using:

```lua
vim.pack.add({
    { src = "https://github.com/username/plugin-name" },
})
```

Missing plugins are installed by the `vim.pack.add()` call itself on the next
start (e.g. `:restart`), after a confirmation prompt (`opts.confirm`, default
true). The package lock file `nvim-pack-lock.json` tracks installed plugin
versions; commit it. Spec fields are only `src`, `name`, `version` and `data`:
other keys (e.g. `branch`, `as`) are silently ignored.

**IMPORTANT**: Plugin setup code (e.g., `require('plugin').setup({})`) must be
placed in the same file where `vim.pack.add()` declares the plugin. Each plugin
file is responsible for both declaration and configuration.

## Architecture

### Directory Structure

```
init.lua                   -- Entry point, loads all modules
nvim-pack-lock.json        -- Package version lock file
after/ftplugin/php.lua     -- PHP buffer-local settings (commentstring)
lua/
├── modules/               -- Custom modules
│   ├── session_helper.lua -- Session and directory management
│   └── pint.lua           -- Laravel Pint formatter for PHP (`<leader>lf`)
├── configs/               -- Configuration files
│   ├── options.lua        -- Neovim options (+ completion border, yank highlight autocmds)
│   └── lsp.lua            -- LSP servers (vim.lsp.config/enable), LspAttach, diagnostics
├── plugins/               -- Plugin declarations AND setup
│   ├── init.lua           -- Plugins loader (order matters)
│   ├── plenary.lua        -- Dependency loaded first
│   ├── icons.lua          -- mini.icons (also mocks nvim-web-devicons)
│   ├── treesitter.lua     -- nvim-treesitter (main branch), parser installs
│   ├── lsp.lua            -- lspconfig, phpactor, sonarqube, mason, fastaction
│   ├── ui.lua             -- ui2, mini.*, dropbar, auto-save, render-markdown
│   ├── git.lua            -- neogit, gitsigns, codediff
│   ├── edit.lua           -- surround, mini.pairs, mini.indentscope, todo-comments, supermaven
│   ├── move.lua           -- fyler, mini.pick, flash, quicker, outline
│   └── utils.lua          -- lua-collection (Lua table utilities)
├── colorschemes/          -- One file per theme; init.lua loads one (rose-pine)
│   └── init.lua           -- and sets highlight overrides on `ColorScheme`
├── commands/              -- Custom commands
│   ├── init.lua           -- Commands loader
│   ├── copy-path.lua      -- :Copypath
│   └── term.lua           -- :Term terminal split
└── keymaps.lua            -- All keybindings (loaded after plugins)
```

### Initialization Flow

Loading order in `init.lua` (order matters):
1. Configure the `session_helper` module with dotfiles-specific project directories
2. Load configs: `configs/options` and `configs/lsp`
3. Load all plugins in order (`plugins/init.lua`: plenary, icons, treesitter, lsp,
   ui, git, edit, move, utils; plenary first as it's a dependency)
4. Load custom commands (`commands/init.lua`): `copy-path`, `term`
5. Load keymaps: `keymaps.lua`
6. Load the colorscheme: `colorschemes/init.lua`

### Session Management

The custom `session_helper` module (`lua/modules/session_helper.lua`) provides
intelligent directory switching:

**For dotfiles repository**: When loading a session, it automatically changes
to the correct subdirectory based on session name:
- Session "neovim" → `~/dotfiles/nvim/.config/nvim`
- Session "ghostty" → `~/dotfiles/ghostty/.config/ghostty`
- Session "git" → `~/dotfiles/git/`
- Session "phpactor" → `~/dotfiles/phpactor/.config/phpactor`

**For other projects**: Automatically finds and changes to the git root directory.

This is hooked into `mini.sessions` via the `hooks.post.read` callback in `lua/plugins/ui.lua`.

## LSP Configuration

### Enabled LSP Servers

Servers are enabled using `vim.lsp.enable()` in `lua/configs/lsp.lua`:
- `jsonls` (JSON)
- `lemminx` (XML)
- `lua_ls` (Lua - with special Neovim development configuration)
- `phpactor` (PHP - special configuration)
- `yamlls` (YAML)

### Installing LSP Servers

Use Mason to install language servers:
```vim
:Mason
```

**Phpactor special case**: Configured in `lua/plugins/lsp.lua` with custom
installation settings. The plugin is installed to
`stdpath("data")/mason/packages/phpactor/` and uses `phpactor.phar`. LSPConfig
integration is disabled (`lspconfig.enabled = false`) in favor of direct
configuration.

**Lua_ls special case**: Configured in `lua/configs/lsp.lua` using `vim.lsp.config()` with Neovim development settings including workspace library paths and LuaJIT runtime configuration.

### LSP Features

- Native LSP completion enabled on attach with autotrigger (`LspAttach` autocmd in `lua/configs/lsp.lua`)
- Inlay hints automatically enabled on LSP attach if server supports them (same autocmd; toggle with `<leader>lh`)
- **sonarqube.nvim** adds SonarLint analysis as an extra language server (`lua/plugins/lsp.lua`)
- Diagnostics use emoji signs: 💥 (error), ⚠️ (warn), 💡 (info), 🤘 (hint)
- Virtual text disabled - use `<leader>lw` to show diagnostics in float
- Floating windows use rounded borders

## Custom Commands

### `:Copypath` Command

Defined in `lua/commands/copy-path.lua`:
- `:Copypath` or `:Copypath filename` - Copy filename to clipboard
- `:Copypath relative` - Copy relative path to clipboard
- `:Copypath absolute` - Copy absolute path to clipboard

### `:Term` Command

Defined in `lua/commands/term.lua`: `:Term [vertical|horizontal]` opens one
reusable terminal in a split (focuses it if already visible in the tab).
Terminal-buffer maps: normal `t` / terminal `<C-t>` hide it, normal `x` /
terminal `<C-x>` close it, terminal `<C-h>` / `<C-k>` move to the left/upper window.

## Keymap Groups

Leader key is `<space>`. All keymaps are defined in `lua/keymaps.lua`.

**Keymap discovery**: Uses `mini.clue` configured at the top of `keymaps.lua` to show available keymaps when you press `<leader>`.

### Leader Key Groups

- `<leader>b` - Buffer operations (delete, delete others, find, new, update & source, copy path)
- `<leader>c` - Multicursor (clear cursors)
- `<leader>f` - File/Find operations (uses mini.pick for files, grep, help)
- `<leader>g` - Git operations (Neogit, CodeDiff, gitsigns hunks)
- `<leader>l` - LSP operations (actions, definition, format, implementation, diagnostics, hover, rename, references, symbols, outline)
- `<leader>p` - PHP/Phpactor operations (context menu)
- `<leader>q` - Quickfix operations (toggle with quicker.nvim)
- `<leader>s` - Session operations (mini.sessions: delete, new, read, write)
- `<leader>t` - Terminal (`:Term` vertical/horizontal)

### Special Keymaps

- `jk` in insert mode → ESC
- `<esc>` → Insert/Visual: leave mode (multicursors kept) + clear search highlights; Normal: clear search highlights + multicursors
- `s` (normal/visual/operator) → Flash jump (`S` / `R` treesitter maps are disabled: `S` conflicts with surround)
- `r` (operator mode) → Remote flash
- `<leader>;` → Dropbar: pick a winbar symbol; `[;` / `];` → start of current / next context
- `<Esc>` (terminal mode) → back to normal mode
- `<C-h/j/k/l>` → Navigate between splits (`<C-l>` intentionally overrides the 0.13 default that clears multicursors; `<esc>` clears them instead)

### Buffer Operations (`<leader>b`)

- `<leader>bd` - Delete buffer
- `<leader>bD` - Force delete buffer
- `<leader>bf` - Find buffers (mini.pick)
- `<leader>bn` - New buffer
- `<leader>bo` - Delete all other file buffers (keeps window layout and the `:Term` terminal; prompts on unsaved changes)
- `<leader>br` - Update and source current file
- `<leader>bp` - Copy filename (`:Copypath filename`)
- `<leader>bP` - Copy relative path (`:Copypath relative`)

### File Operations (`<leader>f`)

- `<leader>ff` - Find files (mini.pick)
- `<leader>fe` - File explorer (fyler, toggle)
- `<leader>fo` - File explorer on the current file (fyler, toggle)
- `<leader>fh` - Find help
- `<leader>fl` - Grep current file lines
- `<leader>fr` - Mini pick resume
- `<leader>fW` - Grep live
- `<leader>fw` - Grep word under cursor

### Git Operations (`<leader>g`)

- `<leader>go` - Neogit (vsplit)
- `<leader>gd` - Toggle CodeDiff
- `<leader>gh` / `<leader>gH` - Pick hunks: buffer / all (mini.pick)
- `<leader>gs` - Stage hunk (gitsigns)
- `<leader>gu` - Reset hunk
- `<leader>gp` / `<leader>gi` - Preview hunk / inline
- `<leader>gQ` - All hunks to quickfix
- `<leader>gb` - Toggle line blame

### LSP Operations (`<leader>l`)

- `<leader>la` - Display code actions (fastaction)
- `<leader>ld` - Go to definition
- `<leader>lf` - Format buffer
- `<leader>li` - Go to implementation
- `<leader>lh` - Toggle inlay hints
- `<leader>lk` - Hover documentation
- `<leader>ll` - Diagnostics to location list
- `<leader>ln` - Rename symbol
- `<leader>lo` - Toggle outline (outline.nvim)
- `<leader>lw` - Show diagnostic float
- `<leader>lW` - Diagnostics to quickfix
- `<leader>lr` - Find references (mini.pick)
- `<leader>ls` - Workspace symbols (mini.pick)
- `<leader>lS` - Document symbols (mini.pick)

Built-in 0.13 LSP maps also work (`:h lsp-defaults`): `grn` rename, `gra` code action,
`grr` references, `gri` implementation, `grt` type definition, `grx` run codelens,
`gO` document symbols, `K` hover, `<C-w>d` diagnostic float, `<C-s>` (insert) signature help.

### Other groups

- `<leader>pm` - Phpactor context menu (normal/visual)
- `<leader>qt` - Toggle quickfix (quicker.nvim)
- `<leader>sd` / `<leader>sn` / `<leader>sr` / `<leader>sw` - Session delete / new / read / write current
- `<leader>tl` / `<leader>tj` - Vertical / horizontal terminal (`:Term`)

### Multicursor (native, Nvim 0.13, `:h multicursor`)

No plugin: multicursor is built into Nvim 0.13. Config mappings:

- `<leader>cc` - Clear cursors
- `<esc>` - Insert/Visual: leave mode on every cursor (cursors kept); Normal: clear cursors

Native keys (from `:h multicursor`):

- `Q` - Toggle a cursor at the cursor position (`1Q` adds, `2Q` removes)
- `{Visual}Q` - A cursor on each selected line, at the cursor column (enables follow mode)
- `zq{motion}` - A cursor at each target of the motion until end of buffer: `zqw` every word, `zqgn` every search match, `zq*gvc` change each match of the word under the cursor
- `{Visual}zq{motion}` - Same, limited to the selection: `vipzqw` each word in the paragraph, `vipzq*` each match
- `q=` - Toggle follow mode: motions (`w`, `fx`, `*`, …) replay at each cursor
- `gQ` - Restore the previous cursors
- `]C` / `[C` - Jump to next/previous cursor (`]CQ` removes cursors one at a time)
- `g CTRL-A` - Insert an ascending number at each cursor (1, 2, 3, …)
- `<C-LeftMouse>` - Toggle a cursor at the click position
- `CTRL-L` - Clear cursors (overridden here by split navigation, use `<esc>`)
- Normal-mode commands, mappings, macros, and Insert-mode typing replay at each cursor; `u` undoes all cursors at once; registers are per-cursor

## Key Plugins

### Navigation & Editing

- **flash.nvim** - Fast motion with `s`
- **fyler.nvim** - File explorer (`<leader>fe`), `stable` version, git extension; hijacks directory buffers
- **nvim-surround** - Surround text objects
- **mini.pairs** - Auto-pair brackets and quotes
- **outline.nvim** - Code outline viewer (`<leader>lo`)

### UI

- **mini.statusline** - Minimalist statusline
- **mini.cmdline** - Command line workflow (the UI itself is the built-in ui2)
- **mini.clue** - Keymap hints
- **mini.icons** - Icons (mocks nvim-web-devicons for dropbar and others)
- **mini.animate** - Smooth animations (cursor animation disabled)
- **dropbar.nvim** - Winbar breadcrumbs (`<leader>;` pick, `[;` / `];` contexts)
- **mini.indentscope** - Indent scope visualization
- **virtcolumn.nvim** - Virtual column indicator
- **auto-save.nvim** - Automatic file saving
- **render-markdown.nvim** - Markdown rendering with LSP completion support

### Git

- **neogit** - Git interface (`<leader>go`)
- **codediff.nvim** - Git diff viewer (`<leader>gd`)
- **gitsigns.nvim** - Git signs in gutter, hunk actions

### LSP & Completion

- **nvim-lspconfig** - LSP configuration
- **phpactor.nvim** - PHP language server with custom installation
- **sonarqube.nvim** - SonarLint analysis
- **mason.nvim** - LSP server installer
- **fastaction.nvim** - Quick code actions (`<leader>la`)
- **supermaven-nvim** - AI completion (Tab to accept, Ctrl+] to clear, Ctrl+w to accept word)

### Utility

- **mini.pick** - Fuzzy finder
- **mini.extra** - Extra mini.nvim modules
- **mini.sessions** - Session management
- **mini.bufremove** - Safe buffer deletion
- **quicker.nvim** - Enhanced quickfix (`<leader>qt`)
- **todo-comments.nvim** - Highlight and search TODO comments
- **lua-collection** - Fluent table utilities for Lua (own plugin)

## Development Workflow

### Editing Configuration Files

1. Make changes to Lua files
2. Use `<leader>br` to update (save) and source the current buffer
3. For full reload, restart Neovim or `:source init.lua`

### Adding a New Plugin

1. Identify the appropriate plugin file in `lua/plugins/` (ui, lsp, git, edit, move, etc.)
2. Add the plugin declaration with `vim.pack.add({ { src = "https://github.com/..." } })`
3. Add the plugin's setup code (e.g., `require('plugin').setup({})`) in the same file
4. Restart Neovim (`:restart`): `vim.pack.add()` asks to confirm, then installs the plugin
5. Add keymaps in `lua/keymaps.lua` if needed

### Modifying Keymaps

All keymaps are centralized in `lua/keymaps.lua`. After editing, use `<leader>br` to reload, or restart Neovim.

### Common File Locations

- **All keybindings**: `lua/keymaps.lua`
- **Neovim options**: `lua/configs/options.lua`
- **LSP server list**: `lua/configs/lsp.lua`
- **LSP server configs**: `lua/configs/lsp.lua` (lua_ls via `vim.lsp.config()`), `lua/plugins/lsp.lua` (phpactor)
- **Colorscheme**: `lua/colorschemes/init.lua`
- **Plugin declarations**: `lua/plugins/*.lua` (choose appropriate category file)
- **Custom commands**: `lua/commands/*.lua`

## Notes

- This configuration is part of a larger dotfiles repository managed with GNU Stow
- The configuration targets Linux
- Uses system clipboard by default (`clipboard=unnamedplus`)
- Treesitter folding (`foldexpr = vim.treesitter.foldexpr`), all folds open at start (`foldlevel=99`)
- Color column set at 80 characters
- Inlay hints enabled automatically when LSP server supports them
