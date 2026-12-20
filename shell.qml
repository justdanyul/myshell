import Quickshell
import qs.bar

// Entry point: only wires things together.
ShellRoot {
    Variants {
        model: Quickshell.screens

        Bar {
            required property var modelData
            screen: modelData
        }
    }
}
