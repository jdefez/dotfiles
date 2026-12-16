# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with
code in this repository.

## Overview

This is a personal Neovim configuration using Lua and the built-in `vim.pack`
package manager. It targets **Neovim 0.13** and is designed for PHP
development with a focus on minimal dependencies and native Neovim features.

A migration plan to adopt 0.13 features is tracked in
`.local/plans/neovim-0.13-migration.md`.

## Package Management

This configuration uses Neovim's native package manager (`vim.pack`) instead of
external plugin managers like Lazy or Packer.

### Commands (built into Neovim 0.13, `:h vim.pack-commands`)

No custom commands (the former `:PackUpdate` / `:PackDelete` were removed).

- **Update all packages**: `:packupdate` — downloads updates and opens a
  review tabpage: `:write` confirms, `:quit` discards (`!` skips the review)
- **Update specific packages**: `:packupdate <name> ...`
- **Review updates without fetching**: `:packupdate ++offline`
- **Sync to lockfile revisions**: `:packupdate ++lockfile` (fresh machine,
  or after pulling the dotfiles)
- **Delete packages**: `:packdel <name> ...` — only inactive plugins: remove
  the `vim.pack.add` spec and restart first, or use `:packdel!`;
  `:packdel ++all` removes every inactive plugin
- **Health check**: `:checkhealth vim.pack`

### Adding New Plugins

Plugins are declared in `lua/plugins/*.lua` files using:

```lua
vim.pack.add({
    { src = "https://github.com/username/plugin-name" },
})
```

`vim.pack.add()` installs missing plugins on startup, after a confirmation
prompt. Spec fields are only `src`, `name`, `version` and `data`: other keys
(e.g. `branch`, `as`) are silently ignored. The lock file
`nvim-pack-lock.json` (path set by `'packlockfile'`, default location) tracks
installed plugin revisions; commit it.

**IMPORTANT**: Plugin setup code (e.g., `require('plugin').setup({})`) must be
placed in the same file where `vim.pack.add()` declares the plugin. Each plugin
file is responsible for both declaration and configuration.

## Architecture

### Directory Structure

```
init.lua                   -- Entry point, loads all modules
nvim-pack-lock.json        -- Package version lock file
after/ftplugin/php.lua     -- PHP filetype settings (commentstring)
lua/
├── modules/               -- Custom modules
│   ├── session_helper.lua -- Session and directory management
│   ├── pint.lua           -- Laravel Pint formatter for PHP
│   └── collection.lua     -- Table/collection helper
├── configs/
│   ├── options.lua        -- Neovim options
│   └── lsp.lua            -- LSP server config, attach logic, diagnostics
├── plugins/               -- Plugin declarations AND setup
│   ├── init.lua           -- Plugin loader (order matters)
│   ├── plenary.lua        -- Dependency loaded first
│   ├── icons.lua          -- mini.icons (mocks nvim-web-devicons)
│   ├── treesitter.lua     -- nvim-treesitter (main branch) parsers
│   ├── lsp.lua            -- Mason, lspconfig, phpactor, sonarqube, ...
│   ├── ui.lua             -- ui2, mini.*, dropbar, auto-save, ...
│   ├── git.lua            -- gitsigns, diffview, neogit
│   ├── edit.lua           -- surround, pairs, todo-comments, supermaven, ...
│   └── move.lua           -- fyler, mini.pick, flash, quicker, outline
├── commands/
│   ├── init.lua           -- Commands loader
│   ├── copy-path.lua      -- :Copypath
│   └── term.lua           -- :Term
├── colorschemes/          -- One file per colorscheme (declares + sets up)
│   └── init.lua           -- Picks the active colorscheme
└── keymaps.lua            -- All keybindings (loaded after plugins)
```

### Initialization Flow

Loading order in `init.lua` (order matters):
1. Configure `session_helper` with dotfiles-specific project directories
2. Load configs: `configs.options` and `configs.lsp`
3. Load plugins via `plugins/init.lua` (plenary first, it is a dependency)
4. Load custom commands via `commands/init.lua`
5. Load keymaps: `keymaps.lua`
6. Load colorscheme: `colorschemes/init.lua`

### Session Management

The custom `session_helper` module (`lua/modules/session_helper.lua`) changes
directory after a session is read (hooked into `mini.sessions` via
`hooks.post.read` in `lua/plugins/ui.lua`).

