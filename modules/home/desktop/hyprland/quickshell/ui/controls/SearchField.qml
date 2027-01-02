import QtQuick
import QtQuick.Controls
import "../../core"

TextField {
    id: field

    implicitHeight: 26
    leftPadding: 8
    rightPadding: 8
    topPadding: 0
    bottomPadding: 0
    verticalAlignment: TextInput.AlignVCenter
    placeholderTextColor: Theme.col3
    color: Theme.col14
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize - 1
    selectionColor: Qt.alpha(Theme.col14, 0.35)
    selectedTextColor: Theme.col14
    selectByMouse: true

    background: Rectangle {
        radius: 5
        color: Qt.alpha(Theme.col1, 0.12)
        border.width: field.activeFocus ? 1 : 0
        border.color: Theme.col14
    }

}
