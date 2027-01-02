import QtQuick
import QtQuick.Layouts
import "../../core"
import "../../ui/command-center"
import "../../ui/controls"

Rectangle {
    id: panel

    property bool hasApiKey: false
    property string keyPathDisplay: ""
    property string status: ""

    signal saveRequested(string key)
    signal removeRequested()
    signal closeRequested()

    implicitHeight: keyColumn.implicitHeight + 16
    radius: 6
    color: Qt.alpha(Theme.col1, 0.10)

    function focusField() {
        Qt.callLater(() => keyField.forceActiveFocus());
    }

    function clear() {
        keyField.text = "";
    }

    ColumnLayout {
        id: keyColumn

        anchors {
            fill: parent
            margins: 8
        }

        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            SearchField {
                id: keyField

                Layout.fillWidth: true
                placeholderText: panel.hasApiKey ? "Paste replacement API key…" : "Paste Wallhaven API key…"
                echoMode: TextInput.Password
                onAccepted: panel.saveRequested(keyField.text)
            }

            CommandCenterButton {
                glyph: "󰄬"
                name: "Save API key"
                onActivate: () => panel.saveRequested(keyField.text)
            }

            CommandCenterButton {
                glyph: "󰆴"
                name: "Remove API key"
                visible: panel.hasApiKey
                onActivate: () => panel.removeRequested()
            }

            CommandCenterButton {
                glyph: "󰅖"
                name: "Close key panel"
                onActivate: () => {
                    panel.clear();
                    panel.closeRequested();
                }
            }

        }

        Text {
            Layout.fillWidth: true
            text: panel.status !== "" ? panel.status : (panel.hasApiKey ? "API key saved in " + panel.keyPathDisplay + " — NSFW unlocked" : "No API key — NSFW locked. Key file: " + panel.keyPathDisplay)
            color: Theme.col3
            font.pixelSize: Theme.fontSize - 1
            font.family: Theme.fontFamily
            wrapMode: Text.Wrap
        }

    }

}
