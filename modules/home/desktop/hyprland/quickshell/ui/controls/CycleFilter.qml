import QtQuick
import QtQuick.Controls
import "../../core"

Rectangle {
    id: cycle

    property string label: ""
    property var options: []
    property int index: 0
    readonly property var current: options.length > 0 ? (options[Math.min(index, options.length - 1)] ?? options[0]) : ({
        "label": "",
        "value": ""
    })
    signal changed()

    onOptionsChanged: {
        if (index >= options.length) {
            index = Math.max(0, options.length - 1);
            changed();
        }
    }

    implicitWidth: row.implicitWidth + 16
    implicitHeight: 22
    radius: 4
    color: cycleMouseArea.containsMouse ? Qt.alpha(Theme.col14, 0.20) : Qt.alpha(Theme.col1, 0.12)

    Row {
        id: row

        anchors.centerIn: parent
        spacing: 5

        Text {
            text: cycle.label
            color: Theme.col3
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize - 1
        }

        Text {
            text: cycle.current.label
            color: Theme.col14
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize - 1
            font.bold: true
        }

        Text {
            text: "▾"
            color: Theme.col3
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize - 2
        }

    }

    MouseArea {
        id: cycleMouseArea

        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: (mouse) => {
            if (cycle.options.length === 0)
                return;
            var step = mouse.button === Qt.RightButton ? cycle.options.length - 1 : 1;
            cycle.index = (cycle.index + step) % cycle.options.length;
            cycle.changed();
        }
    }

    ToolTip {
        visible: cycleMouseArea.containsMouse
        delay: 600
        text: "Click: next · right-click: previous"
    }

}
