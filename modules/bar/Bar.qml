import QtQuick
import QtQuick.Layouts
import Quickshell
import "../common"
import "./email"
import "./datetime"

// Bar.qml — Top panel anchored to screen edges.
// Uses space-between layout: workspaces on the left, everything else right.
PanelWindow {
    id: bar
    anchors { top: true; left: true; right: true }
    implicitHeight: Config.barHeight
    color: "transparent"

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // Left group
        Loader {
            active: true
            sourceComponent: Workspaces {}
        }

        // Workspace minimap: self-sizes to its content (true aspect)
        Loader {
            active: true
            Layout.fillHeight: true
            sourceComponent: Windows {}
        }

        // Spacer
        Item { Layout.fillWidth: true }

        // Right group
        Loader {
            active: true
            sourceComponent: Mpris { parentWindow: bar }
        }

        Loader {
            active: true
            sourceComponent: Email { parentWindow: bar }
        }
        Loader {
            active: true
            sourceComponent: Powermenu { parentWindow: bar }
        }

        Loader {
            active: true
            Layout.rightMargin: 64
            sourceComponent: DateTime { parentWindow: bar }
        }
    }
}
