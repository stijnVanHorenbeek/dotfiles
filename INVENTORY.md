# Dotfiles inventory

Purpose: decide what belongs in git, what stays local, and what goes to void.

Status note: initial copy/symlink pass already happened, but nothing committed. Originals live in `~/.dotfiles-backup-20260514-153741`.

## Legend

- `track`: keep in this repo and symlink from `$HOME`
- `maybe`: review before tracking
- `local`: keep on machine, do not track
- `void`: delete after confirmation
- `never`: secrets/auth/state/cache; never commit

## Needs serious cleanup, and better way of organizing 
### Maybe look for an alternative for oh-my-zsh, maybe Antidote or move to Starship

| Path | Action | Reason |
| --- | --- | --- |
| `.zshrc` | track | interactive shell config |
| `.zprofile` | track | login shell/Homebrew/.NET path |
| `.zshenv` | track | always-loaded zsh env; tiny cargo hook |
| `.bashrc` | track | fallback bash config |
| `.bash_profile` | track | fallback bash login path |
| `.profile` | track | generic shell fallback |

## Review

| Path | Action | Reason |
| --- | --- | --- |
| `tmux/` | track | tmux config |
| `aerospace/aerospace.toml` | track | window manager config | 
| `.ideavimrc` | track | JetBrains Vim bindings |

## Track: core config

| Path | Action | Reason |
| --- | --- | --- |
| `nvim/` | track | primary editor config |
| `.gitconfig` | track | global Git config; no secrets seen |
| `git/ignore` | track | global Git excludes |
| `ghostty/` | track | terminal config/theme |

## Maybe track: small app config

| Path | Action | Reason |
| --- | --- | --- |
| `btop/` | maybe | UI prefs; harmless but low value |
| `neofetch/` | maybe | cosmetic/nostalgia config |
| `gh/config.yml` | maybe | safe GitHub CLI prefs; do **not** track `hosts.yml` |

## Maybe track: local scripts

Current text scripts copied from `~/.local/bin` into `bin/`.

| Script | Action | Reason |
| --- | --- | --- |
| `bin/tmux-sessionizer` | track | used by tmux binding |
| `bin/git-azdo-transport` | track | used by `.zshrc` Git wrapper |
| `bin/acr` | maybe | work helper; no static secret, but work-specific |
| `bin/azdo_schema` | maybe | work helper; fetches token dynamically |
| `bin/cleanup-git-tags` | maybe | useful Git helper |
| `bin/migrate-values` | maybe | work-specific migration helper |
| `bin/peek_image` | maybe | container helper |
| `bin/promote-acr-tag` | maybe | work helper |
| `bin/psql_auth` | maybe | work helper; token dynamic, no static secret seen |
| `bin/token` | maybe | work auth helper; token dynamic, but sensitive workflow |
| `bin/worktrees` | maybe | big personal helper; likely track if still used |
| `bin/rider` | maybe | tiny app launcher |
| `bin/test_identity` | maybe | work smoke-test helper |
| `bin/marten-docs-mcp` | void | uninstalled; local install/cache removed |
| `bin/pick_location` | void? | old yabai script; appears buggy (`app_name` vs `application_name`) |

## Local only: user/app state

| Path | Action | Reason |
| --- | --- | --- |
| `.config/gh/hosts.yml` | never | GitHub auth token |
| `.config/github-copilot/` | never | Copilot auth/state |
| `.azure/` | never | Azure auth/cache |
| `.azure-devops/` | never | Azure DevOps state; eventually move under `~/.work` |
| `.azure-devops-token` | never | token file; eventually move under `~/.work` |
| `.kube/` | never | cluster credentials/context |
| `.docker/` | never | Docker auth/state |
| `.ssh/` | never | SSH keys/config |
| `.npmrc` | never | work npm registry credentials; eventually move under `~/.work` via `NPM_CONFIG_USERCONFIG` |
| `.pi/` | local | coding agent state/cache/todos |
| `.config/.pi/` | local | pi local config/todos |
| `.config/k9s -> ~/Library/Application Support/k9s` | local | app-managed symlink/state |
| `.config/ghui/` | local | app config/state |

