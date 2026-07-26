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

Generate completions once into the right directory instead of sourcing them on every shell startup (for example, write kubectl completion output to `~/.local/share/zsh/site-functions/_kubectl`).

## Install

Fresh Mac:

```sh
git clone <repo> ~/repositories/personal/dotfiles
cd ~/repositories/personal/dotfiles
./bin/dotfiles install
```

If `git` is not available yet, run `xcode-select --install` first and retry after the installer finishes. The script will also detect this and exit early with instructions if CLT is missing.

After the first install, `dotfiles` is symlinked into `~/.local/bin` and available everywhere:

```sh
dotfiles install   # re-run / update
dotfiles doctor    # check machine state
```

Install extra Homebrew packages in same pass:

```sh
dotfiles install dotnet
```

The script is idempotent. It:

- re-execs itself with Homebrew bash (5+) on first run — macOS ships bash 3.2
- installs/checks Xcode Command Line Tools and Homebrew; exits early with instructions if CLT installer is triggered
- installs tracked Homebrew formulae and casks used by this config (bash, neovim, tmux, fzf, ripgrep, fd, go, python3, rustup-init, kubectl, helm, k9s, kubectx, krew, nvm, bun, aerospace, JetBrains Mono Nerd Font); Ghostty is installed separately and manages its own updates
- accepts extra Homebrew packages after `install`, for example `dotfiles install dotnet`
- skips the upgrade step on first install; runs it on subsequent installs
- installs programming runtimes: Go, Rust (`cargo` via `rustup-init`), Node LTS through `nvm`, and Bun via bun.sh
- installs TPM and tmux plugins when missing
- generates zsh completions for installed Kubernetes tools
- creates required XDG/local directories
- links dotfiles and config directories
- links repo `bin/*` into `~/.local/bin`
- backs up existing non-symlink targets into `~/.dotfiles-backup-*`
- reports outdated tracked Homebrew packages in `doctor` without upgrading them
- runs `brew cleanup --prune=all` at end of `install`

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
