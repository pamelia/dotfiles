#!/usr/bin/env zsh
set -eu
source "${0:A:h:h}/ghostty/titles.zsh"
_dotfiles_title() { print -r -- "$1"; }
unset TELEPORT_KUBE_SESSION_CLUSTER TELEPORT_KUBE_SESSION_REGION
cd "$HOME"
[[ $(_dotfiles_prompt_title) == '~' ]]
[[ $(_dotfiles_command_title 'go test -v ./...') == '⚙ go test' ]]
[[ $(_dotfiles_command_title 'op read op://secret/item') == '⚙ op' ]]
[[ -z $(_dotfiles_command_title 'PASSWORD=secret curl example.org') ]]
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
cd "$sandbox"
path=("$sandbox" $path)
printf '%s\n' '#!/bin/sh' 'echo dev/topic' 'echo /src/long-repository-name-for-testing/.git' > git
printf '%s\n' '#!/bin/sh' 'test "$1 $2" = "config view" && echo monitoring' > kubectl
chmod +x git kubectl
[[ $(_dotfiles_prompt_title) == 'lrnft ⎇ topic' ]]
export TELEPORT_KUBE_SESSION_CLUSTER=demo KUBECONFIG="$sandbox/config"
[[ $(_dotfiles_prompt_title) == '⎈ demo / monitoring' ]]