## Local only: package managers, SDKs, caches

Never track these. Reinstall/regenerate instead.

| Path | Action | Reason |
| --- | --- | --- |
| `.bun/` | never | package/runtime install, huge |
| `.cargo/` | never | Rust install/cache, huge |
| `.rustup/` | never | Rust toolchains, huge |
| `.npm/` | never | npm cache, huge |
| `.npm-global/` | never | global npm packages |
| `.nvm/` | never | Node installs |
| `.yarn/` | never | Yarn cache/state |
| `.dotnet/` | never | .NET tools/cache |
| `.nuget/` | never | NuGet cache, huge |
| `.pyenv/` | never | Python versions |
| `.local/` | never | mixed installs/cache; track selected `~/.local/bin` text scripts only |
| `.cache/` | never | cache |
| `.pkg-cache/` | never | package cache |
| `.krew/` | never | kubectl plugin installs |
| `.tree-sitter/` | never | generated/parser cache |
| `.tmux/` | never | tmux plugin checkout state |
| `.vim/` | never | old vim state |

## Generated junk: void candidates

Safe to delete if not needed for active session/history.
is there a better way of doing this so that it does not stink up my home dir with these

| Path | Action | Reason |
| --- | --- | --- |
| `.DS_Store` | void | macOS Finder metadata |
| `.config/.DS_Store` | void | macOS Finder metadata |
| `.zcompdump*` | void | zsh completion cache |
| `.zhistory` | local/void | shell history; keep local if wanted |
| `.zsh_history` | local/void | shell history; keep local if wanted |
| `.bash_history` | local/void | shell history; keep local if wanted |
| `.lesshst` | void | less history |
| `.viminfo` | void | old vim state |
| `.node_repl_history` | void | REPL history |
| `.python_history` | void | REPL history |
| `.psql_history` | local/void | may contain useful SQL; do not track |
| `.CFUserTextEncoding` | local | macOS user state |

## Suspicious clutter: review then void

| Path | Action | Reason |
| --- | --- | --- |
| `.dotfiles-backup-20260514-153656` | void | empty failed migration backup |
| `.dotfiles-backup-20260514-153741` | local temporarily | originals from migration; delete after smoke test |
| `.runelite/` | local | game client data; delete if unused |
| `.storybook/` | lcoal | large app/cache dir; review |

## Current migration cleanup needed

Before committing:

1. Decide `maybe` entries.
2. Remove repo copies not chosen.
3. Re-point or restore symlinks for entries not chosen.
4. Delete obvious junk only after confirmation.
5. Run secret scan again:

```sh
rg -n -i '(token|secret|password|passwd|api[_-]?key|client[_-]?secret|private key|authorization|bearer|ghp_|github_pat|_authToken)' . --glob '!.git/**'
```

## Work-state containment idea

Problem: work tooling writes auth, secrets, caches, and cluster state into `$HOME` (`~/.microsoft/usersecrets`, `~/.azure`, `~/.kube`, NuGet caches, etc.). These should stay local and never enter dotfiles.

Future fix: use a work-only environment, preferably via `direnv` in work repo roots.

Suggested `.envrc` for work trees:

```sh
export DOTNET_CLI_HOME="$HOME/.work/dotnet"
export NUGET_PACKAGES="$HOME/.work/nuget/packages"
export AZURE_CONFIG_DIR="$HOME/.work/azure"
export KUBECONFIG="$HOME/.work/kube/config"
export XDG_CONFIG_HOME="$HOME/.work/config"
export XDG_DATA_HOME="$HOME/.work/share"
export XDG_CACHE_HOME="$HOME/.work/cache"
```

Expected effect:

- .NET user secrets move from `~/.microsoft/usersecrets` to work-scoped dotnet home
- Azure auth/cache move out of `~/.azure`
- kube contexts move out of `~/.kube`
- NuGet package cache can be separated from personal projects

