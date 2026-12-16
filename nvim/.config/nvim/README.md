
# How to install this repo

Inspired from : [NEVER lose dotfiles again with GNU Stow](https://www.youtube.com/watch?v=NoFiYOqnC4o)

1. Install GNU stow
```bash
# linux
$ sudo apt-get install stow
# macos
$ brew install stow
```
2. git clone this repo
3. CD dotfiles directory
4. Stow dotfiles/nvim to create a .config/nvim simlink with the home directory

# Neovim requirements

- Neovim **0.13** (Homebrew: `brew install neovim`) — the config relies on
  `vim.pack`, `:packupdate`/`:packdel`, ui2 and the built-in multicursor
- On a fresh machine, after stowing: start `nvim`, confirm the plugin
  install, then `:packupdate ++lockfile` to sync plugins to
  `nvim-pack-lock.json`
