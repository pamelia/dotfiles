# Shell shortcuts

Press the keys in order for two-key shortcuts. The project and worktree
pickers preserve any unfinished command.

| Keys | Action |
| --- | --- |
| Ctrl-X Ctrl-W | Run the Worktrunk picker for this repository |
| Ctrl-X Ctrl-P | Search directories under `~/code` or `$PROJECTS_DIR` with fzf |
| Ctrl-X Ctrl-E | Edit the command in `$VISUAL` or `$EDITOR` |
| Ctrl-R | Search local Atuin history, falling back to fzf without Atuin |
| Ctrl-T | Insert paths from fzf, with fd discovery and bat previews if installed |

Atuin starts with automatic sync and update checks off. Existing zsh history
is not imported automatically. Run `atuin import zsh` only if you want to
copy it into the local database. Use a leading space for sensitive commands.

The current prompt keeps Git and cluster details. After you submit a command,
both Zen themes collapse the previous prompt to a single arrow.
