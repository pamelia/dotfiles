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

## History and recovery

Zsh retains up to one million entries in memory and in `~/.zsh_history`.
Repeated commands keep their own timestamps. Zsh history search skips duplicate
matches and commands starting with a space stay out of the saved history.
These settings cannot recreate timestamps or repetitions already lost.

The first shell to see a nonempty history file each local day takes a snapshot
at startup or before a prompt. Tabs left open overnight check again at the
next prompt. The 14 newest snapshots live in `~/.local/state/zsh/history/`
with directory mode 700 and file mode 600. They are plain text and may contain
sensitive commands. The snapshots cover the zsh file only. Atuin maintains
its own database.

To inspect a snapshot without changing the active history, list the dates
and open the chosen file in a pager.

```zsh
ls -lt ~/.local/state/zsh/history/
less ~/.local/state/zsh/history/history-YYYY-MM-DD.zsh
```

When switching from the old settings, save any older tab's in-memory history
before closing it. In that tab, run the following to write a separate file.

```zsh
(
  umask 077
  setopt EXTENDED_HISTORY
  unsetopt HIST_SAVE_NO_DUPS
  rescue=$(mktemp "$HOME/.zsh_history.rescue.XXXXXX") || exit 1
  fc -W "$rescue" && print -r -- "$rescue"
)
```

Old shells retain their original options until restarted. They can still
rewrite the shared history file on exit.
