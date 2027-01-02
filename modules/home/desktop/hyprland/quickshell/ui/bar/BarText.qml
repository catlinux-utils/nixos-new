import "../../core"
import QtQuick
import QtQuick.Layouts

Text {
    color: Theme.barText
    font.pixelSize: Theme.fontSize
    font.family: Theme.fontFamily
    font.bold: true
    Layout.alignment: Qt.AlignVCenter
    verticalAlignment: Text.AlignVCenter

    Behavior on color {
        ColorAnimation {
            duration: 150
        }

    }

}
