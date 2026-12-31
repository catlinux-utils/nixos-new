pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire

// Shared shell state: caffeine, command-center open/hover bookkeeping and
// the active MPRIS player. The bar (bar/Bar.qml) and the command center
// (cc/CommandCenter.qml) both read through this singleton; layout metrics
// and palette live in Theme, pure helpers in Utils.
Singleton {
    id: appState

    // caffeine: bar surface idle-inhibits while on
    property bool idleInhibited: false

    // command center state: screen it opened on + hover-dismiss
    property bool ccOpen: false
    // hover-dismiss: stays open over popup/clock, grace timer after
    property bool ccHoverPopup: false
    property bool ccHoverClock: false
    property var ccScreen: null
    // bar y-offset per output (stacked bars sit above y=0)
    property var barTops: ({})

    function toggleCc(screen) {
        layerQuery.running = true;
        if (appState.ccOpen && appState.ccScreen === screen) {
            appState.ccOpen = false;
            return ;
        }
        appState.ccScreen = screen;
        appState.activePlayer?.positionChanged();
        appState.ccOpen = true;
    }

    readonly property MprisPlayer activePlayer: Mpris.players.values.find((p) => p.isPlaying) ?? Mpris.players.values[0] ?? null

    Process {
        id: layerQuery

        command: ["hyprctl", "-j", "layers"]
        running: false

        stdout: StdioCollector {
            onStreamFinished: {
                var tops = {};
                try {
                    var outputs = JSON.parse(text);
                    for (var output in outputs) {
                        var levels = outputs[output].levels;
                        for (var level in levels)
                            for (var i = 0; i < levels[level].length; i++)
                                if (levels[level][i].namespace === "quickshell:bar")
                                    tops[output] = levels[level][i].y;
                    }
                } catch (e) {}
                appState.barTops = tops;
            }
        }

    }

    // position is not reactive: re-emit on a tick while cc open + playing
    Timer {
        interval: 500
        running: appState.ccOpen && appState.activePlayer !== null && appState.activePlayer.isPlaying
        repeat: true
        triggeredOnStart: true
        onTriggered: appState.activePlayer.positionChanged()
    }

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource]
    }

}
