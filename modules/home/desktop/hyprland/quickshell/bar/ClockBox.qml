import QtQuick
import QtQuick.Layouts
import Quickshell
import ".."
import "../ui"

BarBox {
    id: clockBox

    property var ccScreen: null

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
            onContainsMouseChanged: AppState.ccHoverClock = containsMouse
            onClicked: clockBox.toggled(clockBox.ccScreen)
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