Alternative: `workenv` shell function for manual opt-in, but `direnv` is harder to forget.

## Shell config cleanup idea

Current shell setup is functional but messy: `.zshrc`, `.zprofile`, `.zshenv`, `.bashrc`, `.bash_profile`, and `.profile` contain overlapping PATH setup and legacy tool hooks.

Future fix: reorganize shell config into small sourced files, for example:

```text
shell/
  env.zsh        # pure environment, safe for non-interactive shells
  path.zsh       # guarded PATH helpers
  aliases.zsh
  completions.zsh
  work.zsh       # optional workenv/direnv helpers
  legacy.zsh     # temporary quarantine before deletion
```

Goals:

- one place for PATH changes
- guard every optional tool path with `[[ -d ... ]]`
- keep `.zshenv` minimal
- keep login-only setup in `.zprofile`
- keep interactive-only aliases/completions in `.zshrc`
- remove stale Bash setup unless actually needed

## REPL/history cleanup idea

Current home dir collects random REPL/history files (`.python_history`, `.node_repl_history`, `.psql_history`, `.lesshst`, `.viminfo`, shell histories). These are useful sometimes but should not clutter top-level `$HOME` or enter git.

Future fix: centralize history/state where tools allow it, e.g. under `~/.local/state` or work-scoped state for work tools.

Potential targets:

```sh
export PYTHON_HISTORY="$HOME/.local/state/python/history"
export NODE_REPL_HISTORY="$HOME/.local/state/node/repl_history"
export PSQL_HISTORY="$HOME/.local/state/psql/history"
export LESSHISTFILE="$HOME/.local/state/less/history"
```

Need verify tool support/versions before adding globally. Work SQL history may belong under `~/.work/state` instead.

## HOME clutter from legacy tool defaults

Several tools still dump cache/config directly in `$HOME` (`~/.matplotlib`, `.templateengine`, language REPL histories, etc.). Prefer XDG-style locations when supported.

Potential future env moves:

```sh
export MPLCONFIGDIR="$HOME/.cache/matplotlib"
```

Only add these after checking tool behavior; some variables mix config and cache.

Additional work/npm containment:

```sh
export NPM_CONFIG_USERCONFIG="$HOME/.work/npm/npmrc"
```

This should move work Azure DevOps npm credentials out of top-level `~/.npmrc` once work env isolation is set up.

## tmux cleanup idea

Tmux config should be tracked in this repo (`tmux/.tmux.conf`). Runtime/plugin checkout state should stay local (`~/.tmux/plugins`).

Current setup works but needs review:

- `~/.config/tmux -> dotfiles/tmux`
- `~/.tmux.conf -> ~/.config/tmux/.tmux.conf`
- TPM plugins installed under `~/.tmux/plugins`
- plugins: `tpm`, `rose-pine/tmux`, `tmux-sensible`, `vim-tmux-navigator`

Future cleanup:

- decide if TPM is worth keeping or replace with manual/pluginless setup
- decide if `tmux-sensible` is still needed
- review `extended-keys` / `xterm-ghostty:extkeys`; may relate to Neovim TUI mode warnings
- simplify status-right if `kubectl config current-context` on redraw becomes slow/noisy
- avoid hardcoded/tilde paths where possible

## local bin cleanup idea

`~/.local/bin` currently mixes personal scripts, work scripts, downloaded binaries, and stale installers. This should be split.

Proposed layout:

```text
~/.local/bin      # personal/general tools only
~/.work/bin       # work-only scripts and binaries
```

Work shell/direnv should prepend:

```sh
export PATH="$HOME/.work/bin:$PATH"
```

Likely work-only commands to move later:

- `acr`
- `azdo_schema`
- `git-azdo-transport`
- `migrate-values`
- `promote-acr-tag`
- `psql_auth`
- `test_identity`
- `token`
- `appsettings_check`
- `kstatus`
- `readme-generator-for-helm`

Cleanup already done:

