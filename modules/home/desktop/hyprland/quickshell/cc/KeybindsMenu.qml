import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import ".."
import "../ui"

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: bindsWindow

        property var modelData

        screen: modelData
        visible: AppState.bindsOpen && AppState.bindsScreen === modelData
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        implicitWidth: 760
        implicitHeight: bindsBox.implicitHeight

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
        WlrLayershell.namespace: "quickshell:keybinds"

        Rectangle {
            id: bindsBox

            anchors.fill: parent
            radius: 10
            color: Theme.colBg
            border.width: 0
            implicitHeight: bindsCol.implicitHeight + 20

            ColumnLayout {
                id: bindsCol

                anchors {
                    fill: parent
                    margins: 10
                }

                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: "Keybinds"
                        color: Theme.col14
                        font.pixelSize: Theme.fontSize + 1
                        font.family: Theme.fontFamily
                        font.bold: true
                    }

                    Text {
                        text: AppState.binds.length + " bindings"
                        color: Theme.col1
                        font.pixelSize: Theme.fontSize - 1
                        font.family: Theme.fontFamily
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    CcButton {
                        glyph: "󰅖"
                        name: "Close"
                        onActivate: () => AppState.bindsOpen = false
                    }

                }

                Flickable {
                    id: bindsFlick

                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.min(bindsColumn.implicitHeight, Math.max(120, (bindsWindow.modelData?.height ?? 1080) * 0.65))
                    contentWidth: width
                    contentHeight: bindsColumn.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    ScrollBar.vertical: ScrollBar {
                        id: vbar

                        policy: ScrollBar.AsNeeded
                        width: 4

                        contentItem: Rectangle {
                            implicitWidth: 4
                            radius: 2
                            color: Theme.col1
                            opacity: vbar.pressed ? 0.9 : 0.5
                        }

                        background: Item { }

                    }

                    Column {
                        id: bindsColumn

                        width: bindsFlick.width - 8
                        spacing: 2

                        Repeater {
                            model: AppState.binds

                            Rectangle {
                                id: bindRow

                                property var entry: modelData

                                width: bindsColumn.width
                                height: bindContent.implicitHeight + 8
                                radius: 4
                                color: rowMouse.containsMouse ? Qt.alpha(Theme.col14, 0.12) : "transparent"

                                RowLayout {
                                    id: bindContent

                                    anchors {
                                        left: parent.left
                                        right: parent.right
                                        top: parent.top
                                        leftMargin: 8
                                        rightMargin: 8
                                        topMargin: 4
                                    }

                                    spacing: 10

                                    Text {
                                        Layout.preferredWidth: 190
                                        Layout.alignment: Qt.AlignTop
                                        text: bindRow.entry.combo
                                        color: Theme.col14
                                        font.pixelSize: Theme.fontSize - 1
                                        font.family: Theme.fontFamily
                                        font.bold: true
                                        wrapMode: Text.Wrap
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        Layout.alignment: Qt.AlignTop
                                        text: bindRow.entry.action
                                        color: Theme.col3
                                        font.pixelSize: Theme.fontSize - 1
                                        font.family: Theme.fontFamily
                                        wrapMode: Text.WordWrap
                                    }

                                    Text {
                                        Layout.alignment: Qt.AlignTop
                                        visible: text !== ""
                                        text: bindRow.entry.flags
                                        color: Theme.col1
                                        font.pixelSize: Theme.fontSize - 2
                                        font.family: Theme.fontFamily
                                    }

                                }

                                MouseArea {
                                    id: rowMouse

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    acceptedButtons: Qt.NoButton
                                }

                            }

                        }

                    }

                }

            }

        }

    }

}
