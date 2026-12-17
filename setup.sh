#!/usr/bin/env zsh

DOTFILES_DIR="${0:A:h}"
if (( $# == 0 )); then
    brew bundle install --no-upgrade --file="$DOTFILES_DIR/Brewfile" || exit 1
elif [[ $# != 1 || $1 != --links-only ]]; then
    print -u2 'Usage: ./setup.sh [--links-only]'
    exit 2
fi

link_dotfile() {
    local src="$1" dest="$2" backup="$2.backup"
    local -i n=0

    if [[ -e "$dest" && ! -L "$dest" ]]; then
        if [[ ! -f "$dest" ]]; then
            print -u2 "Cannot replace non-file $dest"
            return 1
        fi
        while [[ -e "$backup" || -L "$backup" ]]; do
            backup="$dest.backup.$((++n))"
        done
        mv "$dest" "$backup" || return 1
    fi

    ln -sfn "$src" "$dest"
}

if [[ $OSTYPE == darwin* ]]; then
    ghostty_mac="$HOME/Library/Application Support/com.mitchellh.ghostty"
    mkdir -p "$HOME/.config/ghostty" "$ghostty_mac" || exit 1
    link_dotfile "$DOTFILES_DIR/ghostty/config" "$HOME/.config/ghostty/config" || exit 1
    link_dotfile "$DOTFILES_DIR/ghostty/macos" "$ghostty_mac/config" || exit 1
fi

link_dotfile "$DOTFILES_DIR/zshrc" "$HOME/.zshrc" || exit 1
link_dotfile "$DOTFILES_DIR/tmux.conf" "$HOME/.tmux.conf" || exit 1

mkdir -p "$HOME/.config/ohmyposh" || exit 1
for theme in zen.json zen-lima.json; do
    link_dotfile "$DOTFILES_DIR/ohmyposh/$theme" "$HOME/.config/ohmyposh/$theme" || exit 1
done

mkdir -p "$HOME/.local/bin" || exit 1
link_dotfile "$DOTFILES_DIR/dotfiles" "$HOME/.local/bin/dotfiles" || exit 1

[[ ${1:-} == --links-only ]] && exit 0

go install github.com/cloudflare/cfssl/cmd/...@latest || exit 1
go install github.com/goreleaser/goreleaser/v2@latest || exit 1
go install github.com/pamelia/git-crypt@latest || exit 1
go install github.com/spf13/cobra-cli@latest || exit 1
