pragma Singleton
import Quickshell

// PopupCoordinator.qml
// Tracks which bar popup (if any) is currently open, so opening one
// closes any other. Outside-click dismissal is handled by PopupScrim,
// which also needs to know the open popup's screen rect so it can avoid
// treating clicks inside the popup as "outside" clicks.
Singleton {
    id: root

    property string activeId: ""
    property real activeX: 0
    property real activeY: 0
    property real activeWidth: 0
    property real activeHeight: 0

    function isOpen(id) {
        return root.activeId === id;
    }

    function toggle(id) {
        root.activeId = root.activeId === id ? "" : id;
    }

    function close(id) {
        if (root.activeId === id)
            root.activeId = "";
    }

}
