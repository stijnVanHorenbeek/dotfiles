# dotfiles

Personal macOS/dev config. Managed by symlinking files from this repo into `$HOME`.

## Managed

Top-level:

- Shell: `.zshrc`, `.zprofile`, `.zshenv`, `.bashrc`, `.bash_profile`, `.profile`
- Git: `.gitconfig`, `git/ignore`
- Editors: `nvim/`, `.ideavimrc`
- Secrets tooling config: `.sops.yaml` (public key only)

XDG config:

- `aerospace/`
- `btop/`
- `ghostty/`
- `neofetch/`
- `tmux/`
- `gh/config.yml` only (`gh/hosts.yml` stays local; contains auth)

Scripts:

- Personal text scripts from `~/.local/bin` live in `bin/`
- Work-only helpers stay local in `~/.work/bin` and are not tracked
- Downloaded binaries stay local and untracked

## Neovim

Neovim config lives in `nvim/`.

Required tools:

```sh
brew install neovim tree-sitter-cli stylua
```

## Restore links

From repo root:

```sh
ln -sfn "$PWD/nvim" ~/.config/nvim
ln -sfn "$PWD/tmux" ~/.config/tmux
ln -sfn "$PWD/ghostty" ~/.config/ghostty
ln -sfn "$PWD/aerospace" ~/.config/aerospace
ln -sfn "$PWD/git" ~/.config/git
ln -sfn "$PWD/btop" ~/.config/btop
ln -sfn "$PWD/neofetch" ~/.config/neofetch
ln -sfn "$PWD/.zshrc" ~/.zshrc
ln -sfn "$PWD/.gitconfig" ~/.gitconfig
```

Current pre-migration originals were moved to `~/.dotfiles-backup-*`.
