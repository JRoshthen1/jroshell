pragma Singleton
import Quickshell

// PopupCoordinator.qml
// Tracks which bar popup (if any) is currently open, so opening one
// closes any other. Outside-click dismissal is handled by PopupScrim,
// not by this singleton.
Singleton {
    id: root

    property string activeId: ""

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
