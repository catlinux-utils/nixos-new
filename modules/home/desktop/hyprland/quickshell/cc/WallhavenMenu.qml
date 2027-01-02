import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import ".."
import "../ui"

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: whWindow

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
        property bool catGeneral: true
        property bool catAnime: true
        property bool catPeople: true
        property string apiKey: ""
        property bool keyPanelOpen: false
        property string keyStatus: ""
        property bool needsKey: false
        readonly property bool hasApiKey: apiKey !== ""
        readonly property string keyPath: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/wallhaven/api-key"
        readonly property string keyPathDisplay: keyPath.replace(Quickshell.env("HOME"), "~")
        readonly property int lastPage: meta && meta.last_page ? meta.last_page : 1
        readonly property var purityOptions: [
            {
                "label": "SFW",
                "value": "100"
            },
            {
                "label": "SFW+Sketchy",
                "value": "110"
            },
            {
                "label": "All (NSFW)",
                "value": "111"
            }
        ]

        screen: modelData
        visible: AppState.wallhavenOpen && AppState.wallhavenScreen === modelData.name
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        implicitWidth: 760
        implicitHeight: whBox.implicitHeight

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
                    if (whWindow.visible)
                        queryField.forceActiveFocus();
                });
            } else {
                keyPanelOpen = false;
                keyField.text = "";
                keyStatus = "";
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
                Qt.callLater(() => keyField.forceActiveFocus());
            else
                keyField.text = "";
        }

        function sanitizeKey(s) {
            return s.replace(/[^A-Za-z0-9]/g, "");
        }

        function saveKey() {
            var k = sanitizeKey(keyField.text);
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

        function apiUrl(page) {
            var params = [];
            var q = queryField.text.trim();
            if (q !== "")
                params.push("q=" + encodeURIComponent(q));
            var cats = (catGeneral ? "1" : "0") + (catAnime ? "1" : "0") + (catPeople ? "1" : "0");
            params.push("categories=" + cats);
            params.push("purity=" + purityFilter.current.value);
            var minRes = resFilter.current.value;
            if (minRes !== "")
                params.push("atleast=" + minRes);
            var ratio = ratioFilter.current.value;
            if (ratio !== "")
                params.push("ratios=" + ratio);
            var sort = sortFilter.current.value;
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
            if (purityFilter.current.value === "111" && !hasApiKey) {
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
            if (purityFilter.current.value === "111" && apiKey !== "")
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
            var count = (catGeneral ? 1 : 0) + (catAnime ? 1 : 0) + (catPeople ? 1 : 0);
            if (which === "general") {
                if (catGeneral && count === 1)
                    return;
                catGeneral = !catGeneral;
            } else if (which === "anime") {
                if (catAnime && count === 1)
                    return;
                catAnime = !catAnime;
            } else {
                if (catPeople && count === 1)
                    return;
                catPeople = !catPeople;
            }
            runSearch(1);
        }

        function download(entry, mode) {
            if (dlProc.running || !entry || !entry.path)
                return;
            downloadingId = entry.id;
            status = (mode === "apply" ? "Downloading + setting " : "Downloading ") + entry.id + "…";
            dlProc.entryId = entry.id;
            dlProc.mode = mode;
            dlProc.command = ["wallhaven-get", entry.path, mode];
            dlProc.running = true;
        }

        Shortcut {
            sequence: "Escape"
            onActivated: {
                if (whWindow.keyPanelOpen) {
                    whWindow.keyPanelOpen = false;
                    keyField.text = "";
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
                whWindow.keyPath
            ]
            running: false

            stdout: StdioCollector {
                onStreamFinished: {
                    var k = text.trim();
                    if (k !== whWindow.apiKey) {
                        whWindow.apiKey = k;
                        if (whWindow.visible && purityFilter.current.value === "111")
                            whWindow.runSearch(1);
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
                whWindow.keyPath
            ]

            onStarted: keySave.write(keySave.pendingKey + "\n")
            onExited: (exitCode, exitStatus) => {
                if (exitCode === 0) {
                    whWindow.apiKey = keySave.pendingKey;
                    keyField.text = "";
                    whWindow.keyStatus = "Saved — NSFW unlocked";
                    if (whWindow.visible && purityFilter.current.value === "111")
                        whWindow.runSearch(1);
                } else {
                    whWindow.keyStatus = "Could not save API key";
                }
                keySave.pendingKey = "";
            }
        }

        Process {
            id: keyDelete

            command: ["rm", "-f", whWindow.keyPath]
            running: false

            onExited: (exitCode, exitStatus) => {
                if (exitCode === 0) {
                    whWindow.apiKey = "";
                    keyField.text = "";
                    whWindow.keyStatus = "Removed — NSFW locked";
                    if (whWindow.visible && purityFilter.current.value === "111")
                        whWindow.runSearch(1);
                } else {
                    whWindow.keyStatus = "Could not remove API key";
                }
            }
        }

        Process {
            id: searchProc

            property string response: ""
            running: false

            stdout: StdioCollector {
                onStreamFinished: whWindow.handleResponse(text)
            }

            onExited: (exitCode, exitStatus) => {
                if (exitCode !== 0) {
                    if (whWindow.status === "Searching…")
                        whWindow.status = "Search failed";
                    whWindow.loading = false;
                }
                if (whWindow.pendingPage > 0) {
                    var page = whWindow.pendingPage;
                    whWindow.pendingPage = 0;
                    whWindow.runSearch(page);
                }
            }
        }

        Process {
            id: dlProc

            property string entryId: ""
            property string mode: "apply"
            running: false

            stdout: StdioCollector { }
            stderr: StdioCollector { }

            onExited: (exitCode, exitStatus) => {
                if (exitCode === 0)
                    whWindow.status = (dlProc.mode === "apply" ? "Applied " : "Saved ") + dlProc.entryId;
                else
                    whWindow.status = "Download failed";
                whWindow.downloadingId = "";
            }
        }

        Rectangle {
            id: whBox

            anchors.fill: parent
            radius: 10
            color: Theme.colBg
            border.width: 0
            implicitHeight: whCol.implicitHeight + 20

            ColumnLayout {
                id: whCol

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
                        text: whWindow.status
                        color: Theme.col1
                        font.pixelSize: Theme.fontSize - 1
                        font.family: Theme.fontFamily
                        elide: Text.ElideRight
                    }

                    CcButton {
                        glyph: "󰌋"
                        active: whWindow.hasApiKey
                        name: whWindow.hasApiKey ? "Wallhaven API key set (NSFW unlocked)" : "Add Wallhaven API key for NSFW"
                        onActivate: () => whWindow.toggleKeyPanel()
                    }

                    CcButton {
                        glyph: "‹"
                        name: "Previous page"
                        visible: whWindow.currentPage > 1
                        onActivate: () => whWindow.runSearch(whWindow.currentPage - 1)
                    }

                    Text {
                        text: whWindow.currentPage + " / " + whWindow.lastPage
                        color: Theme.col5
                        font.pixelSize: Theme.fontSize - 1
                        font.family: Theme.fontFamily
                    }

                    CcButton {
                        glyph: "›"
                        name: "Next page"
                        visible: whWindow.currentPage < whWindow.lastPage
                        onActivate: () => whWindow.runSearch(whWindow.currentPage + 1)
                    }

                    CcButton {
                        glyph: "󰅖"
                        name: "Close"
                        onActivate: () => AppState.wallhavenOpen = false
                    }

                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    TextField {
                        id: queryField

                        Layout.fillWidth: true
                        implicitHeight: 26
                        leftPadding: 8
                        rightPadding: 8
                        topPadding: 0
                        bottomPadding: 0
                        verticalAlignment: TextInput.AlignVCenter
                        placeholderText: "Search wallhaven…"
                        placeholderTextColor: Theme.col3
                        color: Theme.col14
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                        selectionColor: Qt.alpha(Theme.col14, 0.35)
                        selectedTextColor: Theme.col14
                        selectByMouse: true

                        background: Rectangle {
                            radius: 5
                            color: Qt.alpha(Theme.col1, 0.12)
                            border.width: queryField.activeFocus ? 1 : 0
                            border.color: Theme.col14
                        }

                        onAccepted: whWindow.runSearch(1)
                        Keys.onEscapePressed: AppState.wallhavenOpen = false
                    }

                    CcButton {
                        glyph: "󰍉"
                        name: "Search"
                        onActivate: () => whWindow.runSearch(1)
                    }

                }

                Rectangle {
                    Layout.fillWidth: true
                    visible: whWindow.keyPanelOpen
                    implicitHeight: keyCol.implicitHeight + 16
                    radius: 6
                    color: Qt.alpha(Theme.col1, 0.10)

                    ColumnLayout {
                        id: keyCol

                        anchors {
                            fill: parent
                            margins: 8
                        }

                        spacing: 6

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            TextField {
                                id: keyField

                                Layout.fillWidth: true
                                implicitHeight: 26
                                leftPadding: 8
                                rightPadding: 8
                                topPadding: 0
                                bottomPadding: 0
                                verticalAlignment: TextInput.AlignVCenter
                                placeholderText: whWindow.hasApiKey ? "Paste replacement API key…" : "Paste Wallhaven API key…"
                                placeholderTextColor: Theme.col3
                                color: Theme.col14
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize
                                selectionColor: Qt.alpha(Theme.col14, 0.35)
                                selectedTextColor: Theme.col14
                                selectByMouse: true
                                echoMode: TextInput.Password

                                background: Rectangle {
                                    radius: 5
                                    color: Qt.alpha(Theme.col1, 0.12)
                                    border.width: keyField.activeFocus ? 1 : 0
                                    border.color: Theme.col14
                                }

                                onAccepted: whWindow.saveKey()
                            }

                            CcButton {
                                glyph: "󰄬"
                                name: "Save API key"
                                onActivate: () => whWindow.saveKey()
                            }

                            CcButton {
                                glyph: "󰆴"
                                name: "Remove API key"
                                visible: whWindow.hasApiKey
                                onActivate: () => whWindow.removeKey()
                            }

                            CcButton {
                                glyph: "󰅖"
                                name: "Close key panel"
                                onActivate: () => {
                                    whWindow.keyPanelOpen = false;
                                    keyField.text = "";
                                    whWindow.keyStatus = "";
                                }
                            }

                        }

                        Text {
                            Layout.fillWidth: true
                            text: whWindow.keyStatus !== "" ? whWindow.keyStatus : (whWindow.hasApiKey ? "API key saved in " + whWindow.keyPathDisplay + " — NSFW unlocked" : "No API key — NSFW locked. Key file: " + whWindow.keyPathDisplay)
                            color: Theme.col3
                            font.pixelSize: Theme.fontSize - 1
                            font.family: Theme.fontFamily
                            wrapMode: Text.Wrap
                        }

                    }

                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: "Type"
                        color: Theme.col3
                        font.pixelSize: Theme.fontSize - 1
                        font.family: Theme.fontFamily
                    }

                    FilterChip {
                        label: "General"
                        selected: whWindow.catGeneral
                        onToggled: whWindow.toggleCategory("general")
                    }

                    FilterChip {
                        label: "Anime"
                        selected: whWindow.catAnime
                        onToggled: whWindow.toggleCategory("anime")
                    }

                    FilterChip {
                        label: "People"
                        selected: whWindow.catPeople
                        onToggled: whWindow.toggleCategory("people")
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    CycleFilter {
                        id: purityFilter

                        label: "Purity"
                        options: whWindow.purityOptions
                        onChanged: whWindow.runSearch(1)
                    }

                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    CycleFilter {
                        id: resFilter

                        label: "Min"
                        index: 3
                        options: [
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
                        onChanged: whWindow.runSearch(1)
                    }

                    CycleFilter {
                        id: ratioFilter

                        label: "Ratio"
                        index: 1
                        options: [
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
                        onChanged: whWindow.runSearch(1)
                    }

                    CycleFilter {
                        id: sortFilter

                        label: "Sort"
                        options: [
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
                        onChanged: whWindow.runSearch(1)
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                }

                Flickable {
                    id: whFlick

                    Layout.fillWidth: true
                    Layout.preferredHeight: whWindow.results.length === 0 ? 100 : Math.min(resultsGrid.implicitHeight, Math.max(160, (whWindow.modelData?.height ?? 1080) * 0.62))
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

                        width: whFlick.width - 8
                        columns: 3
                        spacing: 8

                        Repeater {
                            model: whWindow.results

                            Rectangle {
                                id: card

                                property var entry: modelData
                                readonly property bool working: whWindow.downloadingId === entry.id

                                width: (resultsGrid.width - resultsGrid.spacing * (resultsGrid.columns - 1)) / resultsGrid.columns
                                height: cardCol.implicitHeight + 8
                                radius: 6
                                color: cardHover.hovered ? Qt.alpha(Theme.col14, 0.16) : Qt.alpha(Theme.col1, 0.10)
                                clip: true

                                HoverHandler {
                                    id: cardHover
                                }

                                ColumnLayout {
                                    id: cardCol

                                    anchors {
                                        left: parent.left
                                        right: parent.right
                                        top: parent.top
                                        margins: 4
                                    }

                                    spacing: 4

                                    Item {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: Math.round((card.width - 8) * 9 / 16)
                                        clip: true

                                        Rectangle {
                                            anchors.fill: parent
                                            radius: 4
                                            color: Theme.col0

                                            Image {
                                                id: thumb

                                                anchors.fill: parent
                                                source: card.entry.thumbs?.large ?? ""
                                                fillMode: Image.PreserveAspectCrop
                                                asynchronous: true
                                                cache: true
                                            }

                                            Text {
                                                anchors.centerIn: parent
                                                visible: thumb.status !== Image.Ready
                                                text: thumb.status === Image.Error ? "󰋩" : "…"
                                                color: Theme.col3
                                                font.family: Theme.iconFont
                                                font.pixelSize: 22
                                            }

                                        }

                                        Rectangle {
                                            anchors.fill: parent
                                            radius: 4
                                            color: Qt.alpha(Theme.colBg, 0.65)
                                            visible: thumbMa.containsMouse

                                            Text {
                                                anchors.centerIn: parent
                                                text: card.working ? "Working…" : "Set wallpaper"
                                                color: Theme.col14
                                                font.pixelSize: Theme.fontSize - 1
                                                font.family: Theme.fontFamily
                                                font.bold: true
                                            }

                                        }

                                        MouseArea {
                                            id: thumbMa

                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: whWindow.download(card.entry, "apply")
                                        }

                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 4

                                        Text {
                                            Layout.fillWidth: true
                                            text: card.entry.resolution ?? ""
                                            color: Theme.col5
                                            font.pixelSize: Theme.fontSize - 2
                                            font.family: Theme.fontFamily
                                            elide: Text.ElideRight
                                        }

                                        Text {
                                            text: card.entry.file_size ? (card.entry.file_size / 1048576).toFixed(1) + " MB" : ""
                                            color: Theme.col3
                                            font.pixelSize: Theme.fontSize - 2
                                            font.family: Theme.fontFamily
                                        }

                                        Rectangle {
                                            width: 20
                                            height: 20
                                            radius: 4
                                            color: dlMa.containsMouse ? Qt.alpha(Theme.col14, 0.25) : "transparent"

                                            Text {
                                                anchors.centerIn: parent
                                                text: "󰇚"
                                                color: Theme.col11
                                                font.family: Theme.iconFont
                                                font.pixelSize: 12
                                            }

                                            MouseArea {
                                                id: dlMa

                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: whWindow.download(card.entry, "download")
                                            }

                                            ToolTip {
                                                visible: dlMa.containsMouse
                                                delay: 400
                                                text: "Download only"
                                            }

                                        }

                                    }

                                }

                            }

                        }

                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top
                        anchors.topMargin: 30
                        visible: whWindow.results.length === 0
                        text: whWindow.loading ? "Searching…" : (whWindow.needsKey ? "NSFW requires a Wallhaven API key — click the key button above to add one" : (whWindow.status === "Searching…" ? "" : "No results"))
                        color: Theme.col3
                        font.pixelSize: Theme.fontSize
                        font.family: Theme.fontFamily
                    }

                }

            }

        }

    }

}
