import "../../core"
import QtQuick
import QtQuick.Controls

Rectangle {
    id: commandCenterButton

    property string glyph
    property string name: ""
    property bool active: false
    property var onActivate: () => {
    }

    implicitWidth: 34
    implicitHeight: 26
    radius: 5
    color: buttonMouseArea.containsMouse ? Qt.alpha(Theme.col14, 0.30) : Qt.alpha(Theme.col14, 0.12)

    Behavior on color {
        ColorAnimation {
            duration: 150
        }

    }

    Text {
        anchors.centerIn: parent
        text: commandCenterButton.glyph
        font.family: Theme.iconFont
        font.pixelSize: Theme.iconSize
        color: buttonMouseArea.containsMouse ? Theme.col14 : (commandCenterButton.active ? Theme.col11 : Theme.col14)
    }

    ToolTip {
        visible: commandCenterButton.name !== "" && buttonMouseArea.containsMouse
        delay: 450
        text: commandCenterButton.name
    }

    MouseArea {
        id: buttonMouseArea

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: commandCenterButton.onActivate()
    }

}
