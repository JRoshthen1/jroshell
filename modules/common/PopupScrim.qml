import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../services"

// PopupScrim.qml
// Invisible full-screen click-catcher, present only while a bar popup is
// open (see shell.qml). Popups don't grab the pointer (see PopupAnchor),
// so this closes the active popup on any press outside the bar strip and
// the popup itself — clicks in either area fall through to whatever's
// actually there (the bar's own buttons, or the popup's own content).
PanelWindow {
    id: root

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    mask: Region {
        intersection: Intersection.Xor

        Region {
            x: 0
            y: 0
            width: root.width
            height: Config.barHeight
        }

        Region {
            x: PopupCoordinator.activeX
            y: PopupCoordinator.activeY
            width: PopupCoordinator.activeWidth
            height: PopupCoordinator.activeHeight
        }
    }

    MouseArea {
        anchors.fill: parent
        onPressed: PopupCoordinator.close(PopupCoordinator.activeId)
    }
}
