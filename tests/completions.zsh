#!/usr/bin/env zsh
set -eu
root=${0:A:h:h}
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export HOME=$sandbox XDG_CACHE_HOME=$sandbox/cache
mkdir -p "$HOME/google-cloud-sdk" "$HOME/.local/bin"
cat > "$HOME/.local/bin/but" <<'STUB'
#!/bin/sh
echo generated >> "$HOME/count"
echo '_but() { print "completed $1"; }'
echo 'compdef _but but'
STUB
chmod +x "$HOME/.local/bin/but"
cat > "$HOME/google-cloud-sdk/completion.zsh.inc" <<'STUB'
_gcloud_test() { print -r -- "$*"; }
_comps[gcloud]='_gcloud_test -o default'
STUB
# Exercise only the completion sections without bootstrapping any plugins.
autoload -Uz compinit
compinit -D
path=("$HOME/.local/bin" /usr/bin /bin)
source "$root/zsh/completions.zsh"
[[ ! -e $HOME/count ]]
words=(but)
[[ $(_dotfiles_completion flag) == 'completed flag' ]]
[[ $(_dotfiles_completion again) == 'completed again' ]]
[[ $(<"$HOME/count") == generated ]]
words=(gcloud)
[[ $(_dotfiles_gcloud_completion test) == '-o default test' ]]
