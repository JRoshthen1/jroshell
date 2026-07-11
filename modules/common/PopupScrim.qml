import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../services"

// PopupScrim.qml
// Invisible full-screen click-catcher, present only while a bar popup is
// open (see shell.qml). Popups don't grab the pointer (see PopupAnchor),
// so this closes the active popup on any press outside the bar strip
// itself — clicks inside that strip fall through to the bar so its own
// buttons keep handling their own taps (open/close/switch popup).
PanelWindow {
    id: root

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    mask: Region {
        x: 0
        y: 0
        width: root.width
        height: Config.barHeight
        intersection: Intersection.Xor
    }

    MouseArea {
        anchors.fill: parent
        onPressed: PopupCoordinator.close(PopupCoordinator.activeId)
    }
}
