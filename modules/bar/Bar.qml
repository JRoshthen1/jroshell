import QtQuick
import QtQuick.Layouts
import Quickshell
import "../common"
import "./email"

// Bar.qml — Top panel anchored to screen edges.
// Uses space-between layout: workspaces on the left, everything else right.
PanelWindow {
    id: bar
    anchors { top: true; left: true; right: true }
    implicitHeight: Config.barHeight
    color: "transparent"

    RowLayout {
        anchors.fill: parent
        spacing: 8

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

        // ── Spacer: pushes everything below to the right ──
        Item { Layout.fillWidth: true }

        Loader {
            active: true
            Layout.rightMargin: 64
            sourceComponent: Email { parentWindow: bar }
        }
    }
}
