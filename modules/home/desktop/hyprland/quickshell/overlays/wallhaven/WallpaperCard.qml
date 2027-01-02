import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../../core"

Rectangle {
    id: card

    property var entry: ({})
    property bool working: false

    signal applyRequested()
    signal downloadRequested()
    signal trimRequested()

    height: cardCol.implicitHeight + 8
    radius: 6
    color: cardHover.hovered ? Qt.alpha(Theme.col14, 0.16) : Qt.alpha(Theme.col1, 0.10)
    clip: true

    HoverHandler {
        id: cardHover
    }

    ColumnLayout {
        id: cardCol

        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: 4
        }

        spacing: 4

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.round((card.width - 8) * 9 / 16)
            clip: true

            Rectangle {
                anchors.fill: parent
                radius: 4
                color: Theme.col0

                Image {
                    id: thumb

                    anchors.fill: parent
                    source: card.entry.thumbs?.large ?? ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: true
                }

                Text {
                    anchors.centerIn: parent
                    visible: thumb.status !== Image.Ready
                    text: thumb.status === Image.Error ? "󰋩" : "…"
                    color: Theme.col3
                    font.family: Theme.iconFont
                    font.pixelSize: 22
                }

            }

            Rectangle {
                anchors.fill: parent
                radius: 4
                color: Qt.alpha(Theme.colBg, 0.65)
                visible: thumbnailMouseArea.containsMouse

                Text {
                    anchors.centerIn: parent
                    text: card.working ? "Working…" : "Set wallpaper"
                    color: Theme.col14
                    font.pixelSize: Theme.fontSize - 1
                    font.family: Theme.fontFamily
                    font.bold: true
                }

            }

            MouseArea {
                id: thumbnailMouseArea

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: card.applyRequested()
            }

        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 4

            Text {
                Layout.fillWidth: true
                text: card.entry.resolution ?? ""
                color: Theme.col5
                font.pixelSize: Theme.fontSize - 2
                font.family: Theme.fontFamily
                elide: Text.ElideRight
            }

            Text {
                text: card.entry.file_size ? (card.entry.file_size / 1048576).toFixed(1) + " MB" : ""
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
                    onClicked: card.trimRequested()
                }

                ToolTip {
                    visible: trimMouseArea.containsMouse
                    delay: 400
                    text: "Trim wallpaper…"
                }

            }

            Rectangle {
                width: 20
                height: 20
                radius: 4
                color: downloadMouseArea.containsMouse ? Qt.alpha(Theme.col14, 0.25) : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "󰇚"
                    color: Theme.col11
                    font.family: Theme.iconFont
                    font.pixelSize: 12
                }

                MouseArea {
                    id: downloadMouseArea

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: card.downloadRequested()
                }

                ToolTip {
                    visible: downloadMouseArea.containsMouse
                    delay: 400
                    text: "Download only"
                }

            }

        }

    }

}
