import "../../core"
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: box

    default property alias content: boxRow.data
    property bool interactive: false
    property color tint: "white"
    property real hoverAlpha: 0.55

    Layout.preferredHeight: Theme.barHeight - 8
    Layout.alignment: Qt.AlignVCenter
    Layout.leftMargin: 3
    Layout.rightMargin: 3
    implicitWidth: boxRow.implicitWidth + 20
    radius: 6
    color: interactive && boxHover.hovered ? Qt.alpha(tint, hoverAlpha) : Qt.alpha(Theme.col1, 0.10)
    border.width: 0

    Behavior on color {
        ColorAnimation {
            duration: 150
        }

    }

    HoverHandler {
        id: boxHover

        cursorShape: interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    RowLayout {
        id: boxRow

        anchors {
            fill: parent
            leftMargin: 10
            rightMargin: 10
        }

        spacing: 5
    }

}
