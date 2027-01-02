import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../core"
import "../../ui/command-center"
import "sections"

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: commandCenterWindow

        property var modelData

        screen: modelData
        visible: AppState.commandCenterOpen && AppState.commandCenterScreen === modelData
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        implicitWidth: 360
        implicitHeight: commandCenterBox.implicitHeight

        anchors {
            top: true
            right: true
        }

        margins {
            top: (AppState.barTops[modelData.name] ?? 0) + Theme.barHeight
            right: Theme.pad
        }

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

        Rectangle {
            id: commandCenterBox

            anchors.fill: parent
            radius: 10
            color: Theme.colBg
            border.width: 0
            implicitHeight: commandCenterColumn.implicitHeight + 20

            HoverHandler {
                onHoveredChanged: AppState.commandCenterHoverPopup = hovered
            }

            ColumnLayout {
                id: commandCenterColumn

                anchors {
                    fill: parent
                    margins: 10
                }

                spacing: 8

                MediaSection {
                    visible: AppState.activePlayer !== null
                    player: AppState.activePlayer
                }

                CommandCenterSection {
                    VolumeControls { }

                    BrightnessControls { }

                }

                QuickActions { }

                CalendarSection { }

            }

        }

    }

}
