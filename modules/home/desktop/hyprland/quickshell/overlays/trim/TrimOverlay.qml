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
        id: trimWindow

        property var modelData
        property var request: AppState.trimRequest
        property string status: ""
        property bool applying: false
        property real selX: 0
        property real selY: 0
        property real selW: 0
        property real selH: 0
        property real dragStartSX: 0
        property real dragStartSY: 0
        property real dragStartSelX: 0
        property real dragStartSelY: 0
        property string resizeCorner: ""
        property real resizeStartSX: 0
        property real resizeStartSY: 0
        property real resizeStartX: 0
        property real resizeStartY: 0
        property real resizeStartW: 0
        property real resizeStartH: 0
        readonly property real imgW: Number(request?.width ?? 0)
        readonly property real imgH: Number(request?.height ?? 0)
        readonly property real targetW: Number(request?.targetWidth ?? modelData?.width ?? 1920)
        readonly property real targetH: Number(request?.targetHeight ?? modelData?.height ?? 1080)
        readonly property real dispScale: imgW > 0 && imgH > 0 && stage.width > 0 && stage.height > 0 ? Math.min(stage.width / imgW, stage.height / imgH) : 1
        readonly property real dispW: imgW * dispScale
        readonly property real dispH: imgH * dispScale
        readonly property real previewScale: Math.min(1, 1600 / Math.max(1, dispW), 900 / Math.max(1, dispH))
        readonly property real imageX: (stage.width - dispW) / 2
        readonly property real imageY: (stage.height - dispH) / 2
        readonly property real selScreenX: imageX + selX
        readonly property real selScreenY: imageY + selY
        readonly property real selScreenW: selW
        readonly property real selScreenH: selH

        screen: modelData
        visible: AppState.trimOpen && AppState.trimScreen === modelData.name
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        implicitWidth: modelData?.width ?? 1920
        implicitHeight: modelData?.height ?? 1080

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        WlrLayershell.namespace: "quickshell:trim"

        onVisibleChanged: {
            if (visible) {
                status = "";
                applying = false;
                Qt.callLater(() => {
                    if (trimWindow.visible)
                        trimWindow.resetSelection();
                });
            } else {
                status = "";
                applying = false;
            }
        }

        function clamp(v, lo, hi) {
            return Math.max(lo, Math.min(hi, v));
        }

        function resetSelection() {
            if (imgW <= 0 || imgH <= 0 || dispW <= 0 || dispH <= 0 || targetW <= 0 || targetH <= 0)
                return;
            var key = request?.cropKey ?? (request?.kind === "wallhaven" ? request?.url : request?.path) ?? "";
            var saved = AppState.cropFor(key);
            var m = /^(\d+)x(\d+)\+(\d+)\+(\d+)$/.exec(saved || "");
            if (m) {
                var cw = parseInt(m[1], 10);
                var ch = parseInt(m[2], 10);
                var cx = parseInt(m[3], 10);
                var cy = parseInt(m[4], 10);
                if (cw > 0 && ch > 0 && cx >= 0 && cy >= 0 && cx + cw <= imgW && cy + ch <= imgH) {
                    selX = cx / imgW * dispW;
                    selY = cy / imgH * dispH;
                    selW = cw / imgW * dispW;
                    selH = ch / imgH * dispH;
                    return;
                }
            }
            var aspect = targetW / targetH;
            var w = dispW;
            var h = w / aspect;
            if (h > dispH) {
                h = dispH;
                w = h * aspect;
            }
            selW = Math.max(1, Math.min(dispW, w));
            selH = Math.max(1, Math.min(dispH, h));
            selX = (dispW - selW) / 2;
            selY = (dispH - selH) / 2;
        }

        function beginMove(sx, sy) {
            dragStartSX = sx;
            dragStartSY = sy;
            dragStartSelX = selX;
            dragStartSelY = selY;
        }

        function updateMove(sx, sy) {
            selX = clamp(dragStartSelX + (sx - dragStartSX), 0, Math.max(0, dispW - selW));
            selY = clamp(dragStartSelY + (sy - dragStartSY), 0, Math.max(0, dispH - selH));
        }

        function beginResize(corner, sx, sy) {
            resizeCorner = corner;
            resizeStartSX = sx;
            resizeStartSY = sy;
            resizeStartX = selX;
            resizeStartY = selY;
            resizeStartW = selW;
            resizeStartH = selH;
        }

        function updateResize(corner, sx, sy) {
            if (dispW <= 0 || dispH <= 0 || targetW <= 0 || targetH <= 0)
                return;
            var aspect = targetW / targetH;
            var dirX = corner.charAt(1) === "l" ? -1 : 1;
            var dirY = corner.charAt(0) === "t" ? -1 : 1;
            var anchorX = resizeStartX + (dirX < 0 ? resizeStartW : 0);
            var anchorY = resizeStartY + (dirY < 0 ? resizeStartH : 0);
            var dx = sx - resizeStartSX;
            var dy = sy - resizeStartSY;
            var deltaX = dirX * dx;
            var deltaY = dirY * dy * aspect;
            var delta = Math.abs(deltaX) >= Math.abs(deltaY) ? deltaX : deltaY;
            var maxWX = dirX > 0 ? dispW - anchorX : anchorX;
            var maxHY = dirY > 0 ? dispH - anchorY : anchorY;
            var maxW = Math.min(maxWX, maxHY * aspect);
            if (maxW <= 0)
                return;
            var minW = Math.min(maxW, 24);
            var newW = clamp(resizeStartW + delta, minW, maxW);
            var newH = newW / aspect;
            selW = newW;
            selH = newH;
            selX = dirX > 0 ? anchorX : anchorX - newW;
            selY = dirY > 0 ? anchorY : anchorY - newH;
            if (selX < 0)
                selX = 0;
            if (selY < 0)
                selY = 0;
        }

        function confirm() {
            if (applying || applyProc.running || !request || dispW <= 0 || dispH <= 0 || imgW <= 0 || imgH <= 0 || selW <= 0 || selH <= 0)
                return;
            var cx = Math.round(clamp(selX / dispW * imgW, 0, imgW - 1));
            var cy = Math.round(clamp(selY / dispH * imgH, 0, imgH - 1));
            var cw = Math.round(clamp(selW / dispW * imgW, 1, imgW - cx));
            var ch = Math.round(clamp(selH / dispH * imgH, 1, imgH - cy));
            var target = Math.round(targetW) + "x" + Math.round(targetH);
            var crop = cw + "x" + ch + "+" + cx + "+" + cy;
            applying = true;
            status = "Applying…";
            applyProc.requestRef = request;
            if (request.kind === "wallhaven")
                applyProc.command = ["wallhaven-get", request.url, "apply", target, crop];
            else
                applyProc.command = ["wallswitch", request.path, target, crop];
            applyProc.running = true;
            AppState.hideUiForTrim();
        }

        Shortcut {
            sequence: "Escape"
            onActivated: {
                if (!trimWindow.applying)
                    AppState.closeTrim();
            }
        }

        Shortcut {
            sequence: "Return"
            onActivated: trimWindow.confirm()
        }

        Process {
            id: applyProc

            property var requestRef: null
            running: false

            stdout: StdioCollector { }
            stderr: StdioCollector { }

            onExited: (exitCode, exitStatus) => {
                trimWindow.applying = false;
                if (AppState.trimRequest === applyProc.requestRef)
                    AppState.closeTrim();
                applyProc.requestRef = null;
                if (exitCode !== 0) {
                    notifyProc.running = false;
                    notifyProc.running = true;
                }
            }
        }

        Process {
            id: notifyProc

            command: ["notify-send", "-u", "critical", "walltrim", "Could not trim wallpaper"]
            running: false
        }

        Rectangle {
            anchors.fill: parent
            color: Theme.colBg

            ColumnLayout {
                anchors {
                    fill: parent
                    margins: 16
                }

                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: "Trim wallpaper"
                        color: Theme.col14
                        font.pixelSize: Theme.fontSize + 1
                        font.family: Theme.fontFamily
                        font.bold: true
                    }

                    Text {
                        Layout.fillWidth: true
                        text: trimWindow.status !== "" ? trimWindow.status : (trimWindow.request?.name ?? "")
                        color: Theme.col1
                        font.pixelSize: Theme.fontSize - 1
                        font.family: Theme.fontFamily
                        elide: Text.ElideRight
                    }

                    CommandCenterButton {
                        glyph: "󰄬"
                        name: "Apply trimmed crop"
                        onActivate: () => trimWindow.confirm()
                    }

                    CommandCenterButton {
                        glyph: "󰅖"
                        name: "Cancel trim"
                        onActivate: () => {
                            if (!trimWindow.applying)
                                AppState.closeTrim();
                        }
                    }

                }

                Item {
                    id: stage

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    onWidthChanged: {
                        if (trimWindow.visible && trimWindow.selW <= 0)
                            trimWindow.resetSelection();
                    }
                    onHeightChanged: {
                        if (trimWindow.visible && trimWindow.selW <= 0)
                            trimWindow.resetSelection();
                    }

                    Rectangle {
                        id: imageFrame

                        x: trimWindow.imageX
                        y: trimWindow.imageY
                        width: trimWindow.dispW
                        height: trimWindow.dispH
                        color: Theme.col0

                        Image {
                            id: preview

                            anchors.fill: parent
                            source: trimWindow.request?.image ?? ""
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                            cache: true
                            sourceSize.width: Math.max(1, Math.ceil(trimWindow.dispW * trimWindow.previewScale))
                            sourceSize.height: Math.max(1, Math.ceil(trimWindow.dispH * trimWindow.previewScale))
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: preview.status !== Image.Ready
                            text: preview.status === Image.Error ? "Could not load image" : "Loading…"
                            color: Theme.col3
                            font.pixelSize: Theme.fontSize
                            font.family: Theme.fontFamily
                        }

                    }

                    Rectangle {
                        x: imageFrame.x
                        y: imageFrame.y
                        width: imageFrame.width
                        height: Math.max(0, trimWindow.selScreenY - imageFrame.y)
                        color: Theme.colBg
                    }

                    Rectangle {
                        x: imageFrame.x
                        y: trimWindow.selScreenY + trimWindow.selScreenH
                        width: imageFrame.width
                        height: Math.max(0, imageFrame.y + imageFrame.height - (trimWindow.selScreenY + trimWindow.selScreenH))
                        color: Theme.colBg
                    }

                    Rectangle {
                        x: imageFrame.x
                        y: trimWindow.selScreenY
                        width: Math.max(0, trimWindow.selScreenX - imageFrame.x)
                        height: trimWindow.selScreenH
                        color: Theme.colBg
                    }

                    Rectangle {
                        x: trimWindow.selScreenX + trimWindow.selScreenW
                        y: trimWindow.selScreenY
                        width: Math.max(0, imageFrame.x + imageFrame.width - (trimWindow.selScreenX + trimWindow.selScreenW))
                        height: trimWindow.selScreenH
                        color: Theme.colBg
                    }

                    Rectangle {
                        id: selection

                        x: trimWindow.selScreenX
                        y: trimWindow.selScreenY
                        width: trimWindow.selScreenW
                        height: trimWindow.selScreenH
                        color: "transparent"
                        border.width: 2
                        border.color: Theme.col14
                        z: 1

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.SizeAllCursor
                            onPressed: (mouse) => {
                                var p = mapToItem(stage, mouse.x, mouse.y);
                                trimWindow.beginMove(p.x, p.y);
                            }
                            onPositionChanged: (mouse) => {
                                if (!pressed)
                                    return;
                                var p = mapToItem(stage, mouse.x, mouse.y);
                                trimWindow.updateMove(p.x, p.y);
                            }
                        }

                    }

                    TrimHandle {
                        corner: "tl"
                        stage: stage
                        x: trimWindow.selScreenX - width / 2
                        y: trimWindow.selScreenY - height / 2
                        onDragStarted: (c, sx, sy) => trimWindow.beginResize(c, sx, sy)
                        onDragMoved: (c, sx, sy) => trimWindow.updateResize(c, sx, sy)
                    }

                    TrimHandle {
                        corner: "tr"
                        stage: stage
                        x: trimWindow.selScreenX + trimWindow.selScreenW - width / 2
                        y: trimWindow.selScreenY - height / 2
                        onDragStarted: (c, sx, sy) => trimWindow.beginResize(c, sx, sy)
                        onDragMoved: (c, sx, sy) => trimWindow.updateResize(c, sx, sy)
                    }

                    TrimHandle {
                        corner: "bl"
                        stage: stage
                        x: trimWindow.selScreenX - width / 2
                        y: trimWindow.selScreenY + trimWindow.selScreenH - height / 2
                        onDragStarted: (c, sx, sy) => trimWindow.beginResize(c, sx, sy)
                        onDragMoved: (c, sx, sy) => trimWindow.updateResize(c, sx, sy)
                    }

                    TrimHandle {
                        corner: "br"
                        stage: stage
                        x: trimWindow.selScreenX + trimWindow.selScreenW - width / 2
                        y: trimWindow.selScreenY + trimWindow.selScreenH - height / 2
                        onDragStarted: (c, sx, sy) => trimWindow.beginResize(c, sx, sy)
                        onDragMoved: (c, sx, sy) => trimWindow.updateResize(c, sx, sy)
                    }

                }

            }

        }

    }

}
