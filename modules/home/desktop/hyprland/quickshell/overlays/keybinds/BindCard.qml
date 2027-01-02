import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../../core"

Rectangle {
    id: bindRow

    property var entry: ({})
    readonly property var flagItems: entry.flags !== "" ? entry.flags.split(" · ") : []

    height: bindContent.implicitHeight + 10
    radius: 4
    color: rowMouse.containsMouse ? Qt.alpha(Theme.col14, 0.12) : "transparent"

    RowLayout {
        id: bindContent

        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            leftMargin: 6
            rightMargin: 6
            topMargin: 5
        }

        spacing: 8

        Row {
            Layout.alignment: Qt.AlignVCenter
            spacing: 3

            Repeater {
                model: bindRow.entry.combo.split(" + ")

                Row {
                    id: keyToken

                    property int tokenIndex: index
                    property string token: modelData

                    spacing: 3

                    Text {
                        visible: keyToken.tokenIndex > 0
                        text: "+"
                        color: Theme.col3
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize - 2
                    }

                    Rectangle {
                        implicitWidth: keyLabel.implicitWidth + 10
                        implicitHeight: 18
                        radius: 3
                        color: Qt.alpha(Theme.col14, 0.15)

                        Text {
                            id: keyLabel

                            anchors.centerIn: parent
                            text: keyToken.token
                            color: Theme.col14
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize - 2
                            font.bold: true
                        }

                    }

                }

            }

        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 0

            Text {
                Layout.fillWidth: true
                text: bindRow.entry.action
                color: Theme.col7
                font.pixelSize: Theme.fontSize - 1
                font.family: Theme.fontFamily
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                visible: text !== ""
                text: bindRow.entry.detail
                color: Theme.col3
                font.pixelSize: Theme.fontSize - 3
                font.family: Theme.iconFont
                elide: Text.ElideRight
            }

        }

        Row {
            Layout.alignment: Qt.AlignVCenter
            spacing: 4

            Repeater {
                model: bindRow.flagItems

                Rectangle {
                    visible: modelData !== ""
                    implicitWidth: flagText.implicitWidth + 8
                    implicitHeight: 16
                    radius: 3
                    color: Qt.alpha(Theme.col11, 0.18)

                    Text {
                        id: flagText

                        anchors.centerIn: parent
                        text: modelData
                        color: Theme.col11
                        font.pixelSize: Theme.fontSize - 3
                        font.family: Theme.fontFamily
                        font.bold: true
                    }

                }

            }

        }

    }

    MouseArea {
        id: rowMouse

        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
    }

    ToolTip {
        visible: rowMouse.containsMouse && bindRow.entry.detail !== ""
        delay: 600
        text: bindRow.entry.detail
    }

}
