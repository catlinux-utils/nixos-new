import "../../core"
import QtQuick
import QtQuick.Controls

Slider {
    id: commandCenterSlider

    implicitHeight: 22

    background: Rectangle {
        x: commandCenterSlider.leftPadding
        y: commandCenterSlider.topPadding + (commandCenterSlider.availableHeight - height) / 2
        width: commandCenterSlider.availableWidth
        height: 4
        radius: 2
        color: Qt.alpha(Theme.col1, 0.15)

        Rectangle {
            width: commandCenterSlider.visualPosition * parent.width
            height: parent.height
            radius: 2
            color: Theme.col14
        }

    }

    handle: Rectangle {
        x: commandCenterSlider.leftPadding + commandCenterSlider.visualPosition * (commandCenterSlider.availableWidth - width)
        y: commandCenterSlider.topPadding + (commandCenterSlider.availableHeight - height) / 2
        width: 12
        height: 12
        radius: 6
        color: Theme.col14
        border.width: 1
        border.color: Theme.colBg
    }

}
