# Retain the first occurrence when login shells and local overrides add paths.
typeset -U path fpath
if [[ -n $HOMEBREW_PREFIX && -x $HOMEBREW_PREFIX/bin/brew ]]; then
  path=("$HOMEBREW_PREFIX/bin" "$HOMEBREW_PREFIX/sbin" "${path[@]}")
elif [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi
[[ -d "$HOME/.local/bin" ]] && export PATH="$HOME/.local/bin:$PATH"

# Set the directory we want to store zinit and plugins
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

# Download Zinit, if it's not there yet
if [ ! -d "$ZINIT_HOME" ]; then
   mkdir -p "$(dirname "$ZINIT_HOME")"
   git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

# Source/Load zinit
source "${ZINIT_HOME}/zinit.zsh"
# Add in zsh plugins
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-autosuggestions
command -v fzf >/dev/null 2>&1 && eval "$(fzf --zsh)"
zinit light Aloxaf/fzf-tab
#zinit load zpm-zsh/ls

# Add in snippets
zinit snippet OMZL::clipboard.zsh
zinit snippet OMZL::compfix.zsh
zinit snippet OMZL::completion.zsh
zinit snippet OMZL::correction.zsh

zinit snippet OMZP::aws
zinit snippet OMZP::azure
zinit snippet OMZP::command-not-found
zinit snippet OMZP::eza
zinit snippet OMZP::git
zinit snippet OMZP::github
zinit snippet OMZP::golang
zinit snippet OMZP::istioctl
zinit snippet OMZP::kubectl
zinit snippet OMZP::kubectx
zinit snippet OMZP::nmap
zinit snippet OMZP::npm
zinit snippet OMZP::postgres
zinit snippet OMZP::python
zinit snippet OMZP::sudo

# Load completions
if [[ -n $HOMEBREW_PREFIX && -d $HOMEBREW_PREFIX/share/zsh/site-functions ]]; then
  fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" "${fpath[@]}")
fi
fpath+=~/.zfunc
autoload -Uz compinit && compinit

zinit cdreplay -q
if [ "$TERM_PROGRAM" != "Apple_Terminal" ]; then
  if [[ "$(uname -s)" == "Linux" ]]; then
    eval "$(oh-my-posh init zsh --config $HOME/.config/ohmyposh/zen-lima.json)"
  else
    eval "$(oh-my-posh init zsh --config $HOME/.config/ohmyposh/zen.json)"
  fi
fi


# History
HISTSIZE=50000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups

if [[ $TERM_PROGRAM == ghostty && -z $TMUX && -z $CMUX_WORKSPACE_ID ]]; then
  source "${${(%):-%x}:A:h}/ghostty/titles.zsh"
fi

# Completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -las type --color=always --icons -F --no-permissions $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'eza -las type --color=always --icons -F --no-permissions $realpath'
# disable sort when completing `git checkout`
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':fzf-tab:*' switch-group '<' '>'

# Aliases
if command -v eza >/dev/null 2>&1; then
  alias l='eza -la --sort=type --color=always --icons -F --no-permissions'
  alias ls='eza --color=always --icons=always'
elif [[ "$(uname -s)" == "Darwin" ]]; then
  alias l='ls -la'
  alias ls='ls -G'
else
  alias l='ls -la'
  alias ls='ls --color=auto'
fi
alias k='kubectl'
alias gc='czg ai -N=5'

# Shell integrations
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init --cmd cd zsh)"
command -v fnm >/dev/null 2>&1 && eval "$(fnm env --shell zsh --use-on-cd)"

# Env variables
export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"
export EDITOR="vim"
if [[ -d /opt/homebrew/opt/go/libexec ]]; then
  export GOROOT=/opt/homebrew/opt/go/libexec
elif [[ -d /usr/local/go ]]; then
  export GOROOT=/usr/local/go
fi
export GOPATH=$HOME/go
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"
[[ -f "$HOME/.cargo/env" ]] && . "$HOME/.cargo/env"


path+=(/usr/local/go/bin "$HOME/go/bin" /opt/homebrew/bin "$HOME/gwctl/bin")

export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
command -v pyenv >/dev/null 2>&1 && eval "$(pyenv init - --no-rehash zsh)"

# Ensure emacs-style keybindings are enabled (this includes Ctrl-a and Ctrl-k)
bindkey -e

source "${${(%):-%x}:A:h}/zsh/navigation.zsh"

# Misc functions
get_pod_images() {
    local namespace="$1"
    kubectl -n "$namespace" get pod -o jsonpath="{range .items[*]}{.metadata.namespace}{'\t'}{.metadata.name}{'\t'}{range .spec.containers[*]}{.image}{'\t'}{end}{'\n'}"
}

if (( $+commands[kubectl] )); then
  source "${${(%):-%x}:A:h}/zsh/kubernetes.zsh"
fi

fetch_crds_by_group() {
  local api_group="$1"
  local output_dir="$HOME/crds"

  if [[ -z "$api_group" ]]; then
    echo "Usage: fetch_crds_by_group <api-group>"
    return 1
  fi

  mkdir -p "$output_dir"

  kubectl api-resources --api-group "$api_group" -o name | while read -r crd; do
    echo "Fetching CRD: $crd"
    kubectl get crd "$crd" -o yaml > "${output_dir}/${crd}.yaml"
  done

}

doppler_init() {
    export DOPPLER_TOKEN=$(doppler configure get token --plain)
}

source "${${(%):-%x}:A:h}/zsh/completions.zsh"

# Local overrides may already initialize Worktrunk.
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
if (( $+commands[wt] && ! $+functions[wt] )); then
  eval "$(command wt config shell init zsh)"
fi
if (( $+commands[direnv] )); then
  eval "$(direnv hook zsh)"
fi
if (( $+commands[delta] )); then
  export GIT_PAGER="${GIT_PAGER:-delta}"
fi
