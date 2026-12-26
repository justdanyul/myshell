pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// All colours, fonts and spacing live here.
Singleton {
    id: root

    // Theme: "frappe" (Catppuccin Frappé, the default) or "dracula". Pick one in
    // ~/.config/quickshell/myshell.json as { "theme": "dracula" }; the shell follows
    // changes to that file. Colour names follow Catppuccin's, and every theme fills them all.
    property string theme: "frappe"
    readonly property var themes: ({
        frappe: {
            text: "#c6d0f5",
            subtext1: "#b5bfe2",
            subtext0: "#a5adce",
            overlay1: "#838ba7",
            overlay0: "#737994",
            surface2: "#626880",
            surface1: "#51576d",
            surface0: "#414559",
            base: "#303446",
            mantle: "#292c3c",
            crust: "#232634",
            mauve: "#ca9ee6",
            pink: "#f4b8e4",
            red: "#e78284",
            peach: "#ef9f76",
            yellow: "#e5c890",
            green: "#a6d189",
            sky: "#99d1db",
            matchText: "#ca9ee6",
            hot: "#e78284",
            hotText: "#ea999c",
            hotSurface: "#58414e",
            softText: "#c6d0f5",
            waitingText: "#f4b8e4",
            dangerText: "#f2d5cf"
        },
        dracula: {
            text: "#f8f8f2",
            subtext1: "#c8cce2",
            subtext0: "#b4b9d6",
            overlay1: "#969cc0",
            overlay0: "#6272a4",
            surface2: "#525680",
            surface1: "#44475a",
            surface0: "#343746",
            base: "#282a36",
            mantle: "#21222c",
            crust: "#21222c",
            mauve: "#bd93f9",
            pink: "#ff79c6",
            red: "#ff5555",
            peach: "#ffb86c",
            yellow: "#f1fa8c",
            green: "#50fa7b",
            sky: "#8be9fd",
            matchText: "#d9c2ff",
            hot: "#ff8a8a",
            hotText: "#ffb3b3",
            hotSurface: "#5c2e3a",
            softText: "#d5d8ea",
            waitingText: "#ff9bd3",
            dangerText: "#ffd0d0"
        }
    })
    readonly property var colours: themes[theme] ?? themes.frappe

    readonly property color text: colours.text
    readonly property color subtext1: colours.subtext1
    readonly property color subtext0: colours.subtext0
    readonly property color overlay1: colours.overlay1
    readonly property color overlay0: colours.overlay0
    readonly property color surface2: colours.surface2
    readonly property color surface1: colours.surface1
    readonly property color surface0: colours.surface0
    readonly property color base: colours.base
    readonly property color mantle: colours.mantle
    readonly property color crust: colours.crust
    readonly property color mauve: colours.mauve
    readonly property color pink: colours.pink
    readonly property color red: colours.red
    readonly property color peach: colours.peach
    readonly property color yellow: colours.yellow
    readonly property color green: colours.green
    readonly property color sky: colours.sky

    FileView {
        id: config
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/quickshell/myshell.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                root.theme = JSON.parse(config.text()).theme ?? "frappe";
            } catch (e) {
                root.theme = "frappe";
            }
        }
        onLoadFailed: root.theme = "frappe"
    }

    // Roles
    readonly property color surface: mantle           // pills and panels
    readonly property color surfaceRaised: surface0   // buttons and tiles on a surface
    readonly property color selected: surface2        // selected row or tab
    readonly property color accent: mauve
    readonly property color onAccent: crust           // text on an accent fill
    readonly property color muted: subtext0           // secondary text
    readonly property color mutedBright: subtext1
    readonly property color dim: overlay1             // empty workspace numbers
    readonly property color matchText: colours.matchText  // matched search characters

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
    readonly property color hot: colours.hot
    readonly property color hotText: colours.hotText
    readonly property color hotSurface: colours.hotSurface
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
    readonly property color softText: colours.softText      // body text on raised surfaces
    readonly property color waitingText: colours.waitingText
    readonly property color dangerText: colours.dangerText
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
