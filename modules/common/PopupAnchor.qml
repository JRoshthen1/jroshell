import QtQuick
import Quickshell
import "../../services"

// PopupAnchor.qml
// Dumb shell: handles positioning + a subtle fade-in.
// Callers simplicitWidth / implicitHeight and fill it with whatever they need.
// Sizing, titles, dividerset , sections — all the caller's responsibility.
PopupWindow {
    id: root

    property QtObject source: null
    property QtObject parentWindow: null
    property bool open: false
    property string placement: "below-right"
    property int offsetX: 0
    property int offsetY: 4

    visible: open && parentWindow != null
    // Not grabFocus: true. Under wlroots compositors an xdg_popup grab
    // swallows every click that lands on the parent client's own surfaces
    // (e.g. other bar buttons) without delivering them anywhere, so a
    // click-outside-to-close never reaches the bar. See PopupScrim, which
    // handles outside-click dismissal explicitly instead.
    grabFocus: false
    color: "#282828"

    anchor.window: parentWindow
    anchor.rect.x: _anchorX()
    anchor.rect.y: _anchorY()

    signal dismissed()
    onVisibleChanged: if (!visible && root.open) root.dismissed()

    // Reported so PopupScrim can carve this popup's rect out of its
    // click-catcher region, in addition to the bar strip. Screen-space
    // coordinates: parentWindow is anchored top/left/right, so its own
    // origin is (0, 0).
    Binding {
        target: PopupCoordinator
        when: root.visible
        property: "activeX"
        value: root.anchor.rect.x
    }
    Binding {
        target: PopupCoordinator
        when: root.visible
        property: "activeY"
        value: root.anchor.rect.y
    }
    Binding {
        target: PopupCoordinator
        when: root.visible
        property: "activeWidth"
        value: root.width
    }
    Binding {
        target: PopupCoordinator
        when: root.visible
        property: "activeHeight"
        value: root.height
    }

    // All children declared inside PopupAnchor land here
    // via the default property alias.
    Item {
        id: contentWrapper
        anchors.fill: parent
        opacity: root.visible ? 1.0 : 0.0

        Behavior on opacity {
            NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
        }
    }

    default property alias content: contentWrapper.data

    function _itemX(item) {
        var x = 0, cur = item;
        while (cur && cur !== parentWindow) { x += cur.x || 0; cur = cur.parent; }
        return x;
    }

    function _itemY(item) {
        var y = 0, cur = item;
        while (cur && cur !== parentWindow) { y += cur.y || 0; cur = cur.parent; }
        return y;
    }

    function _anchorX() {
        if (!parentWindow) return 0;
        if (!source) return parentWindow.width - width - offsetX;
        const sx = _itemX(source), sw = source.width || 0;
        if (placement.includes("right"))  return sx + sw - width + offsetX;
        if (placement.includes("center")) return sx + sw / 2 - width / 2 + offsetX;
        return sx + offsetX;
    }

    function _anchorY() {
        if (!parentWindow) return 0;
        if (!source) return -height - offsetY;
        const sy = _itemY(source), sh = source.height || 0;
        return placement.includes("above") ? sy - height - offsetY : sy + sh + offsetY;
    }
}