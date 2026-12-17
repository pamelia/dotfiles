autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

# Save the unfinished input and let the normal prompt hooks run after a jump.
_dotfiles_worktree() {
  if (( ! $+functions[wt] )); then
    zle -M 'Worktrunk shell integration is required'
    return 1
  fi
  zle push-line
  BUFFER='wt switch'
  zle accept-line
}
zle -N _dotfiles_worktree
bindkey '^X^W' _dotfiles_worktree

_dotfiles_project() {
  emulate -L zsh
  local root=${PROJECTS_DIR:-$HOME/code} selection
  local -a projects
  projects=("$root"/*(N-/))
  if (( ! ${#projects} )); then
    zle -M "No projects in $root"
    return 1
  fi
  selection=$(printf '%s\0' "${projects[@]:t}" | fzf --read0 --no-multi --prompt='project> ') || return 0
  [[ -n $selection && -d $root/$selection ]] || return 1
  builtin cd -- "$root/$selection" || return 1
  zle push-line
  zle accept-line
}

if (( $+commands[fzf] )); then
  zle -N _dotfiles_project
  bindkey '^X^P' _dotfiles_project
  bindkey '^R' fzf-history-widget
  if (( $+commands[fd] )); then
    : ${FZF_CTRL_T_COMMAND:='fd --hidden --exclude .git --type f --type d'}
  fi
  if (( $+commands[bat] )); then
    FZF_CTRL_T_OPTS="${FZF_CTRL_T_OPTS:-} --preview 'if test -d {}; then ls -A {}; else bat --style=numbers --color=always --line-range=:200 -- {}; fi'"
  fi
fi

if (( $+commands[atuin] )); then
  # Local history only. Return selections to the editor for review.
  export ATUIN_AUTO_SYNC=false ATUIN_UPDATE_CHECK=false
  export ATUIN_BIND_UP_ARROW=false ATUIN_ENTER_ACCEPT=false
  eval "$(atuin init zsh)"
fi
