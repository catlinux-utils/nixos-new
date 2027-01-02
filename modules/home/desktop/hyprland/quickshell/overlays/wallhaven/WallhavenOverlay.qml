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
        id: wallhavenWindow

        property var modelData
        property var results: []
        property var meta: ({})
        property string status: ""
        property bool loading: false
        property string downloadingId: ""
        property string seed: ""
        property int currentPage: 1
        property int activePage: 1
        property int pendingPage: 0
        property bool categoryGeneral: true
        property bool categoryAnime: true
        property bool categoryPeople: true
        property bool puritySfw: true
        property bool puritySketchy: true
        property bool purityNsfw: false
        property string minRes: "3840x2160"
        property string ratio: "16x9"
        property string sortBy: "toplist"
        property string openFilter: ""
        property string apiKey: ""
        property bool keyPanelOpen: false
        property string keyStatus: ""
        property bool needsKey: false
        readonly property bool hasApiKey: apiKey !== ""
        readonly property string keyPath: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/wallhaven/api-key"
        readonly property string keyPathDisplay: keyPath.replace(Quickshell.env("HOME"), "~")
        readonly property int lastPage: meta && meta.last_page ? meta.last_page : 1
        readonly property bool nsfwSelected: purityNsfw
        readonly property string categorySummary: {
            var labels = [];
            if (categoryGeneral)
                labels.push("General");
            if (categoryAnime)
                labels.push("Anime");
            if (categoryPeople)
                labels.push("People");
            return labels.length === 3 ? "All" : labels.join(", ");
        }
        readonly property string puritySummary: {
            var labels = [];
            if (puritySfw)
                labels.push("SFW");
            if (puritySketchy)
                labels.push("Sketchy");
            if (purityNsfw)
                labels.push("NSFW");
            return labels.join("+");
        }
        readonly property var resolutionChoices: [
            {
                "label": "Any",
                "value": ""
            },
            {
                "label": "1080p+",
                "value": "1920x1080"
            },
            {
                "label": "1440p+",
                "value": "2560x1440"
            },
            {
                "label": "4K+",
                "value": "3840x2160"
            }
        ]
        readonly property var ratioChoices: [
            {
                "label": "Any",
                "value": ""
            },
            {
                "label": "16:9",
                "value": "16x9"
            },
            {
                "label": "16:10",
                "value": "16x10"
            },
            {
                "label": "21:9",
                "value": "21x9"
            },
            {
                "label": "32:9",
                "value": "32x9"
            }
        ]
        readonly property var sortChoices: [
            {
                "label": "Top 1M",
                "value": "toplist"
            },
            {
                "label": "Relevance",
                "value": "relevance"
            },
            {
                "label": "Newest",
                "value": "date_added"
            },
            {
                "label": "Views",
                "value": "views"
            },
            {
                "label": "Favorites",
                "value": "favorites"
            },
            {
                "label": "Random",
                "value": "random"
            }
        ]
        readonly property string resolutionSummary: optionLabel(resolutionChoices, minRes)
        readonly property string ratioSummary: optionLabel(ratioChoices, ratio)
        readonly property string sortSummary: optionLabel(sortChoices, sortBy)
        readonly property var activeChoices: {
            if (openFilter === "resolution")
                return resolutionChoices;
            if (openFilter === "ratio")
                return ratioChoices;
            if (openFilter === "sort")
                return sortChoices;
            return [];
        }
        readonly property string activeChoice: {
            if (openFilter === "resolution")
                return minRes;
            if (openFilter === "ratio")
                return ratio;
            if (openFilter === "sort")
                return sortBy;
            return "";
        }
        readonly property string filterTitle: ({
            "categories": "Type",
            "purity": "Purity",
            "resolution": "Resolution",
            "ratio": "Ratio",
            "sort": "Sort"
        })[openFilter] ?? ""

        screen: modelData
        visible: AppState.wallhavenOpen && AppState.wallhavenScreen === modelData.name && !AppState.trimOpen
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        implicitWidth: 760
        implicitHeight: wallhavenBox.implicitHeight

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
        WlrLayershell.namespace: "quickshell:wallhaven"

        Component.onCompleted: probeKey()

        onVisibleChanged: {
            if (visible) {
                probeKey();
                if (results.length === 0 && !loading && !searchProc.running)
                    runSearch(1);
                Qt.callLater(() => {
                    if (wallhavenWindow.visible)
                        queryField.forceActiveFocus();
                });
            } else {
                keyPanelOpen = false;
                keyPanel.clear();
                keyStatus = "";
                openFilter = "";
            }
        }

        function probeKey() {
            keyProbe.running = false;
            keyProbe.running = true;
        }

        function toggleKeyPanel() {
            keyPanelOpen = !keyPanelOpen;
            keyStatus = "";
            if (keyPanelOpen)
                keyPanel.focusField();
            else
                keyPanel.clear();
        }

        function sanitizeKey(s) {
            return s.replace(/[^A-Za-z0-9]/g, "");
        }

        function saveKey(rawText) {
            var k = sanitizeKey(rawText);
            if (k === "") {
                keyStatus = "Enter a valid API key";
                return;
            }
            if (keySave.running)
                return;
            keyStatus = "Saving…";
            keySave.pendingKey = k;
            keySave.running = true;
        }

        function removeKey() {
            if (keyDelete.running)
                return;
            keyStatus = "Removing…";
            keyDelete.running = true;
        }

        function optionLabel(options, value) {
            for (var i = 0; i < options.length; i++) {
                if (options[i].value === value)
                    return options[i].label;
            }
            return options.length > 0 ? options[0].label : "";
        }

        function chooseOption(filter, value) {
            if (filter === "resolution") {
                if (minRes === value)
                    return;
                minRes = value;
            } else if (filter === "ratio") {
                if (ratio === value)
                    return;
                ratio = value;
            } else if (filter === "sort") {
                if (sortBy === value)
                    return;
                sortBy = value;
            } else {
                return;
            }
            runSearch(1);
        }

        function apiUrl(page) {
            var params = [];
            var q = queryField.text.trim();
            if (q !== "")
                params.push("q=" + encodeURIComponent(q));
            var cats = (categoryGeneral ? "1" : "0") + (categoryAnime ? "1" : "0") + (categoryPeople ? "1" : "0");
            params.push("categories=" + cats);
            var purity = (puritySfw ? "1" : "0") + (puritySketchy ? "1" : "0") + (purityNsfw ? "1" : "0");
            params.push("purity=" + purity);
            if (minRes !== "")
                params.push("atleast=" + minRes);
            if (ratio !== "")
                params.push("ratios=" + ratio);
            var sort = sortBy;
            if (sort === "relevance" && q === "")
                sort = "toplist";
            if (sort === "toplist") {
                params.push("sorting=toplist");
                params.push("topRange=1M");
            } else if (sort === "random") {
                params.push("sorting=random");
                if (page > 1 && seed !== "")
                    params.push("seed=" + encodeURIComponent(seed));
            } else {
                params.push("sorting=" + sort);
            }
            params.push("page=" + page);
            return "https://wallhaven.cc/api/v1/search?" + params.join("&");
        }

        function runSearch(page) {
            if (nsfwSelected && !hasApiKey) {
                pendingPage = 0;
                if (searchProc.running)
                    searchProc.running = false;
                seed = "";
                results = [];
                meta = ({});
                loading = false;
                currentPage = 1;
                activePage = 1;
                needsKey = true;
                status = "Add a Wallhaven API key to search NSFW";
                return;
            }
            if (searchProc.running) {
                pendingPage = page;
                return;
            }
            needsKey = false;
            if (page === 1)
                seed = "";
            activePage = page;
            currentPage = page;
            loading = true;
            status = "Searching…";
            searchProc.response = "";
            var cmd = ["curl", "-sSL", "--max-time", "25"];
            if (nsfwSelected && apiKey !== "")
                cmd.push("--get", "--data-urlencode", "apikey=" + encodeURIComponent(apiKey));
            cmd.push(apiUrl(page));
            searchProc.command = cmd;
            searchProc.running = true;
        }

        function handleResponse(text) {
            try {
                var obj = JSON.parse(text);
                if (obj.error) {
                    results = [];
                    meta = ({});
                    status = "Wallhaven: " + obj.error;
                    loading = false;
                    return;
                }
                results = obj.data || [];
                meta = obj.meta || {};
                currentPage = meta.current_page || activePage;
                seed = meta.seed || "";
                var total = meta.total !== undefined ? meta.total : results.length;
                status = total + " results";
            } catch (e) {
                results = [];
                meta = ({});
                status = "Search failed";
            }
            loading = false;
        }

        function toggleCategory(which) {
            var count = (categoryGeneral ? 1 : 0) + (categoryAnime ? 1 : 0) + (categoryPeople ? 1 : 0);
            if (which === "general") {
                if (categoryGeneral && count === 1)
                    return;
                categoryGeneral = !categoryGeneral;
            } else if (which === "anime") {
                if (categoryAnime && count === 1)
                    return;
                categoryAnime = !categoryAnime;
            } else {
                if (categoryPeople && count === 1)
                    return;
                categoryPeople = !categoryPeople;
            }
            runSearch(1);
        }

        function togglePurity(which) {
            var count = (puritySfw ? 1 : 0) + (puritySketchy ? 1 : 0) + (purityNsfw ? 1 : 0);
            if (which === "sfw") {
                if (puritySfw && count === 1)
                    return;
                puritySfw = !puritySfw;
            } else if (which === "sketchy") {
                if (puritySketchy && count === 1)
                    return;
                puritySketchy = !puritySketchy;
            } else {
                if (purityNsfw && count === 1)
                    return;
                purityNsfw = !purityNsfw;
            }
            runSearch(1);
        }

        function entryDims(entry) {
            var w = Number(entry?.dimension_x || 0);
            var h = Number(entry?.dimension_y || 0);
            if ((!w || !h) && entry && typeof entry.resolution === "string") {
                var m = /^(\d+)x(\d+)$/.exec(entry.resolution);
                if (m) {
                    w = parseInt(m[1], 10);
                    h = parseInt(m[2], 10);
                }
            }
            return {
                "width": w,
                "height": h
            };
        }

        function aspectMatches(w, h, tw, th) {
            if (!w || !h || !tw || !th)
                return true;
            var l = w * th;
            var r = h * tw;
            return Math.abs(l - r) * 1000 <= Math.min(l, r);
        }

        function requestTrim(entry) {
            if (!entry || !entry.path)
                return;
            var dims = entryDims(entry);
            if (!dims.width || !dims.height)
                return;
            AppState.openTrim({
                "kind": "wallhaven",
                "url": entry.path,
                "cropKey": entry.path,
                "image": entry.thumbs?.large ?? entry.thumbs?.original ?? entry.path ?? "",
                "name": entry.id ?? "",
                "width": dims.width,
                "height": dims.height,
                "targetWidth": modelData.width,
                "targetHeight": modelData.height,
                "screen": modelData.name
            });
        }

        function download(entry, mode) {
            if (downloadProcess.running || !entry || !entry.path)
                return;
            var crop = "";
            if (mode === "apply") {
                crop = AppState.cropFor(entry.path);
                if (crop === "") {
                    var dims = entryDims(entry);
                    if (dims.width > 0 && dims.height > 0 && !aspectMatches(dims.width, dims.height, modelData.width, modelData.height)) {
                        requestTrim(entry);
                        return;
                    }
                }
            }
            downloadingId = entry.id;
            status = (mode === "apply" ? "Downloading + setting " : "Downloading ") + entry.id + "…";
            downloadProcess.entryId = entry.id;
            downloadProcess.mode = mode;
            downloadProcess.command = ["wallhaven-get", entry.path, mode, modelData.width + "x" + modelData.height, crop];
            downloadProcess.running = true;
        }

        Shortcut {
            sequence: "Escape"
            onActivated: {
                if (wallhavenWindow.keyPanelOpen) {
                    wallhavenWindow.keyPanelOpen = false;
                    keyPanel.clear();
                } else if (wallhavenWindow.openFilter !== "") {
                    wallhavenWindow.openFilter = "";
                } else {
                    AppState.wallhavenOpen = false;
                }
            }
        }

        Process {
            id: keyProbe

            command: [
                "sh",
                "-c",
                "f=\"$1\"; if [ -r \"$f\" ]; then tr -cd 'A-Za-z0-9' < \"$f\"; fi",
                "sh",
                wallhavenWindow.keyPath
            ]
            running: false

            stdout: StdioCollector {
                onStreamFinished: {
                    var k = text.trim();
                    if (k !== wallhavenWindow.apiKey) {
                        wallhavenWindow.apiKey = k;
                        if (wallhavenWindow.visible && wallhavenWindow.nsfwSelected)
                            wallhavenWindow.runSearch(1);
                    }
                }
            }
        }

        Process {
            id: keySave

            property string pendingKey: ""
            running: false
            stdinEnabled: true
            command: [
                "sh",
                "-c",
                "set -eu; IFS= read -r key; umask 077; mkdir -p \"$(dirname \"$1\")\"; tmp=\"$1.tmp\"; printf '%s\\n' \"$key\" > \"$tmp\"; mv -f \"$tmp\" \"$1\"",
                "sh",
                wallhavenWindow.keyPath
            ]

            onStarted: keySave.write(keySave.pendingKey + "\n")
            onExited: (exitCode, exitStatus) => {
                if (exitCode === 0) {
                    wallhavenWindow.apiKey = keySave.pendingKey;
                    keyPanel.clear();
                    wallhavenWindow.keyStatus = "Saved — NSFW unlocked";
                    if (wallhavenWindow.visible && wallhavenWindow.nsfwSelected)
                        wallhavenWindow.runSearch(1);
                } else {
                    wallhavenWindow.keyStatus = "Could not save API key";
                }
                keySave.pendingKey = "";
            }
        }

        Process {
            id: keyDelete

            command: ["rm", "-f", wallhavenWindow.keyPath]
            running: false

            onExited: (exitCode, exitStatus) => {
                if (exitCode === 0) {
                    wallhavenWindow.apiKey = "";
                    keyPanel.clear();
                    wallhavenWindow.keyStatus = "Removed — NSFW locked";
                    if (wallhavenWindow.visible && wallhavenWindow.nsfwSelected)
                        wallhavenWindow.runSearch(1);
                } else {
                    wallhavenWindow.keyStatus = "Could not remove API key";
                }
            }
        }

        Process {
            id: searchProc

            property string response: ""
            running: false

            stdout: StdioCollector {
                onStreamFinished: wallhavenWindow.handleResponse(text)
            }

            onExited: (exitCode, exitStatus) => {
                if (exitCode !== 0) {
                    if (wallhavenWindow.status === "Searching…")
                        wallhavenWindow.status = "Search failed";
                    wallhavenWindow.loading = false;
                }
                if (wallhavenWindow.pendingPage > 0) {
                    var page = wallhavenWindow.pendingPage;
                    wallhavenWindow.pendingPage = 0;
                    wallhavenWindow.runSearch(page);
                }
            }
        }

        Process {
            id: downloadProcess

            property string entryId: ""
            property string mode: "apply"
            running: false

            stdout: StdioCollector { }
            stderr: StdioCollector { }

            onExited: (exitCode, exitStatus) => {
                if (exitCode === 0)
                    wallhavenWindow.status = (downloadProcess.mode === "apply" ? "Applied " : "Saved ") + downloadProcess.entryId;
                else
                    wallhavenWindow.status = "Download failed";
                wallhavenWindow.downloadingId = "";
            }
        }

        Rectangle {
            id: wallhavenBox

            anchors.fill: parent
            radius: 10
            color: Theme.colBg
            border.width: 0
            implicitHeight: wallhavenColumn.implicitHeight + 20

            ColumnLayout {
                id: wallhavenColumn

                anchors {
                    fill: parent
                    margins: 10
                }

                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: "Wallhaven"
                        color: Theme.col14
                        font.pixelSize: Theme.fontSize + 1
                        font.family: Theme.fontFamily
                        font.bold: true
                    }

                    Text {
                        Layout.fillWidth: true
                        text: wallhavenWindow.status
                        color: Theme.col1
                        font.pixelSize: Theme.fontSize - 1
                        font.family: Theme.fontFamily
                        elide: Text.ElideRight
                    }

                    CommandCenterButton {
                        glyph: "󰌋"
                        active: wallhavenWindow.hasApiKey
                        name: wallhavenWindow.hasApiKey ? "Wallhaven API key set (NSFW unlocked)" : "Add Wallhaven API key for NSFW"
                        onActivate: () => wallhavenWindow.toggleKeyPanel()
                    }

                    CommandCenterButton {
                        glyph: "‹"
                        name: "Previous page"
                        visible: wallhavenWindow.currentPage > 1
                        onActivate: () => wallhavenWindow.runSearch(wallhavenWindow.currentPage - 1)
                    }

                    Text {
                        text: wallhavenWindow.currentPage + " / " + wallhavenWindow.lastPage
                        color: Theme.col5
                        font.pixelSize: Theme.fontSize - 1
                        font.family: Theme.fontFamily
                    }

                    CommandCenterButton {
                        glyph: "›"
                        name: "Next page"
                        visible: wallhavenWindow.currentPage < wallhavenWindow.lastPage
                        onActivate: () => wallhavenWindow.runSearch(wallhavenWindow.currentPage + 1)
                    }

                    CommandCenterButton {
                        glyph: "󰅖"
                        name: "Close"
                        onActivate: () => AppState.wallhavenOpen = false
                    }

                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    SearchField {
                        id: queryField

                        Layout.fillWidth: true
                        placeholderText: "Search wallhaven…"
                        onAccepted: wallhavenWindow.runSearch(1)
                        Keys.onEscapePressed: AppState.wallhavenOpen = false
                    }

                    CommandCenterButton {
                        glyph: "󰍉"
                        name: "Search"
                        onActivate: () => wallhavenWindow.runSearch(1)
                    }

                }

                ApiKeyPanel {
                    id: keyPanel

                    Layout.fillWidth: true
                    visible: wallhavenWindow.keyPanelOpen
                    hasApiKey: wallhavenWindow.hasApiKey
                    keyPathDisplay: wallhavenWindow.keyPathDisplay
                    status: wallhavenWindow.keyStatus
                    onSaveRequested: (key) => wallhavenWindow.saveKey(key)
                    onRemoveRequested: () => wallhavenWindow.removeKey()
                    onCloseRequested: () => {
                        wallhavenWindow.keyPanelOpen = false;
                        wallhavenWindow.keyStatus = "";
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    MenuFilter {
                        label: "Type"
                        summary: wallhavenWindow.categorySummary
                        open: wallhavenWindow.openFilter === "categories"
                        onToggled: wallhavenWindow.openFilter = wallhavenWindow.openFilter === "categories" ? "" : "categories"
                    }

                    MenuFilter {
                        label: "Purity"
                        summary: wallhavenWindow.puritySummary
                        open: wallhavenWindow.openFilter === "purity"
                        onToggled: wallhavenWindow.openFilter = wallhavenWindow.openFilter === "purity" ? "" : "purity"
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    MenuFilter {
                        label: "Resolution"
                        summary: wallhavenWindow.resolutionSummary
                        open: wallhavenWindow.openFilter === "resolution"
                        onToggled: wallhavenWindow.openFilter = wallhavenWindow.openFilter === "resolution" ? "" : "resolution"
                    }

                    MenuFilter {
                        label: "Ratio"
                        summary: wallhavenWindow.ratioSummary
                        open: wallhavenWindow.openFilter === "ratio"
                        onToggled: wallhavenWindow.openFilter = wallhavenWindow.openFilter === "ratio" ? "" : "ratio"
                    }

                    MenuFilter {
                        label: "Sort"
                        summary: wallhavenWindow.sortSummary
                        open: wallhavenWindow.openFilter === "sort"
                        onToggled: wallhavenWindow.openFilter = wallhavenWindow.openFilter === "sort" ? "" : "sort"
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                }

                Rectangle {
                    Layout.fillWidth: true
                    visible: wallhavenWindow.openFilter !== ""
                    implicitHeight: visible ? filterMenuRow.implicitHeight + 14 : 0
                    radius: 6
                    color: Qt.alpha(Theme.col1, 0.10)

                    RowLayout {
                        id: filterMenuRow

                        anchors {
                            left: parent.left
                            right: parent.right
                            verticalCenter: parent.verticalCenter
                            leftMargin: 7
                            rightMargin: 7
                        }

                        spacing: 6

                        Text {
                            text: wallhavenWindow.filterTitle
                            color: Theme.col3
                            font.pixelSize: Theme.fontSize - 1
                            font.family: Theme.fontFamily
                        }

                        FilterChip {
                            visible: wallhavenWindow.openFilter === "categories"
                            label: "General"
                            selected: wallhavenWindow.categoryGeneral
                            onToggled: wallhavenWindow.toggleCategory("general")
                        }

                        FilterChip {
                            visible: wallhavenWindow.openFilter === "categories"
                            label: "Anime"
                            selected: wallhavenWindow.categoryAnime
                            onToggled: wallhavenWindow.toggleCategory("anime")
                        }

                        FilterChip {
                            visible: wallhavenWindow.openFilter === "categories"
                            label: "People"
                            selected: wallhavenWindow.categoryPeople
                            onToggled: wallhavenWindow.toggleCategory("people")
                        }

                        FilterChip {
                            visible: wallhavenWindow.openFilter === "purity"
                            label: "SFW"
                            selected: wallhavenWindow.puritySfw
                            onToggled: wallhavenWindow.togglePurity("sfw")
                        }

                        FilterChip {
                            visible: wallhavenWindow.openFilter === "purity"
                            label: "Sketchy"
                            selected: wallhavenWindow.puritySketchy
                            onToggled: wallhavenWindow.togglePurity("sketchy")
                        }

                        FilterChip {
                            visible: wallhavenWindow.openFilter === "purity"
                            label: "NSFW"
                            selected: wallhavenWindow.purityNsfw
                            onToggled: wallhavenWindow.togglePurity("nsfw")
                        }

                        Repeater {
                            model: wallhavenWindow.activeChoices

                            FilterChip {
                                label: modelData.label
                                selected: wallhavenWindow.activeChoice === modelData.value
                                onToggled: wallhavenWindow.chooseOption(wallhavenWindow.openFilter, modelData.value)
                            }

                        }

                        Item {
                            Layout.fillWidth: true
                        }

                        CommandCenterButton {
                            glyph: "󰅖"
                            name: "Close filter menu"
                            onActivate: wallhavenWindow.openFilter = ""
                        }

                    }

                }

                Flickable {
                    id: resultsFlick

                    Layout.fillWidth: true
                    Layout.preferredHeight: wallhavenWindow.results.length === 0 ? 100 : Math.min(resultsGrid.implicitHeight, Math.max(160, (wallhavenWindow.modelData?.height ?? 1080) * 0.62))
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
                            model: wallhavenWindow.results

                            WallpaperCard {
                                entry: modelData
                                working: wallhavenWindow.downloadingId === modelData.id
                                width: (resultsGrid.width - resultsGrid.spacing * (resultsGrid.columns - 1)) / resultsGrid.columns
                                onApplyRequested: wallhavenWindow.download(modelData, "apply")
                                onDownloadRequested: wallhavenWindow.download(modelData, "download")
                                onTrimRequested: wallhavenWindow.requestTrim(modelData)
                            }

                        }

                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top
                        anchors.topMargin: 30
                        visible: wallhavenWindow.results.length === 0
                        text: wallhavenWindow.loading ? "Searching…" : (wallhavenWindow.needsKey ? "NSFW requires a Wallhaven API key — click the key button above to add one" : (wallhavenWindow.status === "Searching…" ? "" : "No results"))
                        color: Theme.col3
                        font.pixelSize: Theme.fontSize
                        font.family: Theme.fontFamily
                    }

                }

            }

        }

    }

}
