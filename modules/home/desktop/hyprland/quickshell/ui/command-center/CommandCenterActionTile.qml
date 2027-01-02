import "../../core"
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: tile

    property string glyph
    property string label: ""
    property string detail: ""
    property string shortcut: ""
    property bool active: false
    property var onActivate: () => {
    }

    readonly property var shortcutKeys: shortcut !== "" ? shortcut.split(" + ") : []

    implicitHeight: tileContent.implicitHeight + 10
    radius: 6
    color: tileMouseArea.containsMouse ? Qt.alpha(Theme.col14, 0.30) : (tile.active ? Qt.alpha(Theme.col14, 0.24) : Qt.alpha(Theme.col14, 0.10))

    Behavior on color {
        ColorAnimation {
            duration: 150
        }

    }

    RowLayout {
        id: tileContent

        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            leftMargin: 8
            rightMargin: 8
            topMargin: 5
        }

        spacing: 8

        Text {
            Layout.alignment: Qt.AlignVCenter
            text: tile.glyph
            font.family: Theme.iconFont
            font.pixelSize: Theme.iconSize
            color: tile.active ? Theme.col11 : Theme.col14
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 1

            Text {
                Layout.fillWidth: true
                text: tile.label
                color: Theme.col14
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize - 1
                font.bold: tile.active
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                visible: text !== ""
                text: tile.detail
                color: Theme.col5
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize - 2
                elide: Text.ElideRight
            }

            Row {
                visible: tile.shortcut !== ""
                spacing: 3

                Repeater {
                    model: tile.shortcutKeys

                    Row {
                        id: keyToken

                        property int tokenIndex: index

                        spacing: 3

                        Text {
                            visible: keyToken.tokenIndex > 0
                            text: "+"
                            color: Theme.col5
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize - 3
                        }

                        Rectangle {
                            implicitWidth: keyLabel.implicitWidth + 8
                            implicitHeight: 15
                            radius: 3
                            color: Qt.alpha(Theme.col14, 0.14)

                            Text {
                                id: keyLabel

                                anchors.centerIn: parent
                                text: modelData
                                color: Theme.col14
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 3
                                font.bold: true
                            }

                        }

                    }

                }

            }

        }

    }

    MouseArea {
        id: tileMouseArea

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: tile.onActivate()
    }

    ToolTip {
        visible: tileMouseArea.containsMouse && (tile.label !== "" || tile.detail !== "")
        delay: 500
        text: tile.label + (tile.detail !== "" ? "\n" + tile.detail : "") + (tile.shortcut !== "" ? "\n" + tile.shortcut : "")
    }

}
