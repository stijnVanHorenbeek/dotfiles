# dotfiles

Personal macOS development environment. Files in this repository are linked into `$HOME` and XDG config paths.

## What is managed

| Area | Files |
| --- | --- |
| Shell | `.zprofile`, `.zshrc` |
| Editors | `nvim/`, `.ideavimrc` |
| Terminal | `ghostty/`, `tmux/.tmux.conf` |
| Window manager | `aerospace/` |
| Scripts | `bin/` |

## Layout policy

- Personal script sources live in repo `bin/` and are symlinked into `~/.local/bin`.
- `~/.local/bin` stays in `PATH` and remains runtime location for local scripts.
- Work-only scripts live in `~/.work/bin`.
- Downloaded binaries live outside this repo.
- Personal zsh completions live in `~/.local/share/zsh/site-functions`.
- Work-only zsh completions live in `~/.work/share/zsh/site-functions`.
- Generated zsh completion cache lives in `~/.cache/zsh/zcompdump`.
- Top-level shell state like `~/.zcompdump*`, `~/.zhistory`, and `~/.zsh_history` should not exist.

Generate completions once into the right directory instead of sourcing them on every shell startup:

```sh
kubectl completion zsh > ~/.local/share/zsh/site-functions/_kubectl
```

## Requirements

Core tools:

```sh
brew install neovim tmux fzf ripgrep fd tree-sitter-cli stylua
```

Optional tools used by this config:

```sh
brew install nvm borders
brew install --cask ghostty nikitabobko/tap/aerospace font-jetbrains-mono-nerd-font
```

Tmux plugins use TPM. Install it once:

```sh
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

Then start tmux and press `prefix + I` to install plugins.

## Install links

From repository root:

```sh
mkdir -p ~/.config ~/.local/bin

ln -sfn "$PWD/nvim" ~/.config/nvim
ln -sfn "$PWD/ghostty" ~/.config/ghostty
ln -sfn "$PWD/aerospace" ~/.config/aerospace
ln -sfn "$PWD/.zshrc" ~/.zshrc
ln -sfn "$PWD/.zprofile" ~/.zprofile
ln -sfn "$PWD/.ideavimrc" ~/.ideavimrc
ln -sfn "$PWD/tmux/.tmux.conf" ~/.tmux.conf

for script in "$PWD"/bin/*; do
  ln -sfn "$script" ~/.local/bin/"$(basename "$script")"
done
```

## Neovim

Config lives in `nvim/`. See [`nvim/README.md`](nvim/README.md) for keymaps and workflow notes.

## Tmux

- Mouse enabled.
- Status bar on top.
- Vi copy mode.
- `prefix + f` opens `tmux-sessionizer`.
- `prefix + r` reloads config.
- TPM plugins: Rosé Pine theme, sensible defaults, Vim/Tmux navigation.

## AeroSpace

AeroSpace config lives in `aerospace/aerospace.toml`.

Workspace defaults:

| Workspace | App |
| --- | --- |
| 1 | Chrome |
| 2 | Ghostty |
| 3 | Rider |
| 7 | Outlook |
| 8 | Spotify |
| 9 | Discord |
| 0 | Finder |

- Main movement uses `alt + hjkl`. 
- Move windows with `alt + shift + hjkl`.
- Join windows with `alt + shift + ;` + `alt + shift + hjkl`.
