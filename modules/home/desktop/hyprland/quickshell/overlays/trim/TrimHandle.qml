import QtQuick
import "../../core"

Rectangle {
    id: handle

    property string corner: ""
    property Item stage: null

    signal dragStarted(string corner, real sx, real sy)
    signal dragMoved(string corner, real sx, real sy)

    width: 14
    height: 14
    radius: 3
    color: Theme.col14
    border.width: 1
    border.color: Theme.colBg
    z: 2

    MouseArea {
        id: handleArea

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: handle.corner === "tl" || handle.corner === "br" ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor

        property bool dragging: false

        onPressed: (mouse) => {
            if (!handle.stage)
                return;
            dragging = true;
            var p = mapToItem(handle.stage, mouse.x, mouse.y);
            handle.dragStarted(handle.corner, p.x, p.y);
        }
        onPositionChanged: (mouse) => {
            if (!dragging || !handle.stage)
                return;
            var p = mapToItem(handle.stage, mouse.x, mouse.y);
            handle.dragMoved(handle.corner, p.x, p.y);
        }
        onReleased: dragging = false
        onCanceled: dragging = false
    }

}
