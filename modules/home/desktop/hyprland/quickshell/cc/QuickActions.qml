import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import ".."
import "../ui"

CcSection {
    id: quickActions

    Process {
        id: ccScreenshot

        command: ["uwsm", "app", "--", "hyprshot", "-m", "region", "-z"]
        running: false
    }

    Process {
        id: ccLock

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

        CcActionTile {
            Layout.fillWidth: true
            glyph: "󰄀"
            label: "Screenshot"
            detail: "Region capture"
            shortcut: AppState.shortcutFor("Screenshot region")
            onActivate: () => ccScreenshot.running = true
        }

        CcActionTile {
            Layout.fillWidth: true
            glyph: "󰌾"
            label: "Lock"
            detail: "Lock session"
            shortcut: AppState.shortcutFor("Lock screen")
            onActivate: () => ccLock.running = true
        }

        CcActionTile {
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

        CcActionTile {
            Layout.fillWidth: true
            glyph: "󰻠"
            label: "System resources"
            detail: "Launch btop"
            shortcut: AppState.shortcutFor("Launch btop")
            onActivate: () => btop.running = true
        }

        CcActionTile {
            Layout.fillWidth: true
            glyph: "󰌌"
            label: "Keybinds"
            detail: "Shortcut reference"
            shortcut: AppState.shortcutFor("Show keybinds")
            onActivate: () => AppState.toggleBinds()
        }

        CcActionTile {
            Layout.fillWidth: true
            glyph: "󰋩"
            label: "Wallhaven"
            detail: "Wallpaper browser"
            shortcut: AppState.shortcutFor("Wallhaven browser")
            onActivate: () => AppState.toggleWallhaven()
        }

    }

}
