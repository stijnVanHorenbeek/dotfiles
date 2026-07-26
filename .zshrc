# Minimal interactive zsh config.

# Options
setopt no_beep
setopt interactive_comments

# Prompt. Add separator before prompts, but not on first prompt or after clear.
PROMPT='%F{yellow}%1~%f %F{cyan}❯%f '
RPROMPT=''
_prompt_blank_line=0
precmd() {
  if (( _prompt_blank_line )); then
    print
  fi
  _prompt_blank_line=1
}
clear() {
  _prompt_blank_line=0
  command clear "$@"
}

# Editor
export EDITOR="nvim"
export VISUAL="nvim"

# History
mkdir -p "$HOME/.local/state/zsh"
HISTFILE="$HOME/.local/state/zsh/history"
HISTSIZE=10000
SAVEHIST=10000
setopt inc_append_history
setopt share_history
setopt extended_history
setopt hist_ignore_all_dups
setopt hist_ignore_space
setopt hist_reduce_blanks
setopt hist_verify
setopt hist_find_no_dups

# PATH
export BUN_INSTALL="$HOME/.bun"
typeset -U path PATH
path=(
  "$HOME/.local/bin"
  "$HOME/.cargo/bin"
  "${KREW_ROOT:-$HOME/.krew}/bin"
  "$BUN_INSTALL/bin"
  /opt/homebrew/opt/libpq/bin
  $path
)

# Optional local work profile. may add cwd-aware PATH/hooks.
if [[ -r "$HOME/.work/zshrc" ]]; then
  source "$HOME/.work/zshrc"
fi

# Colors
export CLICOLOR=1
# BSD ls order: directory, symlink, socket, pipe, executable, block, char, setuid, setgid, sticky-writable, other-writable
export LSCOLORS="ExFxBxDxCxEgEdxbxgxcxd"
export LS_COLORS="di=1;34:ln=1;36:so=35:pi=33:ex=32:bd=34;46:cd=34;43:su=30;41:sg=30;46:tw=30;42:ow=30;43"

# Aliases
alias vi="nvim"
alias vim="nvim"
alias dotnot="dotnet"

alias l='ls -lah'
alias ll='ls -lh'
alias la='ls -lAh'
alias lsa="ls -lAh"
alias lart='ls -1Fcart'
alias ldot='ls -ld .*'

alias tree='tree -a --gitignore -I ".git"'
alias tree1='tree -a --gitignore -L 1 -I ".git"'
alias tree2='tree -a --gitignore -L 2 -I ".git"'
alias tree3='tree -a --gitignore -L 3 -I ".git"'
alias treep='tree -a --gitignore --noreport -I ".git"'
alias treep2='tree -a --gitignore --noreport -L 2 -I ".git"'
alias treep3='tree -a --gitignore --noreport -L 3 -I ".git"'

alias md='mkdir -p'
alias rd='rmdir'

alias -- -='cd -'
alias -g ...='../..'
alias -g ....='../../..'

# image viewer alias
alias img='chafa'
alias pdf='tdf'

# Completion: native zsh only. Cache outside $HOME root.
fpath=("$HOME/.local/share/zsh/site-functions" $fpath)
autoload -Uz compinit
mkdir -p "$HOME/.cache/zsh"
compinit -d "$HOME/.cache/zsh/zcompdump"

# Prefix history search with Up/Down
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey "^[[A" up-line-or-beginning-search
bindkey "^[[B" down-line-or-beginning-search
bindkey "^[OA" up-line-or-beginning-search
bindkey "^[OB" down-line-or-beginning-search

# fzf-tab completion UI.
if [[ -r "$HOME/.local/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh" ]]; then
  source "$HOME/.local/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh"
  zstyle ':completion:*:descriptions' format '[%d]'
  zstyle ':fzf-tab:*' switch-group '<' '>'
fi

# fzf Ctrl-R/keybindings. Skip non-TTY shells to avoid startup noise in scripts.
if [[ -t 0 && -r /opt/homebrew/opt/fzf/shell/key-bindings.zsh ]]; then
  source /opt/homebrew/opt/fzf/shell/key-bindings.zsh
fi

# Node version manager. Load at startup so global package commands are on PATH.
export NVM_DIR="$HOME/.nvm"
if [[ -s /opt/homebrew/opt/nvm/nvm.sh ]]; then
  source /opt/homebrew/opt/nvm/nvm.sh
  nvm use default --silent >/dev/null 2>&1
fi

# Language toolchains
[[ ! -r "$HOME/.opam/opam-init/init.zsh" ]] || source "$HOME/.opam/opam-init/init.zsh" >/dev/null 2>&1
path=("$HOME/repositories/personal/Odin" $path)