**For the dotfiles repository**: changes to the subdirectory matching the
session name (configured in `init.lua`):
- "neovim" → `~/dotfiles/nvim/.config/nvim`
- "ghostty" → `~/dotfiles/ghostty/.config/ghostty`
- "git" → `~/dotfiles/git/`
- "phpactor" → `~/dotfiles/phpactor/.config/phpactor`
- "fish" → `~/dotfiles/fish/.config/fish`

**For other projects**: changes to the git root directory.

## LSP Configuration

### Enabled LSP Servers

Enabled with `vim.lsp.enable()` in `lua/configs/lsp.lua`:
- `jsonls` (JSON)
- `lemminx` (XML)
- `lua_ls` (Lua, with Neovim runtime library settings)
- `phpactor` (PHP)
- `yamlls` (YAML)

SonarLint is also started through `sonarqube.nvim` (`lua/plugins/lsp.lua`).

### Installing LSP Servers

Use Mason: `:Mason`

**Phpactor**: configured in `lua/plugins/lsp.lua`, installed to
`stdpath("data")/mason/packages/phpactor/phpactor.phar`. The plugin's
lspconfig integration is disabled (`lspconfig.enabled = false`).

**lua_ls**: configured with `vim.lsp.config()` BEFORE `vim.lsp.enable()`.

### LSP Features

