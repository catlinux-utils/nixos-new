import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "../../../core"
import "../../../ui/command-center"

CommandCenterSection {
    id: quickActions

    Process {
        id: screenshotProcess

        command: ["uwsm", "app", "--", "hyprshot", "-m", "region", "-z"]
        running: false
    }

    Process {
        id: lockProcess

        command: ["uwsm", "app", "--", "hyprlock"]
        running: false
    }

    // pidof guard against doubling with the resources segment
    Process {
        id: btop

        command: ["sh", "-c", "pidof btop >/dev/null || uwsm app -- btop.desktop"]
        running: false
    }

    GridLayout {
        Layout.fillWidth: true
        columns: 2
        columnSpacing: 6
        rowSpacing: 6

        CommandCenterActionTile {
            Layout.fillWidth: true
            glyph: "󰄀"
            label: "Screenshot"
            detail: "Region capture"
            shortcut: AppState.shortcutFor("Screenshot region")
            onActivate: () => screenshotProcess.running = true
        }

        CommandCenterActionTile {
            Layout.fillWidth: true
            glyph: "󰌾"
            label: "Lock"
            detail: "Lock session"
            shortcut: AppState.shortcutFor("Lock screen")
            onActivate: () => lockProcess.running = true
        }

        CommandCenterActionTile {
            Layout.fillWidth: true
            glyph: AppState.idleInhibited ? "󰅶" : "󰅵"
            label: "Inhibit idle"
            detail: AppState.idleInhibited ? "On — click to allow" : "Off — click to inhibit"
            shortcut: AppState.shortcutFor("Toggle idle inhibit")
            active: AppState.idleInhibited
            onActivate: () => {
                AppState.idleInhibited = !AppState.idleInhibited;
            }
        }

        CommandCenterActionTile {
            Layout.fillWidth: true
            glyph: "󰻠"
            label: "System resources"
            detail: "Launch btop"
            shortcut: AppState.shortcutFor("Launch btop")
            onActivate: () => btop.running = true
        }

        CommandCenterActionTile {
            Layout.fillWidth: true
            glyph: "󰌌"
            label: "Keybinds"
            detail: "Shortcut reference"
            shortcut: AppState.shortcutFor("Show keybinds")
            onActivate: () => AppState.toggleBinds()
        }

        CommandCenterActionTile {
            Layout.fillWidth: true
            glyph: "󰸉"
            label: "Background"
            detail: "Switch wallpaper"
            shortcut: AppState.shortcutFor("Background switcher")
            onActivate: () => AppState.toggleBackground()
        }

        CommandCenterActionTile {
            Layout.fillWidth: true
            glyph: "󰋩"
            label: "Wallhaven"
            detail: "Wallpaper browser"
            shortcut: AppState.shortcutFor("Wallhaven browser")
            onActivate: () => AppState.toggleWallhaven()
        }

    }

}
