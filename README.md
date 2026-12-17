# dotfiles

Personal shell, tmux, and oh-my-posh configuration.

## Setup

Run the bootstrap script from the repo:

```sh
./setup.sh
```

The script installs the Homebrew taps, formulae, casks, and Go tools. It links
`~/.zshrc`, `~/.tmux.conf`, and both Zen themes in `~/.config/ohmyposh/` to this
checkout. After setup, new shells pick up theme updates from `git pull`.

Setup moves existing regular files to `.backup` before linking. If that name
is taken, it uses `.backup.1`, `.backup.2`, and so on. Running setup again
refreshes the links without backing them up.
