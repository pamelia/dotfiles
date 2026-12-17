#!/usr/bin/env zsh
set -eu
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export PROJECTS_DIR="$sandbox/test projects"
mkdir -p "$PROJECTS_DIR/example repo"
path=("$sandbox" /usr/bin /bin)
for tool in bat fd; do ln -s /usr/bin/true "$sandbox/$tool"; done
printf '%s\n' '#!/bin/sh' 'tr "\\000" "\\n"' > "$sandbox/fzf"
chmod +x "$sandbox/fzf"
source "${0:A:h:h}/zsh/navigation.zsh"
[[ $(bindkey '^X^W') == *' _dotfiles_worktree' ]]
[[ $(bindkey '^X^P') == *' _dotfiles_project' ]]
[[ $(bindkey '^X^E') == *' edit-command-line' ]]
[[ $FZF_CTRL_T_OPTS == *bat* ]]
[[ $FZF_CTRL_T_COMMAND == fd* ]]
zle() { print -r -- "$1" >> "$sandbox/hooks"; }
_dotfiles_project
[[ $PWD == "$PROJECTS_DIR/example repo" ]]
wt() { return 0; }
_dotfiles_worktree
[[ $BUFFER == 'wt switch' ]]
[[ $(<"$sandbox/hooks") == $'push-line\naccept-line\npush-line\naccept-line' ]]
