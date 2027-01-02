import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../../core"
import "../../ui/command-center"
import "../../ui/controls"

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: wallpaperWindow

        property var modelData
        property var wallpapers: []
        property string status: ""
        property bool loading: false
        property string applyingPath: ""
        property string query: ""
        property bool showNsfw: false
        property bool blurNsfw: true
        readonly property string folder: (Quickshell.env("HOME") || "") + "/Pictures/Wallpapers"
        readonly property string folderDisplay: folder.replace(Quickshell.env("HOME"), "~")
        readonly property var filtered: {
            var q = query.trim().toLowerCase();
            return wallpapers.filter(function (w) {
                if (!showNsfw && w.nsfw)
                    return false;
                if (q === "")
                    return true;
                if (w.name.toLowerCase().indexOf(q) !== -1)
                    return true;
                for (var i = 0; i < w.tags.length; i++)
                    if (w.tags[i].toLowerCase().indexOf(q) !== -1)
                        return true;
                return false;
            });
        }

        screen: modelData
        visible: AppState.backgroundOpen && AppState.backgroundScreen === modelData.name && !AppState.trimOpen
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        implicitWidth: 760
        implicitHeight: wallpaperBox.implicitHeight

        anchors {
            top: true
            right: true
        }

        margins {
            top: (AppState.barTops[modelData.name] ?? 0) + Theme.barHeight
            right: Theme.pad
        }

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        WlrLayershell.namespace: "quickshell:wallpaper"

        onVisibleChanged: {
            if (visible) {
                scan();
                queryField.text = "";
                Qt.callLater(() => {
                    if (wallpaperWindow.visible)
                        queryField.forceActiveFocus();
                });
            } else {
                queryField.text = "";
                status = "";
            }
        }

        function fileUrl(path) {
            return "file://" + path.split("/").map(function (part) {
                return encodeURIComponent(part);
            }).join("/");
        }

        function scan() {
            if (scanProc.running)
                return;
            loading = true;
            status = "Loading…";
            scanProc.running = true;
        }

        function parseStamp(s) {
            var m = /^(\d{4}):(\d{2}):(\d{2}) (\d{2}):(\d{2}):(\d{2})/.exec(s || "");
            if (!m)
                return 0;
            return Date.UTC(parseInt(m[1], 10), parseInt(m[2], 10) - 1, parseInt(m[3], 10), parseInt(m[4], 10), parseInt(m[5], 10), parseInt(m[6], 10));
        }

        function collectTags(item) {
            var out = [];
            var keys = ["Subject", "Keywords", "XMP-dc:Subject"];
            for (var k = 0; k < keys.length; k++) {
                var value = item[keys[k]];
                if (value === undefined || value === null)
                    continue;
                var values = Array.isArray(value) ? value : [value];
                for (var i = 0; i < values.length; i++) {
                    var t = String(values[i]).trim();
                    if (t !== "" && out.indexOf(t) === -1)
                        out.push(t);
                }
            }
            return out;
        }

        function handleScan(text) {
            var list = [];
            if (text.trim() !== "") {
                try {
                    var items = JSON.parse(text);
                    for (var i = 0; i < items.length; i++) {
                        var item = items[i];
                        var path = item.SourceFile || "";
                        if (path === "")
                            continue;
                        var tags = collectTags(item);
                        var purity = String(item.Label || "").toLowerCase();
                        var nsfw = purity === "nsfw";
                        if (!nsfw) {
                            for (var ti = 0; ti < tags.length; ti++) {
                                if (tags[ti].toLowerCase() === "nsfw") {
                                    nsfw = true;
                                    break;
                                }
                            }
                        }
                        var width = Number(item.ImageWidth || 0);
                        var height = Number(item.ImageHeight || 0);
                        if ((!width || !height) && typeof item.ImageSize === "string") {
                            var m = /^(\d+)x(\d+)$/.exec(item.ImageSize);
                            if (m) {
                                width = parseInt(m[1], 10);
                                height = parseInt(m[2], 10);
                            }
                        }
                        list.push({
                            "path": path,
                            "name": path.substring(path.lastIndexOf("/") + 1),
                            "file_size": item.FileSize || 0,
                            "modified": parseStamp(item.FileModifyDate),
                            "width": width,
                            "height": height,
                            "tags": tags,
                            "nsfw": nsfw,
                            "thumb": fileUrl(path)
                        });
                    }
                } catch (e) {
                    wallpapers = [];
                    loading = false;
                    status = "Could not read " + folderDisplay;
                    return;
                }
            }
            list.sort(function (a, b) {
                return b.modified - a.modified;
            });
            wallpapers = list;
            loading = false;
            if (list.length === 0)
                status = "No wallpapers in " + folderDisplay;
            else
                status = list.length + (list.length === 1 ? " wallpaper" : " wallpapers");
        }

        function aspectMatches(w, h, tw, th) {
            if (!w || !h || !tw || !th)
                return true;
            var l = w * th;
            var r = h * tw;
            return Math.abs(l - r) * 1000 <= Math.min(l, r);
        }

        function requestTrim(entry) {
            if (!entry || !entry.path || !entry.width || !entry.height)
                return;
            AppState.openTrim({
                "kind": "local",
                "path": entry.path,
                "cropKey": entry.path,
                "image": entry.thumb,
                "name": entry.name,
                "width": entry.width,
                "height": entry.height,
                "targetWidth": modelData.width,
                "targetHeight": modelData.height,
                "screen": modelData.name
            });
        }

        function applyEntry(entry) {
            if (applyProc.running || !entry || !entry.path)
                return;
            var crop = AppState.cropFor(entry.path);
            if (crop === "" && !aspectMatches(entry.width, entry.height, modelData.width, modelData.height)) {
                requestTrim(entry);
                return;
            }
            applyingPath = entry.path;
            status = "Applying " + entry.name + "…";
            applyProc.entryName = entry.name;
            applyProc.command = ["wallswitch", entry.path, modelData.width + "x" + modelData.height, crop];
            applyProc.running = true;
        }

        Shortcut {
            sequence: "Escape"
            onActivated: AppState.backgroundOpen = false
        }

        Process {
            id: scanProc

            command: [
                "sh",
                "-c",
                'dir="$1"; [ -d "$dir" ] || { printf "[]"; exit 0; }; exec exiftool -r -j -q -q -m -ext png -ext jpg -ext jpeg -ext webp -ext gif -ext bmp "-FileSize#" "-FileModifyDate#" -ImageWidth -ImageHeight -ImageSize -Subject -Keywords -XMP:Label "$dir"',
                "sh",
                wallpaperWindow.folder
            ]
            running: false

            stdout: StdioCollector {
                onStreamFinished: wallpaperWindow.handleScan(text)
            }

            onExited: (exitCode, exitStatus) => {
                if (exitCode !== 0 && wallpaperWindow.loading) {
                    wallpaperWindow.loading = false;
                    wallpaperWindow.status = "Could not read " + wallpaperWindow.folderDisplay;
                }
            }
        }

        Process {
            id: applyProc

            property string entryName: ""
            running: false

            stdout: StdioCollector { }
            stderr: StdioCollector { }

            onExited: (exitCode, exitStatus) => {
                if (exitCode === 0)
                    wallpaperWindow.status = "Applied " + applyProc.entryName;
                else
                    wallpaperWindow.status = "Failed to apply " + applyProc.entryName;
                wallpaperWindow.applyingPath = "";
            }
        }

        Rectangle {
            id: wallpaperBox

            anchors.fill: parent
            radius: 10
            color: Theme.colBg
            border.width: 0
            implicitHeight: wallpaperColumn.implicitHeight + 20

            ColumnLayout {
                id: wallpaperColumn

                anchors {
                    fill: parent
                    margins: 10
                }

                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: "Background"
                        color: Theme.col14
                        font.pixelSize: Theme.fontSize + 1
                        font.family: Theme.fontFamily
                        font.bold: true
                    }

                    Text {
                        Layout.fillWidth: true
                        text: wallpaperWindow.status
                        color: Theme.col1
                        font.pixelSize: Theme.fontSize - 1
                        font.family: Theme.fontFamily
                        elide: Text.ElideRight
                    }

                    CommandCenterButton {
                        glyph: "󰑐"
                        name: "Refresh wallpapers"
                        onActivate: () => wallpaperWindow.scan()
                    }

                    CommandCenterButton {
                        glyph: "󰅖"
                        name: "Close"
                        onActivate: () => AppState.backgroundOpen = false
                    }

                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    SearchField {
                        id: queryField

                        Layout.fillWidth: true
                        placeholderText: "Filter wallpapers…"
                        onTextChanged: wallpaperWindow.query = text
                        Keys.onEscapePressed: AppState.backgroundOpen = false
                    }

                    FilterChip {
                        label: "NSFW"
                        selected: wallpaperWindow.showNsfw
                        onToggled: wallpaperWindow.showNsfw = !wallpaperWindow.showNsfw
                    }

                    FilterChip {
                        label: "Blur NSFW"
                        selected: wallpaperWindow.blurNsfw
                        onToggled: wallpaperWindow.blurNsfw = !wallpaperWindow.blurNsfw
                    }

                }

                Flickable {
                    id: resultsFlick

                    Layout.fillWidth: true
                    Layout.preferredHeight: wallpaperWindow.filtered.length === 0 ? 100 : Math.min(resultsGrid.implicitHeight, Math.max(160, (wallpaperWindow.modelData?.height ?? 1080) * 0.62))
                    contentWidth: width
                    contentHeight: resultsGrid.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    ScrollBar.vertical: ScrollBar {
                        id: vbar

                        policy: ScrollBar.AsNeeded
                        width: 4

                        contentItem: Rectangle {
                            implicitWidth: 4
                            radius: 2
                            color: Theme.col1
                            opacity: vbar.pressed ? 0.9 : 0.5
                        }

                        background: Item { }

                    }

                    Grid {
                        id: resultsGrid

                        width: resultsFlick.width - 8
                        columns: 3
                        spacing: 8

                        Repeater {
                            model: wallpaperWindow.filtered

                            WallpaperTile {
                                entry: modelData
                                working: wallpaperWindow.applyingPath === modelData.path
                                blurred: wallpaperWindow.blurNsfw && modelData.nsfw
                                width: (resultsGrid.width - resultsGrid.spacing * (resultsGrid.columns - 1)) / resultsGrid.columns
                                onApplyRequested: wallpaperWindow.applyEntry(modelData)
                                onTrimRequested: wallpaperWindow.requestTrim(modelData)
                            }

                        }

                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top
                        anchors.topMargin: 30
                        visible: wallpaperWindow.filtered.length === 0
                        text: wallpaperWindow.loading ? "Loading…" : (wallpaperWindow.wallpapers.length === 0 ? "No wallpapers in " + wallpaperWindow.folderDisplay : "No matches")
                        color: Theme.col3
                        font.pixelSize: Theme.fontSize
                        font.family: Theme.fontFamily
                    }

                }

            }

        }

    }

}
