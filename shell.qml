//@ pragma UseQApplication
//@ pragma IconTheme Adwaita
import Quickshell
import qs.bar
import qs.launcher
import qs.settings

// Entry point: only wires things together.
ShellRoot {
    Variants {
        model: Quickshell.screens

        Bar {
            required property var modelData
            screen: modelData
        }
    }

    Launcher {}
    Caffeine {}
}
