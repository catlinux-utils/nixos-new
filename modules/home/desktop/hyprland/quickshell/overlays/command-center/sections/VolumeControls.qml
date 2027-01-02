import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import "../../../core"
import "../../../ui/command-center"

RowLayout {
    id: volumeControls

    readonly property var sinkAudio: Pipewire.defaultAudioSink?.audio ?? null

    visible: sinkAudio !== null
    Layout.fillWidth: true
    spacing: 8

    CommandCenterButton {
        implicitWidth: 28
        glyph: Format.volumeIcon(volumeControls.sinkAudio?.muted ?? false, volumeControls.sinkAudio?.volume ?? 0)
        name: (volumeControls.sinkAudio?.muted ?? false) ? "Unmute" : "Mute"
        onActivate: () => {
            if (volumeControls.sinkAudio)
                volumeControls.sinkAudio.muted = !volumeControls.sinkAudio.muted;
        }
    }

    CommandCenterSlider {
        id: volumeSlider

        Layout.fillWidth: true
        from: 0
        to: 1
        stepSize: 0.01
        wheelEnabled: true
        value: volumeSlider.pressed ? volumeSlider.value : (volumeControls.sinkAudio?.volume ?? 0)
        onMoved: {
            if (volumeControls.sinkAudio)
                volumeControls.sinkAudio.volume = volumeSlider.value;
        }
    }

    CommandCenterValueText {
        text: Math.floor(volumeSlider.value * 100) + "%"
    }

}
