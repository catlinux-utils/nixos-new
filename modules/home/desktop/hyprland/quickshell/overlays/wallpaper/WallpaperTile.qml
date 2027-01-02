import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import "../../core"

Rectangle {
    id: tile

    property var entry: ({})
    property bool working: false
    property bool blurred: false

    signal applyRequested()
    signal trimRequested()

    height: tileColumn.implicitHeight + 8
    radius: 6
    color: tileHover.hovered ? Qt.alpha(Theme.col14, 0.16) : Qt.alpha(Theme.col1, 0.10)
    clip: true

    HoverHandler {
        id: tileHover
    }

    ColumnLayout {
        id: tileColumn

        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: 4
        }

        spacing: 4

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.round((tile.width - 8) * 9 / 16)
            clip: true

            Rectangle {
                anchors.fill: parent
                radius: 4
                color: Theme.col0

                Image {
                    id: thumb

                    anchors.fill: parent
                    source: tile.entry.thumb ?? ""
                    sourceSize.width: Math.ceil(width)
                    sourceSize.height: Math.ceil(height)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: true
                }

                Text {
                    anchors.centerIn: parent
                    visible: thumb.status !== Image.Ready
                    text: thumb.status === Image.Error ? "󰸉" : "…"
                    color: Theme.col3
                    font.family: Theme.iconFont
                    font.pixelSize: 22
                }

                MultiEffect {
                    anchors.fill: parent
                    visible: tile.blurred
                    source: thumb
                    blurEnabled: true
                    blur: 1.0
                }

                Rectangle {
                    visible: tile.entry.nsfw === true
                    anchors {
                        top: parent.top
                        left: parent.left
                        margins: 4
                    }
                    implicitWidth: nsfwLabel.implicitWidth + 8
                    implicitHeight: nsfwLabel.implicitHeight + 4
                    radius: 3
                    color: Qt.alpha(Theme.colBg, 0.75)

                    Text {
                        id: nsfwLabel

                        anchors.centerIn: parent
                        text: "NSFW"
                        color: Theme.colUrgent
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize - 3
                        font.bold: true
                    }

                }

            }

            Rectangle {
                anchors.fill: parent
                radius: 4
                color: Qt.alpha(Theme.colBg, 0.65)
                visible: tileMouseArea.containsMouse

                Text {
                    anchors.centerIn: parent
                    text: tile.working ? "Working…" : "Set wallpaper"
                    color: Theme.col14
                    font.pixelSize: Theme.fontSize - 1
                    font.family: Theme.fontFamily
                    font.bold: true
                }

            }

            MouseArea {
                id: tileMouseArea

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: tile.applyRequested()
            }

        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 4

            Text {
                Layout.fillWidth: true
                text: tile.entry.name ?? ""
                color: Theme.col5
                font.pixelSize: Theme.fontSize - 2
                font.family: Theme.fontFamily
                elide: Text.ElideMiddle
            }

            Text {
                text: tile.entry.file_size ? (tile.entry.file_size / 1048576).toFixed(1) + " MB" : ""
                color: Theme.col3
                font.pixelSize: Theme.fontSize - 2
                font.family: Theme.fontFamily
            }

            Rectangle {
                width: 20
                height: 20
                radius: 4
                color: trimMouseArea.containsMouse ? Qt.alpha(Theme.col14, 0.25) : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "✂"
                    color: Theme.col11
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                }

                MouseArea {
                    id: trimMouseArea

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: tile.trimRequested()
                }

                ToolTip {
                    visible: trimMouseArea.containsMouse
                    delay: 400
                    text: "Trim wallpaper…"
                }

            }

        }

    }

    ToolTip {
        visible: tileHover.hovered && tile.entry.tags !== undefined && tile.entry.tags.length > 0
        delay: 600
        text: (tile.entry.tags ?? []).join(", ")
    }

}
