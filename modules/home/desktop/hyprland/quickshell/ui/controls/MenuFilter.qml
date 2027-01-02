import QtQuick
import "../../core"

Rectangle {
    id: menuFilter

    property string label: ""
    property string summary: ""
    property bool open: false
    signal toggled()

    implicitWidth: row.implicitWidth + 16
    implicitHeight: 22
    radius: 4
    color: menuFilter.open ? Qt.alpha(Theme.col14, 0.28) : (menuMouseArea.containsMouse ? Qt.alpha(Theme.col14, 0.20) : Qt.alpha(Theme.col1, 0.12))
    border.width: menuFilter.open ? 1 : 0
    border.color: Qt.alpha(Theme.col14, 0.55)

    Row {
        id: row

        anchors.centerIn: parent
        spacing: 5

        Text {
            text: menuFilter.label
            color: Theme.col3
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize - 1
        }

        Text {
            text: menuFilter.summary
            color: Theme.col14
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize - 1
            font.bold: true
        }

        Text {
            text: menuFilter.open ? "▴" : "▾"
            color: Theme.col3
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize - 2
        }

    }

    MouseArea {
        id: menuMouseArea

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: menuFilter.toggled()
    }

}
