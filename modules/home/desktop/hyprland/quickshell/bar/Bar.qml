import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../core"
import "widgets"

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: barWindow

        property var modelData

        screen: modelData
        implicitHeight: Theme.barHeight
        color: "transparent"

        anchors {
            top: true
            left: true
            right: true
        }

        margins {
            top: 0
            bottom: 0
            left: 0
            right: 0
        }

        // layer namespace: command center anchors to this surface
        WlrLayershell.namespace: "quickshell:bar"

        IdleInhibitor {
            window: barWindow
            enabled: AppState.idleInhibited
        }

        Rectangle {
            anchors.fill: parent
            color: Theme.colBg

            RowLayout {
                anchors.fill: parent
                spacing: 0

                Workspaces { }

                Item {
                    Layout.fillWidth: true
                }

                MediaBox {
                    player: AppState.activePlayer
                }

                StatsBox { }

                TrayBox { }

                ClockBox {
                    commandCenterScreen: modelData
                    onToggled: (scr) => AppState.toggleCommandCenter(scr)
                }

            }

        }

    }

}
