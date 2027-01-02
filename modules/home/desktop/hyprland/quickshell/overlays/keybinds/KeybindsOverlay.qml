import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../core"
import "../../ui/command-center"
import "../../ui/controls"

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: bindsWindow

        property var modelData
        property string activeCategory: "All"
        readonly property var categoryOrder: [
            "Applications",
            "Windows",
            "Focus & move",
            "Workspaces",
            "System",
            "Media & devices",
            "Other"
        ]
        readonly property var categoryFilters: buildCategoryFilters(AppState.binds)
        readonly property var sections: buildSections(AppState.binds, activeCategory, searchField.text)
        readonly property int shownCount: {
            var n = 0;
            for (var i = 0; i < sections.length; i++)
                n += sections[i].items.length;
            return n;
        }

        screen: modelData
        visible: AppState.bindsOpen && AppState.bindsScreen === modelData
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        implicitWidth: Math.min(1120, Math.max(720, Math.round((modelData?.width ?? 1280) * 0.62)))
        implicitHeight: bindsBox.implicitHeight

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
        WlrLayershell.namespace: "quickshell:keybinds"

        onVisibleChanged: {
            if (visible) {
                Qt.callLater(() => {
                    if (bindsWindow.visible)
                        searchField.forceActiveFocus();
                });
            } else {
                searchField.text = "";
                activeCategory = "All";
            }
        }

        function buildCategoryFilters(binds) {
            var counts = {};
            for (var i = 0; i < binds.length; i++) {
                var cat = binds[i].category || "Other";
                counts[cat] = (counts[cat] || 0) + 1;
            }
            var out = [ {
                "name": "All",
                "count": binds.length
            } ];
            for (var j = 0; j < categoryOrder.length; j++) {
                var name = categoryOrder[j];
                if (counts[name])
                    out.push({
                        "name": name,
                        "count": counts[name]
                    });
            }
            return out;
        }

        function buildSections(binds, category, query) {
            var q = (query || "").trim().toLowerCase();
            var grouped = {};
            for (var i = 0; i < binds.length; i++) {
                var entry = binds[i];
                var cat = entry.category || "Other";
                if (category !== "All" && cat !== category)
                    continue;
                if (q !== "") {
                    var hay = ((entry.action || "") + " " + (entry.detail || "") + " " + (entry.combo || "") + " " + (entry.flags || "")).toLowerCase();
                    if (hay.indexOf(q) === -1)
                        continue;
                }
                if (!grouped[cat])
                    grouped[cat] = [];
                grouped[cat].push(entry);
            }
            var out = [];
            for (var j = 0; j < categoryOrder.length; j++) {
                var name = categoryOrder[j];
                if (grouped[name] && grouped[name].length > 0)
                    out.push({
                        "name": name,
                        "items": grouped[name]
                    });
            }
            return out;
        }

        Shortcut {
            sequence: "Escape"
            onActivated: {
                if (searchField.text !== "")
                    searchField.text = "";
                else
                    AppState.bindsOpen = false;
            }
        }

        Rectangle {
            id: bindsBox

            anchors.fill: parent
            radius: 10
            color: Theme.colBg
            border.width: 0
            implicitHeight: bindsCol.implicitHeight + 20

            ColumnLayout {
                id: bindsCol

                anchors {
                    fill: parent
                    margins: 10
                }

                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: "Keybinds"
                        color: Theme.col14
                        font.pixelSize: Theme.fontSize + 1
                        font.family: Theme.fontFamily
                        font.bold: true
                    }

                    Text {
                        text: bindsWindow.shownCount === AppState.binds.length ? AppState.binds.length + " shortcuts" : bindsWindow.shownCount + " / " + AppState.binds.length + " shortcuts"
                        color: Theme.col1
                        font.pixelSize: Theme.fontSize - 1
                        font.family: Theme.fontFamily
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    SearchField {
                        id: searchField

                        Layout.preferredWidth: 240
                        placeholderText: "Search shortcuts…"
                    }

                    CommandCenterButton {
                        glyph: "󰅖"
                        name: "Close"
                        onActivate: () => AppState.bindsOpen = false
                    }

                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Repeater {
                        model: bindsWindow.categoryFilters

                        FilterChip {
                            label: modelData.name + " " + modelData.count
                            selected: bindsWindow.activeCategory === modelData.name
                            onToggled: bindsWindow.activeCategory = modelData.name
                        }

                    }

                    Item {
                        Layout.fillWidth: true
                    }

                }

                Flickable {
                    id: bindsFlick

                    visible: bindsWindow.sections.length > 0
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.min(bindsColumn.implicitHeight, Math.max(160, (bindsWindow.modelData?.height ?? 1080) * 0.68))
                    contentWidth: width
                    contentHeight: bindsColumn.implicitHeight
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

                    Column {
                        id: bindsColumn

                        width: bindsFlick.width - 8
                        spacing: 10

                        Repeater {
                            model: bindsWindow.sections

                            BindSection {
                                section: modelData
                            }

                        }

                    }

                }

                Text {
                    visible: bindsWindow.sections.length === 0
                    Layout.fillWidth: true
                    Layout.topMargin: 20
                    Layout.bottomMargin: 20
                    horizontalAlignment: Text.AlignHCenter
                    text: "No shortcuts match"
                    color: Theme.col3
                    font.pixelSize: Theme.fontSize
                    font.family: Theme.fontFamily
                }

            }

        }

    }

}
