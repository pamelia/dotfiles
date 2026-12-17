#!/usr/bin/env zsh

# for tap in $(brew tap); do echo "brew tap $tap"; done
# echo "brew install $(brew list --formula | tr '\n' ' ')"
# echo "brew install --cask $(brew list --cask | tr '\n' ' ')"

brew tap ariga/tap
brew tap coreweave/jo11y
brew tap fluxcd/tap
brew tap hashicorp/tap
brew tap helm/tap
brew tap kudobuilder/tap
brew tap kyverno/chainsaw
brew tap manaflow-ai/cmux
brew tap steipete/tap
brew tap tilt-dev/tap

brew install abseil actionlint ada-url aom argo argocd atlas augeas autoconf autoconf-archive automake awscli azure-cli bash bash-completion@2 blake3 brotli btop buf c-ares ca-certificates cairo calicoctl capstone ccache certbot certifi cffi chainsaw cilium-cli cmake cosign cowsay cryptography ctlptl czg dav1d devspace doppler dtc eksctl erlang erlang@28 eza fastfetch flux fmt fnm fontconfig freetds freetype fribidi fzf gd gdk-pixbuf gettext gh giflib git-filter-repo git-lfs glib gmp gnu-sed gnupg gnutls go gpgme graphite2 graphviz groonga grpcurl gts harfbuzz hdrhistogram_c helm helm-ls highway hiredis htop hubble icu4c@76 icu4c@78 imath ipcalc istioctl jansson jasper jira-cli jo11y jpeg-turbo jpeg-xl jq k3d k9s kargo kind kor krb5 krew kube-ps1 kube-score kubebuilder kubectx kubelogin kubernetes-cli kubescape kubeseal kustomize kuttl-cli kyverno libassuan libavif libcbor libdatrie libdeflate libevent libffi libfido2 libgcrypt libgit2 libgpg-error libidn2 libksba liblinear libmagic libmaxminddb libnghttp2 libnghttp3 libngtcp2 libomp libpng libpq librsvg libslirp libsmi libsodium libssh libssh2 libtasn1 libthai libtiff libtool libunistring libusb libuv libvmaf libx11 libxau libxcb libxdmcp libxext libxrender libyaml lima little-cms2 llhttp lua luajit lz4 lzo m4 mariadb-connector-c mecab mecab-ipadic merve minicom minio-mc mise mlx mlx-c mpdecimal msgpack mtr mysql-client nasm nbytes ncurses netpbm nettle ninja nmap node npth oh-my-posh ollama onigmo oniguruma openexr openjph openssl@3 oras p11-kit pandoc pango pcre2 pgloader pigz pinentry pinentry-mac pixman pkgconf poetry protobuf pv pwgen pycparser pydantic pyenv python-packaging python@3.13 python@3.14 qemu rabbitmq rclone readline ripgrep s3cmd s5cmd sbcl shellcheck simdjson simdutf skopeo snappy sonobuoy speexdsp sqlite superfile sysbench talosctl terraform tilt tmux tokei tree trivy unbound unixodbc usage utf8proc uv uvwasi vde watch webp wget wireguard-go wireguard-tools wireshark witr wxwidgets@3.2 xorgproto xxhash xz yq yyjson zlib zoxide zstd

brew install --cask akuity claude-code codex kuttl-cli ngrok

DOTFILES_DIR="${0:A:h}"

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

source "$HOME/.zshrc"

go install github.com/cloudflare/cfssl/cmd/...@latest
go install github.com/goreleaser/goreleaser/v2@latest
go install github.com/pamelia/git-crypt@latest
go install github.com/spf13/cobra-cli@latest

if ! command -v spf >/dev/null 2>&1; then
    bash -c "$(curl -sLo- https://superfile.netlify.app/install.sh)"
fi
