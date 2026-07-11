pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Niri
import "./modules/bar/"
import "./modules/common/"
import "./modules/lockscreen/"
import "./services/"
import "./services/functions/"

ShellRoot{
    id: root
    
    Loader {
        id: appConfig
        source: "config.qml"
    }

    Niri {
        id: niri
        Component.onCompleted: connect()

        onConnected: console.info("Connected to Niri")
        onErrorOccurred: function(error) {
            console.error("Niri error:", error)
        }
    }

    LazyLoader{ active: true; component: Bar{} }

    Loader {
        active: PopupCoordinator.activeId !== ""
        sourceComponent: PopupScrim {}
    }

    LockContext {
        id: lockContext

        onUnlocked: Session.locked = false
    }

    WlSessionLock {
        id: sessionLock
        locked: Session.locked

        WlSessionLockSurface {
            LockSurface {
                anchors.fill: parent
                context: lockContext
            }
        }
    }
}
