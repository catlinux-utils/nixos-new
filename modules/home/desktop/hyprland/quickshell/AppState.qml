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
    // keybinds overlay state+data (loaded from hyprctl binds)
    property bool bindsOpen: false
    property var bindsScreen: null
    property var binds: []
    // bar y-offset per output (stacked bars sit above y=0)
    property var barTops: ({})

    function toggleCc(screen) {
        layerQuery.running = true;
        appState.bindsOpen = false;
        if (appState.ccOpen && appState.ccScreen === screen) {
            appState.ccOpen = false;
            return ;
        }
        appState.ccScreen = screen;
        appState.activePlayer?.positionChanged();
        appState.ccOpen = true;
    }

    function toggleBinds() {
        if (appState.bindsOpen) {
            appState.bindsOpen = false;
            return ;
        }
        appState.bindsScreen = appState.ccScreen;
        appState.ccOpen = false;
        appState.bindsOpen = true;
        bindsConfig.reload();
        bindsConfig.waitForJob();
        bindsQuery.running = false;
        bindsQuery.running = true;
    }

    readonly property MprisPlayer activePlayer: Mpris.players.values.find((p) => p.isPlaying) ?? Mpris.players.values[0] ?? null

    // hover-dismiss: close once the pointer is over neither popup nor clock
    Timer {
        interval: 150
        running: appState.ccOpen && !appState.ccHoverPopup && !appState.ccHoverClock
        onTriggered: appState.ccOpen = false
    }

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

    FileView {
        id: bindsConfig

        path: Quickshell.env("HOME") + "/.config/hypr/hyprland.lua"
    }

    Process {
        id: bindsQuery

        command: ["hyprctl", "-j", "binds"]
        running: false

        stdout: StdioCollector {
            onStreamFinished: {
                var list = [];
                try {
                    var raw = JSON.parse(text);
                    var parsed = {};
                    try {
                        parsed = Utils.parseLuaBinds(bindsConfig.text());
                    } catch (pe) {}
                    for (var i = 0; i < raw.length; i++) {
                        var b = raw[i];
                        if (b.key === "" && b.keycode === 0)
                            continue;
                        var id = Utils.bindId(b);
                        var desc = parsed[id];
                        if (desc === undefined)
                            desc = (b.description && b.description !== "") ? b.description : Utils.bindAction(b.dispatcher);
                        var flags = [];
                        if (b.locked)
                            flags.push("locked");
                        if (b.repeating)
                            flags.push("repeating");
                        if (b.release)
                            flags.push("release");
                        if (b.longPress)
                            flags.push("long press");
                        if (b.non_consuming)
                            flags.push("non-consuming");
                        if (b.mouse)
                            flags.push("mouse");
                        if (b.submap)
                            flags.push("submap: " + b.submap);
                        list.push({
                            "combo": Utils.bindCombo(b),
                            "action": desc,
                            "flags": flags.join(" · "),
                            "modmask": b.modmask,
                            "key": b.key || "",
                            "submap": b.submap || ""
                        });
                    }
                } catch (e) {}
                function rank(m) {
                    if (m === 64)
                        return 0;
                    if (m === 65)
                        return 1;
                    if (m === 72)
                        return 2;
                    if (m === 8)
                        return 3;
                    if (m === 0)
                        return 5;
                    return 4;
                }
                list.sort(function(a, b) {
                    var ra = rank(a.modmask);
                    var rb = rank(b.modmask);
                    if (ra !== rb)
                        return ra - rb;
                    if (a.key !== b.key)
                        return a.key < b.key ? -1 : 1;
                    return 0;
                });
                appState.binds = list;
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
