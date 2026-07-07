// Workspace minimap: windows on the active niri workspace drawn as
// proportional rectangles. The qml-niri plugin keeps per-window layout
// roles (columnIndex, tileIndex, tileWidth/Height, tilePosX/Y) live, so
// no raw-event bookkeeping is needed here. Tiled geometry is reconstructed
// from column/row indices (niri only reports absolute positions for
// floating windows); floats are overlaid on top at their real position.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import "../common"

Item {
    id: root
    implicitHeight: Config.barHeight

    property var _focusedWsId: -1

    // Focused window's workspace when there is one, else the last
    // WorkspaceActivated id (covers empty workspaces). workspaceId is 0
    // while a window is detached (e.g. mid-drag of a floating window),
    // so 0 also falls back instead of blanking the whole minimap.
    readonly property var activeWsId: {
        var ws = niri.focusedWindow?.workspaceId;
        return (ws === undefined || ws === null || ws === 0) ? _focusedWsId : ws;
    }

    Component.onCompleted: {
        for (var i = 0; i < niri.workspaces.count; i++) {
            var ws = niri.workspaces.get(i);
            if (ws && ws.isFocused) {
                _focusedWsId = ws.id;
                break;
            }
        }
        requestRelayout();
    }

    Connections {
        target: niri
        function onRawEventReceived(event) {
            if (event && event.WorkspaceActivated && event.WorkspaceActivated.focused)
                root._focusedWsId = event.WorkspaceActivated.id;
        }
    }

    onActiveWsIdChanged: requestRelayout()
    onHeightChanged: requestRelayout()

    function requestRelayout() { Qt.callLater(root.relayout); }

    // Positions every delegate imperatively in one pass, since each
    // window's rect depends on its column/row peers.
    function relayout() {
        var tiled = [], floats = [];
        for (var i = 0; i < repeater.count; i++) {
            var it = repeater.itemAt(i);
            if (!it) continue;
            it.visible = false;
            if (it.wsId !== activeWsId) continue;
            if (it.floating) floats.push(it);
            else if (it.col > 0) tiled.push(it);
            // col === 0 && !floating: transient window with no grid slot yet
        }

        var colWidth = {}, byCol = {};
        for (var t = 0; t < tiled.length; t++) {
            var w = tiled[t];
            if (!(w.col in colWidth) || w.tileW > colWidth[w.col]) colWidth[w.col] = w.tileW;
            if (!byCol[w.col]) byCol[w.col] = [];
            byCol[w.col].push(w);
        }

        var cols = Object.keys(colWidth).map(Number).sort(function(a, b) { return a - b; });
        var colX = {}, stripW = 0, viewH = 0;
        for (var c = 0; c < cols.length; c++) {
            colX[cols[c]] = stripW;
            stripW += colWidth[cols[c]];
            var stack = byCol[cols[c]];
            stack.sort(function(a, b) { return a.row - b.row; });
            var colH = 0;
            for (var s = 0; s < stack.length; s++) colH += stack[s].tileH;
            if (colH > viewH) viewH = colH;
        }

        // Floats extend the bounds so they always fit inside the module.
        for (var f = 0; f < floats.length; f++) {
            var fl = floats[f];
            if (isNaN(fl.posX) || isNaN(fl.posY)) continue;
            if (fl.posX + fl.tileW > stripW) stripW = fl.posX + fl.tileW;
            if (fl.posY + fl.tileH > viewH)  viewH  = fl.posY + fl.tileH;
        }
        if (stripW <= 0 || viewH <= 0) {
            root.implicitWidth = 0;
            return;
        }

        // Uniform scale: true workspace proportions; the module then
        // sizes itself to its content instead of stretching.
        var sy = height / viewH;
        var sx = sy;
        root.implicitWidth = stripW * sx;

        for (var c2 = 0; c2 < cols.length; c2++) {
            var yOff = 0;
            var stack2 = byCol[cols[c2]];
            for (var s2 = 0; s2 < stack2.length; s2++) {
                var w2 = stack2[s2];
                w2.x = colX[w2.col] * sx;
                w2.y = yOff * sy;
                w2.width  = Math.max(2, w2.tileW * sx);
                w2.height = Math.max(2, w2.tileH * sy);
                w2.z = 0;
                w2.visible = true;
                yOff += w2.tileH;
            }
        }

        for (var f2 = 0; f2 < floats.length; f2++) {
            var fl2 = floats[f2];
            if (isNaN(fl2.posX) || isNaN(fl2.posY)) continue;
            fl2.x = fl2.posX * sx;
            fl2.y = fl2.posY * sy;
            fl2.width  = Math.max(2, fl2.tileW * sx);
            fl2.height = Math.max(2, fl2.tileH * sy);
            fl2.z = 1;
            fl2.visible = true;
        }
    }

    function iconForAppId(appId) {
        const icons = Config.windowIcons
        const lower = (appId || "").toLowerCase()
        for (const key in icons) {
            if (key !== "" && lower.includes(key)) return icons[key]
        }
        return icons[""] || ""
    }

    Repeater {
        id: repeater
        model: niri.windows

        onItemAdded: (index, item) => root.requestRelayout()
        onItemRemoved: (index, item) => root.requestRelayout()
        
        Rectangle {
            id: win
            visible: false

            required property var model

            readonly property var wsId: model.workspaceId
            readonly property bool floating: model.isFloating
            readonly property int col: model.columnIndex
            readonly property int row: model.tileIndex
            readonly property real tileW: model.tileWidth
            readonly property real tileH: model.tileHeight
            readonly property real posX: model.tilePosX
            readonly property real posY: model.tilePosY

            onWsIdChanged: root.requestRelayout()
            onFloatingChanged: root.requestRelayout()
            onColChanged: root.requestRelayout()
            onRowChanged: root.requestRelayout()
            onTileWChanged: root.requestRelayout()
            onTileHChanged: root.requestRelayout()
            onPosXChanged: root.requestRelayout()
            onPosYChanged: root.requestRelayout()

            color: model.isFocused ? "#83a598"
                 : model.isUrgent  ? "#b16286"
                 :                   "#533c3836"

            Rectangle {
                visible: win.floating && win.width >= 4 && win.height >= 4
                anchors.fill: parent
                anchors.margins: 1
                color: "transparent"
                border.color: win.model.isFocused ? "#282828" : "#83a598"
                border.width: 1
                radius: 1
            }

            Text {
                visible: win.width >= Config.minimapIconThreshold
                anchors.centerIn: parent
                text: root.iconForAppId(win.model.appId)
                font.family: "Material Symbols Outlined, BlexMono Nerd Font Mono, monospace"
                font.pixelSize: Math.min(19, win.height - 2)
                color: win.model.isFocused ? '#fbf1c7' : "#ebdbb2"
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: niri.focusWindow(win.model.id)
            }
        }
    }
}
