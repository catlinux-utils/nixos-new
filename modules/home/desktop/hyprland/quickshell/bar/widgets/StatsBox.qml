import QtQuick
import "../../ui/bar"
import "../segments"
import "../../ui/controls"

BarBox {
    id: statsBox

    tint: Theme.col1
    hoverAlpha: 0.18
    interactive: true

    VolumeSegment { id: volumeSegment }

    MiniSeparator {
        visible: volumeSegment.visible
    }

    MicSegment { id: micSegment }

    MiniSeparator {
        visible: micSegment.visible
    }

    BatterySegment { id: batterySegment }

    MiniSeparator {
        visible: batterySegment.visible
    }

    ResourcesSegment { id: resourcesSegment }

}
