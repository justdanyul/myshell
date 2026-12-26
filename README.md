# myshell

A minimal desktop shell for Hyprland, built with [Quickshell](https://quickshell.org), in Catppuccin Frappé or Dracula colours.

- **Bar:** workspaces, clock, tray, volume, and buttons for the two popups.
- **Settings popup:** CPU, memory and temperatures, caffeinate, Do not disturb, volume, notifications, screenshot and power menu.
- **Launcher:** applications, a file and folder search that opens a terminal there, and your own shortcuts.
- **Agents window:** start Claude Code jobs, answer their questions and permission requests, and see every Claude session on the machine.

## Quickstart

1. Install the dependencies (Arch package names):

   ```bash
   sudo pacman -S quickshell fd fzf grim slurp wl-clipboard dunst libpulse ghostty
   ```

   Optional: `nvidia-utils` for the GPU temperature, and [Claude Code](https://claude.com/claude-code) at `~/.local/bin/claude` for the agents window.

2. Install the shell from your checkout:

   ```bash
   ./install.sh
   ```

   This copies it to `~/.config/quickshell/myshell`; run it again after pulling changes. Use `./install.sh --link` instead to symlink your checkout, so edits apply as you save them.

3. Start it:

   ```bash
   qs -c myshell -d
   ```

   Stop it with `qs kill -c myshell`.

## Hyprland setup

Start the shell with Hyprland, and bind the popups to keys. In a Lua config (`hyprland.lua`):

```lua
hl.on("hyprland.start", function()
    hl.exec_cmd("qs -c myshell")
end)

hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("qs -c myshell ipc call launcher toggle"))
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd("qs -c myshell ipc call agents toggle"))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("qs -c myshell ipc call bar toggle"))
```

In a classic `hyprland.conf`:

```
exec-once = qs -c myshell
bind = $mainMod, D, exec, qs -c myshell ipc call launcher toggle
bind = $mainMod, A, exec, qs -c myshell ipc call agents toggle
bind = $mainMod, B, exec, qs -c myshell ipc call bar toggle
```

`qs -c myshell ipc show` lists every command the shell accepts, such as `agents view new` to open the agents window on a given view.

## Configuration

- **Launcher shortcuts:** `~/.config/quickshell/launcher.json`, a tree of folders and commands. The installer creates it from [launcher.example.json](launcher.example.json) and never overwrites it.
- **Agents environments:** optional `~/.config/quickshell/agents.json` to run jobs on other machines over SSH: `{ "ssh": [{ "name": "devbox", "host": "devbox", "dir": "~/code" }] }`.
- **Theme:** Catppuccin Frappé by default. For Dracula, create `~/.config/quickshell/myshell.json` with `{ "theme": "dracula" }`; the shell switches as soon as you save it.
- **Look:** colours, fonts and spacing are all in [Theme.qml](Theme.qml), where you can also add a theme of your own. The design uses the Red Hat Display, Text and Mono fonts and falls back to the system font without them.

## Good to know

- Screenshots from the settings popup are saved to `~/Pictures/Screenshots` and copied to the clipboard.
- Jobs started from the agents window run inside the shell, so restarting the shell stops them.
- Never put a `shell.qml` directly in `~/.config/quickshell`: it hides every named config, including this one.
