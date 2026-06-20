import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Niri
import "./modules/bar/"
import "./modules/common/"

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
}
