import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../core"
import "../../ui/bar"

BarBox {
    id: clockBox

    property var commandCenterScreen: null

    signal toggled(var scr)

    Layout.rightMargin: Theme.pad
    tint: Theme.col1
    hoverAlpha: 0.18
    interactive: true

    Item {
        id: clockRoot

        Layout.fillHeight: true
        Layout.preferredWidth: clockText.implicitWidth

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            hoverEnabled: true
            onContainsMouseChanged: AppState.commandCenterHoverClock = containsMouse
            onClicked: clockBox.toggled(clockBox.commandCenterScreen)
        }

        BarText {
            id: clockText

            anchors.verticalCenter: parent.verticalCenter
            text: Qt.locale().toString(clock.date, "dddd - dd/MM/yyyy - hh:mm")
            color: Theme.barText

            SystemClock {
                id: clock

                precision: SystemClock.Seconds
            }

        }

    }

}
