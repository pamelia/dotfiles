# dotfiles

Personal shell, tmux, and oh-my-posh configuration.

## Setup

Run the bootstrap script from the repo:

```sh
./setup.sh
```

Run `./setup.sh --links-only` to refresh links without installing anything.

By default the script installs the Homebrew taps, formulae, casks, and Go tools. It links
`~/.zshrc`, `~/.tmux.conf`, and both Zen themes in `~/.config/ohmyposh/` to this
checkout. After setup, new shells pick up theme updates from `git pull`.

Setup moves existing regular files to `.backup` before linking. If that name
is taken, it uses `.backup.1`, `.backup.2`, and so on. Running setup again
refreshes the links without backing them up.

## Package and configuration checks

Run `dotfiles doctor` after opening a new shell, or `./dotfiles doctor` before
setup. It reports missing Brewfile dependencies, broken or unmanaged links,
missing shell tools and overly broad local configuration permissions.
It does not install packages or source your private shell configuration.

Keep direct dependencies in [Brewfile](Brewfile). To install just the missing
packages, run `brew bundle install --no-upgrade` here. Setup links the doctor
into `~/.local/bin`. Install Claude, Ghostty, cmux and fonts separately.
