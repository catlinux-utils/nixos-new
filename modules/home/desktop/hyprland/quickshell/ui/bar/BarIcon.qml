import "../../core"
import QtQuick
import QtQuick.Layouts

Text {
    color: Theme.barIcon
    font.family: Theme.iconFont
    font.pixelSize: Theme.iconSize
    Layout.alignment: Qt.AlignVCenter
    verticalAlignment: Text.AlignVCenter

    Behavior on color {
        ColorAnimation {
            duration: 150
        }

    }

}
