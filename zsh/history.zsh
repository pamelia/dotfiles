HISTFILE="$HOME/.zsh_history"
HISTSIZE=1000000
SAVEHIST=$HISTSIZE
setopt EXTENDED_HISTORY APPEND_HISTORY SHARE_HISTORY HIST_SAVE_BY_COPY
setopt HIST_IGNORE_SPACE HIST_FIND_NO_DUPS
# Filter duplicate search results without losing repeated executions.
unsetopt HIST_IGNORE_ALL_DUPS HIST_SAVE_NO_DUPS HIST_IGNORE_DUPS

zmodload zsh/datetime

_dotfiles_save_history() (
  emulate -L zsh
  umask 077
  local dir=$1 target=$2 tmp
  local -a stale

  command mkdir -p "$dir" || return 1
  [[ -O $dir && ! -L $dir ]] || return 1
  command chmod 700 "$dir" || return 1
  [[ ! -d $target && ! -L $target ]] || return 1
  tmp=$(command mktemp "$dir/.history.XXXXXX") || return 1
  {
    command cat < "$HISTFILE" >| "$tmp" || return 1
    [[ -s $tmp ]] || return 0
    # Link only a complete file. If two shells race, the first snapshot wins.
    if ! command ln "$tmp" "$target" 2>/dev/null; then
      [[ -f $target && ! -L $target && -s $target ]]
      return
    fi
  } always {
    command rm -f "$tmp"
  }

  # Reverse date order, regular files only. Keep the 14 newest snapshots.
  stale=("$dir"/history-[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9].zsh(N.On[15,-1]))
  if (( ${#stale} )); then
    command rm -f "${stale[@]}"
  fi
)

_dotfiles_backup_history() {
  emulate -L zsh
  local day target dir="$HOME/.local/state/zsh/history"
  strftime -s day %Y-%m-%d "$EPOCHSECONDS"
  [[ $day != ${_dotfiles_history_day:-} ]] || return 0
  [[ $HISTFILE == "$HOME/.zsh_history" && -f $HISTFILE && -s $HISTFILE ]] || return 0

  # No filesystem checks or repeated warnings on later prompts today.
  typeset -g _dotfiles_history_day=$day
  target="$dir/history-$day.zsh"
  [[ -f $target && ! -L $target && -s $target ]] && return 0
  _dotfiles_save_history "$dir" "$target" ||
    print -u2 "Could not back up zsh history to $target"
}

# Snapshot before the shell can rewrite the file and across midnight in open tabs.
_dotfiles_backup_history
autoload -Uz add-zsh-hook
add-zsh-hook precmd _dotfiles_backup_history
