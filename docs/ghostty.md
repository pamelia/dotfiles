# Ghostty on macOS

Install Ghostty, cmux and the fonts separately. Setup links the shared colors,
font fallbacks and split styling in `~/.config/ghostty/config`. Ghostty loads
its macOS controls from `~/Library/Application Support/com.mitchellh.ghostty/config`.
Review any newer `config.ghostty` overrides if settings do not take effect.

Control + backtick toggles the drop-down terminal. Allow Accessibility access
for the global shortcut and notifications for commands that finish after
15 seconds while their terminal is unfocused.

A new Ghostty shell shows the repository and branch or the current directory.
Teleport shells show the session cluster or region and any configured namespace.
Titles show the program during commands. tmux and cmux keep their own titles.