- removed stale `~/.local/bin/kubectl`
- removed stale `/usr/local/bin/kubectl` if possible; Homebrew `kubernetes-cli` owns current kubectl
- removed old `webi` installer
- removed dead `pick_location` yabai script

NuGet cleanup decision:

- removed `~/.nuget` (was mostly work package cache, ~8.7G)
- future work restores should use work-scoped cache via `NUGET_PACKAGES="$HOME/.work/nuget/packages"`

## zsh framework cleanup idea

`~/.oh-my-zsh` stays for now, but it is large and plugin-heavy for what is used. Future shell cleanup should consider replacing Oh My Zsh with a smaller setup:

- native zsh config + `compinit`
- `fzf-tab` only if still valuable
- minimal prompt/theme, or Starship if wanted
- no checked-in/generated plugin vendor trees

Current `.zshrc` only actively loads `git` and `fzf-tab`, so full Oh My Zsh may be overkill.

## Docker / Kind cleanup idea

Docker config stays local and must never be tracked (`~/.docker/config.json` contains registry auth/credential-store references). Docker Desktop/Kind storage needs separate review because disk usage tends to grow silently.

Review later:

- Docker Desktop disk image / containerd storage size
- unused images, containers, volumes, build cache
- Kind clusters and images retained inside Docker
- Docker CLI hooks/plugins in `~/.docker/config.json` (`ai`, `debug`, `scout`)
- whether Docker Scout is useful; `~/.docker/scout` cache was removed once

Useful commands:

```sh
docker system df
docker builder prune
docker image prune -a
docker volume ls
kind get clusters
```

## zsh completion cache cleanup idea

`~/.zcompdump*` was removed from top-level home. Future shell cleanup should move completion dump/cache away from `$HOME`, for example:

```sh
mkdir -p "$HOME/.cache/zsh"
compinit -d "$HOME/.cache/zsh/zcompdump"
```

Do this as part of shell config reorganization so Oh My Zsh / manual `compinit` do not recreate top-level `.zcompdump*` files.

## Migration backup cleanup reminder

Temporary pre-symlink backup still exists:

```text
~/.dotfiles-backup-20260514-153741
```

Delete after dotfiles repo is pruned, committed, and shell/editor smoke tests pass.

## Finder `.DS_Store` cleanup

Top-level `~/.DS_Store` was removed. Finder may recreate `.DS_Store` in directories it opens. You can reduce network/USB `.DS_Store` writes with:

```sh
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true
```

For local folders, macOS/Finder generally still creates them. Keep `.DS_Store` in `.gitignore`.

## tmux log cleanup

Removed stray top-level tmux client log:

```text
~/tmux-client-43067.log
```

If tmux logging is enabled again, logs should go under `~/.local/state/tmux/` or `~/.cache/tmux/`, never top-level `$HOME`.

## Vulkan SDK cleanup decision

Removed `~/VulkanSDK` (~2.2G) and stale Vulkan shell exports. SDKs should not live loose in `$HOME`; install per-project or use system/package-manager tooling when needed. For C/C++ projects, prefer project-local dependency setup and static linking where appropriate.

## Work bin split started

Moved work-only helper scripts out of the personal dotfiles repo and into local work scope:

```text
~/.work/bin/acr
~/.work/bin/azdo_schema
~/.work/bin/git-azdo-transport
~/.work/bin/migrate-values
~/.work/bin/promote-acr-tag
~/.work/bin/psql_auth
~/.work/bin/test_identity
~/.work/bin/token
```

Removed matching `~/.local/bin/*` symlinks so work scripts are not globally exposed by default. Future work shell / direnv should put `~/.work/bin` on PATH only inside work context.

## Orgtide config decision

Removed imported `orgtide/` from dotfiles repo. No active `~/.config/orgtide` link or `orgtide` binary found during cleanup. Re-add only if the app comes back.

## Git work config split

Personal `.gitconfig` now includes only generic work scope:

```ini
[includeIf "gitdir:~/repositories/work/"]
    path = ~/.work/gitconfig
```

Actual employer/org-specific includes moved to local untracked `~/.work/gitconfig`.
