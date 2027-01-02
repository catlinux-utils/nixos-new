import QtQuick
import "../../core"

Rectangle {
    id: chip

    property string label: ""
    property bool selected: false
    signal toggled()

    implicitWidth: chipText.implicitWidth + 16
    implicitHeight: 22
    radius: 4
    color: chip.selected ? Qt.alpha(Theme.col14, 0.28) : (chipMouseArea.containsMouse ? Qt.alpha(Theme.col14, 0.18) : Qt.alpha(Theme.col1, 0.12))
    border.width: chip.selected ? 1 : 0
    border.color: Qt.alpha(Theme.col14, 0.55)

    Text {
        id: chipText

        anchors.centerIn: parent
        text: chip.label
        color: chip.selected ? Theme.col14 : Theme.col3
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize - 1
        font.bold: chip.selected
    }

    MouseArea {
        id: chipMouseArea

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: chip.toggled()
    }

}
