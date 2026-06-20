// this is not working properly, issues with floating windows
import QtQuick
import QtQuick.Layouts
import Quickshell
import "../common"

Item {
    id: root
    Layout.fillWidth: true
    height: Config.barHeight

    readonly property real _barW: width
    readonly property real _barH: height

    property var _focusedWsId: -1

    property var _windowLayouts: ({})
    property int _layoutVersion: 0

    property var _windowWorkspaces: ({})
    property var _workspaceWindows: ({})

    property var _isFloating: ({})
    readonly property var _floatingIds: {
        var v = _layoutVersion;
        var ws = activeWsId;
        var ids = _workspaceWindows[ws] || [];
        var floating = [];
        for (var i = 0; i < ids.length; i++) {
            if (_isFloating[ids[i]]) floating.push(ids[i]);
        }
        floating.sort(function(a, b) { return a - b; });
        return floating;
    }

    property var _workspaceBounds: ({})

    // Returns the pixel rect { pixX, pixY, pixW, pixH } for a window,
    // using tile_pos_in_workspace_view when available, falling back to
    // pos_in_scrolling_layout-based reconstruction otherwise.
    function _windowPixelRect(windowId, wsId) {
        var layout = _windowLayouts[windowId];
        if (!layout) return null;

        var tileSize = layout.tile_size;
        if (!tileSize) return null;

        var offX = (layout.window_offset_in_tile && layout.window_offset_in_tile.length >= 1)
                        ? layout.window_offset_in_tile[0] : 0;
        var offY = (layout.window_offset_in_tile && layout.window_offset_in_tile.length >= 2)
                        ? layout.window_offset_in_tile[1] : 0;
        var pixW = layout.window_size ? layout.window_size[0] : tileSize[0];
        var pixH = layout.window_size ? layout.window_size[1] : tileSize[1];

        // Preferred: absolute position from niri
        var tilePos = layout.tile_pos_in_workspace_view;
        if (tilePos) {
            return {
                pixX: tilePos[0] + offX,
                pixY: tilePos[1] + offY,
                pixW: pixW,
                pixH: pixH,
                tileX: tilePos[0],
                tileY: tilePos[1],
                tileW: tileSize[0],
                tileH: tileSize[1]
            };
        }

        // Fallback: reconstruct position from sibling windows in the workspace.
        // Peers with tile_pos_in_workspace_view give us real pixel column boundaries.
        // Peers with only pos_in_scrolling_layout contribute col/row width hints.
        // We sort known column boundaries and interpolate for our own col index.
        var pos = layout.pos_in_scrolling_layout;
        if (!pos) return null;

        var colIdx = pos[0];
        var rowIdx = pos[1];

        var windowIds = _workspaceWindows[wsId] || [];

        // colIndex → { xOffset, width } from peers that have real positions
        var knownCols = {};
        // colIndex → max tile width (from grid-only peers)
        var colWidths = {};
        var rowHeights = {};

        for (var i = 0; i < windowIds.length; i++) {
            var l = _windowLayouts[windowIds[i]];
            if (!l || !l.tile_size) continue;
            var th2 = l.tile_size[1];

            if (l.tile_pos_in_workspace_view && l.pos_in_scrolling_layout) {
                // Peer has real position — record its column boundary
                var pc = l.pos_in_scrolling_layout[0];
                var pr = l.pos_in_scrolling_layout[1];
                knownCols[pc] = { xOffset: l.tile_pos_in_workspace_view[0], width: l.tile_size[0] };
                if (rowHeights[pr] === undefined || th2 > rowHeights[pr]) rowHeights[pr] = th2;
            } else if (l.pos_in_scrolling_layout) {
                var pc2 = l.pos_in_scrolling_layout[0];
                var pr2 = l.pos_in_scrolling_layout[1];
                var tw2 = l.tile_size[0];
                if (colWidths[pc2] === undefined || tw2 > colWidths[pc2]) colWidths[pc2] = tw2;
                if (rowHeights[pr2] === undefined || th2 > rowHeights[pr2]) rowHeights[pr2] = th2;
            }
        }

        // Determine tileX: prefer knownCols lookup, else reconstruct from colWidths
        var tileX = 0;
        if (knownCols[colIdx] !== undefined) {
            tileX = knownCols[colIdx].xOffset;
        } else {
            // Find the rightmost known column with index < colIdx, then add widths
            var knownKeys = Object.keys(knownCols).map(function(k){ return parseInt(k); })
                                  .sort(function(a,b){ return a-b; });
            var baseCol = -1, baseX = 0, baseW = 0;
            for (var k = 0; k < knownKeys.length; k++) {
                if (knownKeys[k] < colIdx) { baseCol = knownKeys[k]; baseX = knownCols[knownKeys[k]].xOffset; baseW = knownCols[knownKeys[k]].width; }
            }
            // Walk from baseCol+1 to colIdx using colWidths
            var xOff2 = baseX + (baseCol >= 0 ? baseW : 0);
            var startCol = baseCol + 1;
            var colKeys2 = Object.keys(colWidths).map(function(k){ return parseInt(k); })
                                 .sort(function(a,b){ return a-b; });
            for (var c3 = 0; c3 < colKeys2.length; c3++) {
                var ci2 = colKeys2[c3];
                if (ci2 < startCol || ci2 >= colIdx) continue;
                xOff2 += colWidths[ci2];
            }
            tileX = xOff2;
        }

        // Determine tileY from row heights
        var rowKeys = Object.keys(rowHeights).sort(function(a,b){ return a-b; });
        var yOff = 0, tileY = 0;
        for (var r2 = 0; r2 < rowKeys.length; r2++) {
            var ri = parseInt(rowKeys[r2]);
            if (ri === rowIdx) { tileY = yOff; break; }
            yOff += rowHeights[ri];
        }

        return {
            pixX: tileX + offX,
            pixY: tileY + offY,
            pixW: pixW,
            pixH: pixH,
            tileX: tileX,
            tileY: tileY,
            tileW: tileSize[0],
            tileH: tileSize[1]
        };
    }

    function _computeWorkspaceBounds(wsId) {
        if (_workspaceBounds[wsId]) return _workspaceBounds[wsId];

        var windowIds = _workspaceWindows[wsId] || [];
        var maxX = 0, maxY = 0;
        for (var i = 0; i < windowIds.length; i++) {
            var r = _windowPixelRect(windowIds[i], wsId);
            if (!r) continue;
            var right  = r.tileX + r.tileW;
            var bottom = r.tileY + r.tileH;
            if (right  > maxX) maxX = right;
            if (bottom > maxY) maxY = bottom;
        }
        var result = { totalWidth: maxX, totalHeight: maxY };
        _workspaceBounds[wsId] = result;
        return result;
    }

    function scaledRect(windowId, barWidth, barHeight) {
        var wsId = _windowWorkspaces[windowId];
        if (wsId === undefined) return { x: 0, y: 0, w: 0, h: 0 };

        var r = _windowPixelRect(windowId, wsId);
        if (!r) return { x: 0, y: 0, w: 0, h: 0 };

        var bounds = _computeWorkspaceBounds(wsId);
        if (bounds.totalWidth === 0 || bounds.totalHeight === 0)
            return { x: 0, y: 0, w: 0, h: 0 };

        var sw = barWidth  / bounds.totalWidth;
        var sh = barHeight / bounds.totalHeight;

        return {
            x: r.pixX * sw,
            y: r.pixY * sh,
            w: Math.max(2, r.pixW * sw),
            h: Math.max(2, r.pixH * sh)
        };
    }

    readonly property var activeWsId:
        niri.focusedWindow?.workspaceId ?? _focusedWsId

    Component.onCompleted: {
        for (var i = 0; i < niri.workspaces.count; i++) {
            var ws = niri.workspaces.get(i);
            if (ws && ws.isFocused) {
                _focusedWsId = ws.id;
                break;
            }
        }
    }

    function _rebuildWorkspaceMaps(windows) {
        var wsWin = {};
        var winWs = {};
        for (var i = 0; i < windows.length; i++) {
            var w = windows[i];
            winWs[w.id] = w.workspace_id;
            if (!wsWin[w.workspace_id]) wsWin[w.workspace_id] = [];
            wsWin[w.workspace_id].push(w.id);
        }
        _workspaceWindows = wsWin;
        _windowWorkspaces = winWs;
    }

    Connections {
        target: niri
        function onRawEventReceived(event) {
            console.log(JSON.stringify(event, null, 2));

            if (event && event.WorkspaceActivated && event.WorkspaceActivated.focused) {
                _focusedWsId = event.WorkspaceActivated.id;
            }

            if (event && event.WindowsChanged) {
                var newLayouts  = {};
                var newFloating = {};
                var windows = event.WindowsChanged.windows || [];
                for (var i = 0; i < windows.length; i++) {
                    var w = windows[i];
                    newFloating[w.id] = !!w.is_floating;
                    if (w.layout) newLayouts[w.id] = w.layout;
                }
                _isFloating      = newFloating;
                _windowLayouts   = newLayouts;
                _workspaceBounds = {};
                _layoutVersion++;
                _rebuildWorkspaceMaps(windows);
            }

            if (event && event.WindowLayoutsChanged) {
                var changes = event.WindowLayoutsChanged.changes || [];
                var updated = {};
                for (var key in _windowLayouts) updated[key] = _windowLayouts[key];
                for (var j = 0; j < changes.length; j++) {
                    var entry = changes[j];
                    if (entry && entry.length >= 2) updated[entry[0]] = entry[1];
                }
                _windowLayouts   = updated;
                _workspaceBounds = {};
                _layoutVersion++;
            }

            if (event && event.WindowOpenedOrChanged) {
                var w2 = event.WindowOpenedOrChanged.window;
                if (w2) {
                    var nf = {};
                    for (var kf in _isFloating) nf[kf] = _isFloating[kf];
                    nf[w2.id] = !!w2.is_floating;
                    _isFloating = nf;

                    _workspaceBounds = {};

                    var newWsId = w2.workspace_id;
                    var oldWsId = _windowWorkspaces[w2.id];
                    if (oldWsId !== newWsId) {
                        var rebuilt = {};
                        for (var ws in _workspaceWindows) rebuilt[ws] = _workspaceWindows[ws].slice();
                        if (oldWsId !== undefined && rebuilt[oldWsId]) {
                            var idx = rebuilt[oldWsId].indexOf(w2.id);
                            if (idx >= 0) rebuilt[oldWsId].splice(idx, 1);
                        }
                        if (!rebuilt[newWsId]) rebuilt[newWsId] = [];
                        if (rebuilt[newWsId].indexOf(w2.id) < 0) rebuilt[newWsId].push(w2.id);
                        _workspaceWindows = rebuilt;
                        _windowWorkspaces[w2.id] = newWsId;
                    } else if (oldWsId === undefined) {
                        var rep2 = {};
                        for (var ws2 in _workspaceWindows) rep2[ws2] = _workspaceWindows[ws2].slice();
                        if (!rep2[newWsId]) rep2[newWsId] = [];
                        rep2[newWsId].push(w2.id);
                        _workspaceWindows = rep2;
                        _windowWorkspaces[w2.id] = newWsId;
                    }

                    if (w2.layout) {
                        var updated2 = {};
                        for (var key2 in _windowLayouts) updated2[key2] = _windowLayouts[key2];
                        updated2[w2.id] = w2.layout;
                        _windowLayouts = updated2;
                    }
                    _layoutVersion++;
                }
            }

            if (event && event.WindowClosed) {
                var closedId = event.WindowClosed.id;

                var nfc = {};
                for (var kc in _isFloating) {
                    if (parseInt(kc) !== closedId) nfc[kc] = _isFloating[kc];
                }
                _isFloating = nfc;

                var oldWs = _windowWorkspaces[closedId];
                if (oldWs !== undefined) {
                    var repC = {};
                    for (var wsC in _workspaceWindows) {
                        repC[wsC] = _workspaceWindows[wsC].filter(function(id) { return id !== closedId; });
                    }
                    _workspaceWindows = repC;
                    var newWW = {};
                    for (var kw in _windowWorkspaces) {
                        if (parseInt(kw) !== closedId) newWW[kw] = _windowWorkspaces[kw];
                    }
                    _windowWorkspaces = newWW;
                }

                var updatedC = {};
                for (var kl in _windowLayouts) {
                    if (parseInt(kl) !== closedId) updatedC[kl] = _windowLayouts[kl];
                }
                _windowLayouts = updatedC;

                _workspaceBounds = {};
                _layoutVersion++;
            }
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
        model: niri.windows

        Rectangle {
            visible: model.workspaceId === activeWsId && _r.w > 0

            readonly property var _r: {
                var v = _layoutVersion;
                if (model.isFloating) {
                    var fi = _floatingIds.indexOf(model.id);
                    if (fi < 0) fi = 0;
                    var fw = Math.max(1, root._barH);
                    return { x: fi * fw, y: 0, w: fw, h: fw };
                }
                var fw2     = Math.max(1, root._barH);
                var reserve = _floatingIds.length * fw2;
                var availW  = Math.max(1, root._barW - reserve);
                var rect    = scaledRect(model.id, availW, root._barH);
                rect.x += reserve;
                return rect;
            }

            x:      _r.x
            y:      _r.y
            width:  _r.w
            height: _r.h

            color: model.isFocused ? "#83a598"
                 : model.isUrgent  ? "#b16286"
                 :                   "#533c3836"

            Rectangle {
                visible: model.isFloating && width >= 4 && height >= 4
                anchors.fill: parent
                anchors.margins: 1
                color: "transparent"
                border.color: model.isFocused ? "#282828" : "#83a598"
                border.width: 1
                radius: 1
            }

            Text {
                visible: width >= Config.minimapIconThreshold
                anchors.centerIn: parent
                text: iconForAppId(model.appId)
                font.family: "Material Symbols Outlined, BlexMono Nerd Font Mono, monospace"
                font.pixelSize: Math.min(19, height - 2)
                color: model.isFocused ? '#fbf1c7' : "#ebdbb2"
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: niri.focusWindow(model.id)
            }
        }
    }
}