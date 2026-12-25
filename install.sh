#!/usr/bin/env bash
# Installs myshell into ~/.config/quickshell/myshell.
#   ./install.sh          copy the shell there (run it again to update)
#   ./install.sh --link   symlink it to this checkout instead, to work on it
set -euo pipefail

src=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
config=${XDG_CONFIG_HOME:-$HOME/.config}/quickshell
dest=$config/myshell

mode=copy
case ${1:-} in
    "") ;;
    --link) mode=link ;;
    -h | --help) sed -n '2,4s/^# \{0,1\}//p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1 (try --help)" >&2; exit 2 ;;
esac

if [ -d "$dest" ] && [ ! -L "$dest" ] && [ "$(cd "$dest" && pwd -P)" = "$src" ]; then
    echo "This is the installed copy itself; run install.sh from your checkout." >&2
    exit 1
fi

mkdir -p "$config"

# Replace an earlier install, but never anything that doesn't look like one.
if [ -L "$dest" ]; then
    [ "$mode" = copy ] && echo "Replacing the symlink to $(readlink "$dest") with a copy."
    rm "$dest"
elif [ -d "$dest" ]; then
    if [ ! -f "$dest/shell.qml" ]; then
        echo "$dest exists and is not a myshell install; move it away first." >&2
        exit 1
    fi
    rm -rf "$dest"
elif [ -e "$dest" ]; then
    echo "$dest exists and is not a folder; move it away first." >&2
    exit 1
fi

if [ "$mode" = link ]; then
    ln -s "$src" "$dest"
    echo "Linked $dest -> $src"
else
    mkdir "$dest"
    (cd "$src" && tar --exclude=./.git --exclude=./.qmlls.ini --exclude=./launcher.json -cf - .) | tar -xf - -C "$dest"
    echo "Copied the shell to $dest"
fi

# Your own launcher shortcuts live outside the shell folder, so updates never touch them.
if [ ! -e "$config/launcher.json" ]; then
    cp "$src/launcher.example.json" "$config/launcher.json"
    echo "Created $config/launcher.json from the example; edit it for your own shortcuts."
fi

# A shell.qml directly in the quickshell folder hides every named config.
if [ -e "$config/shell.qml" ]; then
    echo "Warning: $config/shell.qml exists and stops 'qs -c myshell' from finding the shell." >&2
fi

# Missing tools only disable a part of the shell, so these are warnings.
missing=()
check() { command -v "$1" >/dev/null || missing+=("$1 ($2: $3)"); }
check qs quickshell "the shell itself"
check hyprctl hyprland "workspaces, focus, log out"
check pactl libpulse "volume"
check fd fd "launcher Terminal tab"
check fzf fzf "launcher Terminal tab"
check ghostty ghostty "terminals opened by the launcher and agents"
check grim grim "screenshots"
check slurp slurp "screenshots"
check wl-copy wl-clipboard "screenshots"
check dunstctl dunst "notifications, Do not disturb"
check nvidia-smi nvidia-utils "GPU temperature"
[ -x "$HOME/.local/bin/claude" ] || missing+=("claude at ~/.local/bin/claude (Claude Code: agents window)")

if [ ${#missing[@]} -gt 0 ]; then
    echo
    echo "Not found (command, package, what needs it):"
    printf '  %s\n' "${missing[@]}"
fi

echo
echo "Start it with:  qs -c myshell -d"
echo "If it is already running, restart it:  qs kill -c myshell && qs -c myshell -d"
