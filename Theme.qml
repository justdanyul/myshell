pragma Singleton

import Quickshell
import QtQuick

// All colours, fonts and spacing live here.
Singleton {
    // Dracula
    readonly property color background: "#282a36"
    readonly property color currentLine: "#44475a"
    readonly property color foreground: "#f8f8f2"
    readonly property color comment: "#6272a4"
    readonly property color cyan: "#8be9fd"
    readonly property color green: "#50fa7b"
    readonly property color orange: "#ffb86c"
    readonly property color pink: "#ff79c6"
    readonly property color purple: "#bd93f9"
    readonly property color red: "#ff5555"
    readonly property color yellow: "#f1fa8c"

    // Roles
    readonly property color surface: "#21222c"        // pills and panels
    readonly property color surfaceRaised: "#343746"  // buttons and tiles on a surface
    readonly property color selected: "#525680"       // selected row or tab
    readonly property color accent: purple
    readonly property color onAccent: surface         // text on an accent fill
    readonly property color muted: "#b4b9d6"          // secondary text
    readonly property color mutedBright: "#c8cce2"
    readonly property color dim: "#969cc0"            // empty workspace numbers
    readonly property color matchText: "#d9c2ff"      // matched search characters

    // Fonts; Qt falls back to Noto Sans / the system monospace if these are missing.
    readonly property string fontDisplay: "Red Hat Display"
    readonly property string fontText: "Red Hat Text"
    readonly property string fontMono: "Red Hat Mono"
    readonly property int fontSize: 13

    // Shared shape
    readonly property int pillHeight: 32
    readonly property int pillRadius: 16
    readonly property int panelRadius: 28
    readonly property int iconSize: 16

    // Bar
    readonly property int barMarginTop: 8
    readonly property int barMarginSide: 12
    readonly property int barGap: 8              // between pills
    readonly property int barClockSize: 15
    readonly property int workspaceSize: 24
    readonly property int workspaceCurrentWidth: 44
    readonly property int trayButtonSize: 28

    // Settings
    readonly property color hot: "#ff8a8a"
    readonly property color hotText: "#ffb3b3"
    readonly property color hotSurface: "#5c2e3a"
    readonly property int warmAt: 70                 // °C
    readonly property int hotAt: 85
    readonly property int settingsWidth: 416
    readonly property int settingsPadding: 20
    readonly property int settingsGap: 16            // between sections
    readonly property int settingsTileGap: 8
    readonly property int settingsTileHeight: 140
    readonly property int settingsTileRadius: 18
    readonly property int settingsToggleHeight: 60
    readonly property int settingsSliderHeight: 48
    readonly property int settingsButtonSize: 44

    // Agents
    readonly property color softText: "#d5d8ea"      // body text on raised surfaces
    readonly property color waitingText: "#ff9bd3"
    readonly property color dangerText: "#ffd0d0"
    readonly property int agentsWidth: 560
    readonly property int agentsButtonHeight: 40
    readonly property int agentsRowHeight: 44

    // Launcher
    readonly property int launcherWidth: 680
    readonly property int launcherHeaderHeight: 64
    readonly property int launcherFooterHeight: 44
    readonly property int launcherRows: 8            // rows visible at once
    readonly property int launcherRowHeight: 44
    readonly property int launcherRowRadius: 14
    readonly property int launcherRowIcon: 28
    readonly property int launcherListPadding: 8
    readonly property int launcherQuerySize: 17
    readonly property int launcherNameSize: 15
    readonly property int launcherPathSize: 14       // mono paths and the empty note
    readonly property int launcherFootSize: 12
    readonly property int launcherKeySize: 11        // key caps in the footer
    readonly property int launcherKeyRadius: 6
}
