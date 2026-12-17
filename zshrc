if [[ -f /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -f /home/linuxbrew/.linuxbrew/bin/brew ]]; then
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
command -v fnm >/dev/null 2>&1 && eval "$(fnm env --use-on-cd)"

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


export PATH="$PATH:/usr/local/go/bin"
export PATH="$PATH:$HOME/go/bin"
export PATH=$PATH:/opt/homebrew/bin:$HOME/go/bin:$HOME/gwctl/bin

# Google Cloud SDK.
[[ -f "$HOME"/google-cloud-sdk/path.zsh.inc ]] && source "$HOME"/google-cloud-sdk/path.zsh.inc
[[ -f "$HOME"/google-cloud-sdk/completion.zsh.inc ]] && source "$HOME"/google-cloud-sdk/completion.zsh.inc


# Load a few important annexes, without Turbo
# (this is currently required for annexes)
zinit light-mode for \
    zdharma-continuum/zinit-annex-as-monitor \
    zdharma-continuum/zinit-annex-bin-gem-node \
    zdharma-continuum/zinit-annex-patch-dl \
    zdharma-continuum/zinit-annex-rust

### End of Zinit's installer chunk

export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
command -v pyenv >/dev/null 2>&1 && eval "$(pyenv init - zsh)"

# Ensure emacs-style keybindings are enabled (this includes Ctrl-a and Ctrl-k)
bindkey -e

# Use fzf for history search
if command -v fzf >/dev/null 2>&1; then
    bindkey '^r' fzf-history-widget
fi

# Misc functions
get_pod_images() {
    local namespace="$1"
    kubectl -n "$namespace" get pod -o jsonpath="{range .items[*]}{.metadata.namespace}{'\t'}{.metadata.name}{'\t'}{range .spec.containers[*]}{.image}{'\t'}{end}{'\n'}"
}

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

if command -v argo > /dev/null; then
  source <(argo completion zsh)
fi

# Whatever you for some reason don't want to have in git, put it here
if [[ -f "$HOME"/.zshrc.local ]]; then source "$HOME"/.zshrc.local; fi

if command -v but >/dev/null 2>&1; then
  eval "$(but completions zsh)"
fi