- Native LSP completion with autotrigger, enabled on `LspAttach`
  (`completeopt` has `preselect`: honours the server's preselected item)
- Inlay hints enabled on attach when supported (toggle: `<leader>lh`)
- Diagnostics use emoji signs: 💥 (error), ⚠️ (warn), 💡 (info), 🤘 (hint)
- Virtual text and virtual lines disabled — use `<leader>lw` for a float
- Rounded borders everywhere via `winborder = "rounded"`
- PHP formatting uses Laravel Pint (`lua/modules/pint.lua`), other
  filetypes use `vim.lsp.buf.format()`

## Custom Commands

- `:Copypath [filename|relative|absolute]` — copy buffer path to clipboard
  (`lua/commands/copy-path.lua`)
- `:Term [vertical|horizontal]` — open/reuse a terminal split
  (`lua/commands/term.lua`). In the terminal: `t`/`<C-t>` hide,
  `x`/`<C-x>` close.

## Keymaps

Leader key is `<space>`. All keymaps live in `lua/keymaps.lua`.
`mini.clue` (configured at the top of `keymaps.lua`) shows available keymaps
after `<leader>`.

### Leader Groups

- `<leader>b` - Buffers
  - `bd`/`bD` delete / force delete, `bo` delete others, `bf` find, `bn` new,
    `br` update & source, `bR` save all & `:restart`, `bp`/`bP` copy
    filename / relative path
- `<leader>c` - Multicursor: `cc` clear cursors
- `<leader>f` - Files
  - `ff` find files, `fe` file explorer (fyler), `fo` focus current file
    in fyler, `fh` help, `fl` grep current file lines, `fn` global note,
    `fr` resume picker, `fW` live grep, `fw` grep word under cursor
- `<leader>g` - Git
  - `go` Neogit, `gh`/`gH` pick hunks (buffer/all), gitsigns (buffer-local):
    `gs` stage, `gu` reset, `gp` preview, `gi` preview inline,
    `gQ` quickfix, `gb` toggle blame
- `<leader>l` - LSP
  - `la` code actions (fastaction), `ld` definition, `lf` format,
    `lh` toggle inlay hints, `li` implementation, `lk` hover,
    `lo` outline, `lr` references, `ls`/`lS` workspace/document symbols,
    `lw` diagnostic float, `lW` diagnostics loclist
  - Built-in 0.13 LSP maps also work (`:h lsp-defaults`): `grn` rename,
    `gra` code action, `grr` references, `gri` implementation,
    `grt` type definition, `gO` document symbols, `K` hover,
    `<C-w>d` diagnostic float, `<C-s>` (insert) signature help
- `<leader>p` - PHP: `pm` Phpactor context menu
- `<leader>q` - Quickfix: `qt` toggle (quicker.nvim)
- `<leader>s` - Sessions (mini.sessions): `sd` delete, `sn` new, `sr` read,
  `sw` write
- `<leader>t` - Terminal: `tl` vertical, `tj` horizontal

### Other Keymaps

- `jk` (insert) → Escape
- `<esc>` → Insert/Visual: leave mode (multicursors kept) + clear search
  highlight; Normal: clear search highlight + multicursors
- `Y` → yank to end of line
- `<C-h/j/k/l>` → move between splits
- `s` → Flash jump; `r` (operator-pending) → remote Flash
- `[[` / `]]` → previous/next LSP document highlight
- `<leader>;` → Dropbar: pick a winbar symbol; `[;` / `];` → start of
  current / next context
- Treesitter selection: `<CR>` (normal, file buffers only) starts on the node
  under cursor; visual `<CR>`/`<BS>` → built-in `an`/`in` (expand/shrink).
  Other defaults: `]n`/`[n`, `]N`/`[N` (extend to sibling), `al`/`il`
- Multicursor (built-in, `:h multicursor`, summary in `keymaps.lua`):
  defaults `Q` toggle, `zq{motion}` cursors at every target, `]C`/`[C`
  jump, `gQ` restore. `<C-l>` intentionally overrides the 0.13 default that
  clears multicursors (split navigation) → `<esc>` / `<leader>cc` clear them
- `<esc>` (terminal) → normal mode

Note: since Neovim 0.13, `Q` is the built-in multicursor toggle (it no longer
replays the last macro — use `@@`).

## Key Plugins

- **Navigation**: fyler.nvim, mini.pick, flash.nvim, quicker.nvim,
  outline.nvim
- **Editing**: nvim-surround, mini.pairs, mini.indentscope,
  todo-comments.nvim, supermaven-nvim (`<Tab>` accept,
  `<C-]>` clear, `<C-w>` accept word)
- **UI**: built-in ui2 (`vim._core.ui2`), mini.statusline, mini.cmdline,
  mini.clue, mini.animate (cursor animation off), mini.extra,
  mini.bufremove, dropbar.nvim (winbar breadcrumbs), virtcolumn.nvim,
  auto-save.nvim, render-markdown.nvim, global-note.nvim
- **Git**: gitsigns.nvim, diffview.nvim, neogit
- **LSP**: nvim-lspconfig, mason.nvim, phpactor.nvim, sonarqube.nvim,
  fastaction.nvim, lsp_signature.nvim, lsp-document-highlight.nvim
- **Sessions**: mini.sessions (autowrite on, autoread off)
- **Treesitter**: nvim-treesitter (`main` branch)

## Development Workflow

### Editing Configuration Files

1. Make changes to Lua files
2. `<leader>br` updates (saves) and sources the current buffer
3. For a full reload use `<leader>bR` (`:wall | restart`) or `ZR`; the
   session (layout, buffers, cwd) is restored

### Adding a New Plugin

1. Pick the matching file in `lua/plugins/` (or `lua/colorschemes/`)
2. Declare it with `vim.pack.add({ { src = "https://github.com/..." } })`
3. Add its setup code in the same file
4. Restart Neovim (`:restart`) — `vim.pack.add()` installs it
5. Add keymaps in `lua/keymaps.lua` and a `mini.clue` group if needed

### Common File Locations

- **Keybindings**: `lua/keymaps.lua`
- **Options**: `lua/configs/options.lua`
- **LSP servers & diagnostics**: `lua/configs/lsp.lua`
- **LSP plugins**: `lua/plugins/lsp.lua`
- **Colorscheme selection**: `lua/colorschemes/init.lua`
- **Custom commands**: `lua/commands/*.lua`

## Notes

- Part of a larger dotfiles repository managed with GNU Stow
- Runs on macOS (Neovim installed with Homebrew)
- Uses the system clipboard (`clipboard=unnamedplus`)
- Treesitter folding (`foldexpr`), switched to LSP folding (`vim.lsp.foldexpr`
  + `foldtext`) on `LspAttach` when the server supports `foldingRange`
  (lua_ls yes, phpactor no); all folds open by default (`foldlevel=99`)
- `switchbuf=useopen,uselast`: LSP definition/implementation reuse a window
  already showing the target file
- fyler (tracks `main`) is the directory explorer: the 0.13 built-in one
  (`:h dir`) is disabled with `vim.g.loaded_nvim_dir_plugin` in
  `lua/plugins/move.lua`; a custom `on_rename` hook keeps renamed open
  buffers writable
- Color column at 80 characters
