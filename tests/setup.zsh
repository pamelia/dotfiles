#!/usr/bin/env zsh
set -eu
root=${0:A:h:h}
sandbox=$(mktemp -d)
export HOME="$sandbox"
trap 'rm -rf -- "$sandbox"' EXIT
cd "$HOME"
export PATH="$HOME/bin:/usr/bin:/bin"
mkdir bin
for cmd in brew go wt fzf zoxide oh-my-posh; do
    ln -s /usr/bin/true "bin/$cmd"
done
mkdir -p .local/share/zinit/zinit.git .config/ohmyposh
touch .local/share/zinit/zinit.git/zinit.zsh
print old > .config/ohmyposh/zen.json
print older > .config/ohmyposh/zen.json.backup
ln -s missing .tmux.conf
"$root/setup.sh"
ln -sfn /usr/bin/false bin/brew
ln -sfn /usr/bin/false bin/go
"$root/setup.sh" --links-only
ln -sfn /usr/bin/true bin/brew
[[ $(<.config/ohmyposh/zen.json.backup) == older ]]
[[ $(<.config/ohmyposh/zen.json.backup.1) == old ]]
[[ ! -e .config/ohmyposh/zen.json.backup.2 ]]
.local/bin/dotfiles doctor
touch .zshrc.local
chmod 644 .zshrc.local
if .local/bin/dotfiles doctor 2>errors; then exit 1; fi
grep -q 'chmod 600' errors
chmod 600 .zshrc.local
rm .tmux.conf
if .local/bin/dotfiles doctor 2>errors; then exit 1; fi
grep -q '.tmux.conf' errors
