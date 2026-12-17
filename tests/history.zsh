#!/usr/bin/env zsh
set -eu
root=${0:A:h:h}
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export HOME=$sandbox ZDOTDIR=$sandbox
cd "$sandbox"
ln -s "$root/zsh/history.zsh" .zshrc
dir=$HOME/.local/state/zsh/history

# Simulate a plugin enabling deduplication before our settings load.
setopt HIST_IGNORE_ALL_DUPS HIST_SAVE_NO_DUPS HIST_IGNORE_DUPS
umask 022
touch .zsh_history
source "$root/zsh/history.zsh"
[[ $HISTSIZE == 1000000 && $SAVEHIST == 1000000 ]]
[[ -o extendedhistory && -o sharehistory && -o histfindnodups ]]
[[ ! -o histignorealldups && ! -o histsavenodups && ! -o histignoredups ]]
[[ ! -d $dir && ${precmd_functions[(I)_dotfiles_backup_history]} -gt 0 ]]

# Start real interactive shells using only the isolated history configuration.
# Include consecutive and nonconsecutive duplicates, plus multiline input.
printf ': 1700000000:1;echo repeat\n: 1700000001:2;echo repeat\n' > .zsh_history
printf ': 1700000002:0;echo one\\\ntwo\n: 1700000003:0;echo repeat\n' >> .zsh_history
cp .zsh_history original
mkdir -p "$dir"
for i in {01..16}; do print old > "$dir/history-2001-01-$i.zsh"; done
touch "$dir/keep.zsh"
printf '%s\n' 'echo new' 'echo new' ' echo private' ' exit' | zsh -di >/dev/null 2>shell.log
[[ $(grep -cE '^: [0-9]+:[0-9]+;echo new$' .zsh_history) == 2 ]]
[[ $(grep -c ';echo repeat$' .zsh_history) == 3 ]]
if grep -q private .zsh_history; then exit 1; fi
head -n 5 .zsh_history | cmp - original

snapshots=("$dir"/history-*.zsh(N.))
[[ ${#snapshots} == 14 && -f $dir/keep.zsh ]]
[[ ! -e $dir/history-2001-01-03.zsh && -f $dir/history-2001-01-04.zsh ]]
today=$snapshots[-1]
cmp "$today" original
zmodload zsh/stat
zstat -H meta "$dir"
(( (meta[mode] & 8#777) == 8#700 ))
zstat -H meta "$today"
(( (meta[mode] & 8#777) == 8#600 ))

# A second tab must not replace the first copy, even after history shrinks.
print short > .zsh_history
print ' exit' | zsh -di >/dev/null 2>>shell.log
cmp "$today" original
_dotfiles_save_history "$dir" "$today"
cmp "$today" original
leftovers=("$dir"/.history.*(N))
(( ! ${#leftovers} ))

# A long-lived tab gets another snapshot on its first prompt of a new day.
rm "$today"
_dotfiles_history_day=2001-01-01
_dotfiles_backup_history
cmp "$today" .zsh_history
[[ $(umask) == 022 || $(umask) == 0022 ]]

# Concurrent tabs must leave one complete snapshot, with no temp files.
rm "$today"
awk 'BEGIN { for (i = 0; i < 60000; i++) printf ": %d:0;echo test%d\n", 1700000000+i, i%1900 }' > .zsh_history
cp .zsh_history original
pids=()
for i in {1..4}; do
    zsh -f -c 'source "$HOME/.zshrc"' &
    pids+=($!)
done
for pid in "${pids[@]}"; do wait "$pid"; done
cmp "$today" original
leftovers=("$dir"/.history.*(N))
(( ! ${#leftovers} ))
# Loading more than the old limit must retain every event on exit.
print ' print -r -- ${#history}; exit' | zsh -di > count 2>>shell.log
[[ $(<count) == 60000 ]]
cmp .zsh_history original
