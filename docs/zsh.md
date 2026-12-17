# Shell startup

Worktrunk, direnv and Delta are detected on startup. Remove duplicate
Worktrunk initialization from local overrides when convenient. An existing
`GIT_PAGER` wins. Review each project's `.envrc` before using `direnv allow`.

Argo and GitButler use installed completion files when available. Otherwise,
the first completion generates a per-user cache. Replacing the binary with
a newer one regenerates it. Run `pyenv rehash` after adding Python executables
if an installer did not update its shims.

## Private settings

Keep `~/.zshrc.local` outside Git with mode 600. Prefer scoping credentials
to individual commands. For 1Password, put only secret references in a
private environment file, then use `op run --env-file="$HOME/.config/project.env" -- command`.
With Doppler, use `doppler run -- command` in a configured project.
Verify each command before removing its old export from local overrides.
