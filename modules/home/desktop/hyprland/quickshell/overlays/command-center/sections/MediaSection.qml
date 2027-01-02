import QtQuick
import QtQuick.Layouts
import "../../../core"
import "../../../ui/command-center"

CommandCenterSection {
    id: mediaSection

    property var player: null

    readonly property bool isPlaying: player?.isPlaying ?? false
    readonly property string title: player?.trackTitle ?? ""
    readonly property string author: player?.trackArtist ?? ""
    // livestreams report no usable length (INT64_MAX/0) - hide progress
    readonly property bool live: player === null
        || (player.length <= 0 || player.length > 86400)

    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        Text {
            text: "󰎈"
            font.family: Theme.iconFont
            font.pixelSize: Theme.iconSize + 7
            color: mediaSection.isPlaying ? Theme.col14 : Theme.col3

            Behavior on color {
                ColorAnimation {
                    duration: 150
                }

            }

        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            Text {
                text: mediaSection.title !== "" ? mediaSection.title : "No media"
                color: Theme.col14
                font.pixelSize: Theme.fontSize
                font.family: Theme.fontFamily
                font.bold: true
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Text {
                text: mediaSection.author
                visible: mediaSection.author !== ""
                color: Theme.col5
                font.pixelSize: Theme.fontSize - 1
                font.family: Theme.fontFamily
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

        }

    }

    RowLayout {
        visible: mediaSection.player !== null && !mediaSection.live
        Layout.fillWidth: true
        spacing: 8

        Text {
            text: Format.fmtSec(mediaSection.player?.position ?? 0)
            color: Theme.col5
            font.pixelSize: Theme.fontSize - 1
            font.family: Theme.fontFamily
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 4
            radius: 2
            color: Qt.alpha(Theme.col1, 0.15)

            Rectangle {
                width: parent.width * ((mediaSection.player && mediaSection.player.length > 0) ? Math.min(1, (mediaSection.player.position ?? 0) / mediaSection.player.length) : 0)
                height: parent.height
                radius: 2
                color: Theme.col14
            }

        }

        Text {
            text: Format.fmtSec(mediaSection.player?.length ?? 0)
            color: Theme.col5
            font.pixelSize: Theme.fontSize - 1
            font.family: Theme.fontFamily
        }

    }

    Row {
        Layout.alignment: Qt.AlignHCenter
        spacing: 8

        CommandCenterButton {
            glyph: "󰒮"
            name: "Previous"
            onActivate: () => mediaSection.player?.previous()
        }

        CommandCenterButton {
            implicitWidth: 44
            glyph: mediaSection.isPlaying ? "󰏤" : "󰐊"
            name: mediaSection.isPlaying ? "Pause" : "Play"
            onActivate: () => mediaSection.player?.togglePlaying()
        }

        CommandCenterButton {
            glyph: "󰒭"
            name: "Next"
            onActivate: () => mediaSection.player?.next()
        }

    }

}
