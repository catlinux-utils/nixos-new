import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import "../../core"
import "../../ui/bar"
import "../../ui/controls"

Item {
    id: micSegment

    readonly property PwNode mic: Pipewire.defaultAudioSource

    visible: mic !== null
    Layout.fillHeight: true
    Layout.preferredWidth: micRow.implicitWidth

    RowLayout {
        id: micRow

        anchors.centerIn: parent
        spacing: 5

        BarIcon {
            text: Format.micIcon(micSegment.mic?.audio?.muted ?? false)
            color: (micSegment.mic?.audio?.muted ?? false) ? Theme.barDim : Theme.barIcon
        }

    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (micSegment.mic?.audio)
                micSegment.mic.audio.muted = !micSegment.mic.audio.muted;
        }
    }

}
