pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire

// Shared shell state: caffeine, command-center open/hover bookkeeping and
// the active MPRIS player. The bar (bar/Bar.qml) and the command center
// (overlays/command-center/CommandCenter.qml) both read through this singleton; layout metrics
// and palette live in Theme, pure helpers in Format.
Singleton {
    id: appState

    // caffeine: bar surface idle-inhibits while on
    property bool idleInhibited: false

    // command center state: screen it opened on + hover-dismiss
    property bool commandCenterOpen: false
    // hover-dismiss: stays open over popup/clock, grace timer after
    property bool commandCenterHoverPopup: false
    property bool commandCenterHoverClock: false
    property var commandCenterScreen: null
    // keybinds overlay state+data (loaded from hyprctl binds)
    property bool bindsOpen: false
    property var bindsScreen: null
    property var binds: []
    // wallhaven browser overlay state (screen name)
    property bool wallhavenOpen: false
    property string wallhavenScreen: ""
    // local background switcher overlay state (screen name)
    property bool backgroundOpen: false
    property string backgroundScreen: ""
    // trim crop editor overlay state (screen name + request)
    property bool trimOpen: false
    property string trimScreen: ""
    property var trimRequest: ({})
    // saved crop regions (key = image path or Wallhaven URL)
    property var savedCrops: ({})
    // bar y-offset per output (stacked bars sit above y=0)
    property var barTops: ({})

    function toggleCommandCenter(screen) {
        layerQuery.running = true;
        appState.bindsOpen = false;
        appState.wallhavenOpen = false;
        appState.backgroundOpen = false;
        appState.trimOpen = false;
        if (appState.commandCenterOpen && appState.commandCenterScreen === screen) {
            appState.commandCenterOpen = false;
            return ;
        }
        appState.commandCenterScreen = screen;
        appState.activePlayer?.positionChanged();
        appState.commandCenterOpen = true;
        refreshBinds();
    }

    function refreshBinds() {
        bindsConfig.reload();
        bindsConfig.waitForJob();
        bindsQuery.running = false;
        bindsQuery.running = true;
    }

    function shortcutFor(action) {
        for (var i = 0; i < appState.binds.length; i++) {
            if (appState.binds[i].action === action)
                return appState.binds[i].combo;
        }
        return "";
    }

    // overlay target: command center screen, else the focused monitor
    function activeScreen() {
        if (appState.commandCenterScreen)
            return appState.commandCenterScreen;
        var name = Hyprland.focusedMonitor?.name ?? "";
        var screens = Quickshell.screens;
        for (var i = 0; i < screens.length; i++)
            if (screens[i].name === name)
                return screens[i];
        return screens.length > 0 ? screens[0] : null;
    }

    function toggleBinds() {
        appState.trimOpen = false;
        if (appState.bindsOpen) {
            appState.bindsOpen = false;
            return ;
        }
        appState.bindsScreen = activeScreen();
        appState.commandCenterOpen = false;
        appState.wallhavenOpen = false;
        appState.backgroundOpen = false;
        appState.bindsOpen = true;
        refreshBinds();
    }

    function toggleWallhaven() {
        appState.trimOpen = false;
        refreshCrops();
        if (appState.wallhavenOpen) {
            appState.wallhavenOpen = false;
            return;
        }
        appState.wallhavenScreen = activeScreen()?.name ?? "";
        appState.commandCenterOpen = false;
        appState.bindsOpen = false;
        appState.backgroundOpen = false;
        appState.wallhavenOpen = true;
    }

    function toggleBackground() {
        appState.trimOpen = false;
        refreshCrops();
        if (appState.backgroundOpen) {
            appState.backgroundOpen = false;
            return;
        }
        appState.backgroundScreen = activeScreen()?.name ?? "";
        appState.commandCenterOpen = false;
        appState.bindsOpen = false;
        appState.wallhavenOpen = false;
        appState.backgroundOpen = true;
    }

    function openTrim(request) {
        refreshCrops();
        appState.trimRequest = request;
        appState.trimScreen = request?.screen ?? appState.activeScreen()?.name ?? "";
        appState.commandCenterOpen = false;
        appState.bindsOpen = false;
        appState.trimOpen = true;
    }

    function closeTrim() {
        appState.trimOpen = false;
        appState.trimScreen = "";
        appState.trimRequest = ({});
    }

    function hideUiForTrim() {
        appState.trimOpen = false;
        appState.wallhavenOpen = false;
        appState.backgroundOpen = false;
        appState.commandCenterOpen = false;
        appState.bindsOpen = false;
    }

    function parseCrops() {
        try {
            var obj = JSON.parse(cropsFile.text());
            appState.savedCrops = obj && typeof obj === "object" ? obj : ({});
        } catch (e) {
            appState.savedCrops = ({});
        }
    }

    function refreshCrops() {
        cropsFile.reload();
        cropsFile.waitForJob();
        parseCrops();
    }

    function cropFor(key) {
        var crops = appState.savedCrops;
        return crops && key && crops[key] ? String(crops[key]) : "";
    }

    readonly property MprisPlayer activePlayer: Mpris.players.values.find((p) => p.isPlaying) ?? Mpris.players.values[0] ?? null

    // hover-dismiss: close once the pointer is over neither popup nor clock
    Timer {
        interval: 150
        running: appState.commandCenterOpen && !appState.commandCenterHoverPopup && !appState.commandCenterHoverClock
        onTriggered: appState.commandCenterOpen = false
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

    FileView {
        id: cropsFile

        path: Quickshell.env("HOME") + "/.local/state/theming/crops.json"
        watchChanges: true
        onFileChanged: {
            cropsFile.reload();
            cropsFile.waitForJob();
            appState.parseCrops();
        }
        Component.onCompleted: {
            cropsFile.reload();
            cropsFile.waitForJob();
            appState.parseCrops();
        }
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
                        parsed = Binds.parseLuaBinds(bindsConfig.text());
                    } catch (pe) {}
                    for (var i = 0; i < raw.length; i++) {
                        var b = raw[i];
                        if (b.key === "" && b.keycode === 0)
                            continue;
                        var id = Binds.bindId(b);
                        var info = parsed[id];
                        var desc = info && info.label ? info.label : null;
                        var detail = info && info.detail ? info.detail : "";
                        var category = info && info.category ? info.category : "";
                        if (!desc) {
                            desc = (b.description && b.description !== "") ? b.description : Binds.bindAction(b.dispatcher);
                            category = Binds.bindCategory(desc);
                        }
                        var flags = [];
                        if (b.locked)
                            flags.push("locked");
                        if (b.repeating || b.repeat)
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
                            "combo": Binds.bindCombo(b),
                            "action": desc,
                            "detail": detail,
                            "category": category,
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
                function keyRank(k) {
                    if (k === "")
                        return 99;
                    if (/^\d$/.test(k))
                        return k === "0" ? 10 : parseInt(k, 10);
                    var lower = k.toLowerCase();
                    if (lower === "left")
                        return 20;
                    if (lower === "right")
                        return 21;
                    if (lower === "up")
                        return 22;
                    if (lower === "down")
                        return 23;
                    return 30;
                }
                list.sort(function(a, b) {
                    var ra = rank(a.modmask);
                    var rb = rank(b.modmask);
                    if (ra !== rb)
                        return ra - rb;
                    var ka = keyRank(a.key);
                    var kb = keyRank(b.key);
                    if (ka !== kb)
                        return ka - kb;
                    if (a.key !== b.key)
                        return a.key < b.key ? -1 : 1;
                    return 0;
                });
                appState.binds = list;
            }
        }
    }

    // position is not reactive: re-emit on a tick while command center open + playing
    Timer {
        interval: 500
        running: appState.commandCenterOpen && appState.activePlayer !== null && appState.activePlayer.isPlaying
        repeat: true
        triggeredOnStart: true
        onTriggered: appState.activePlayer.positionChanged()
    }

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource]
    }

}
