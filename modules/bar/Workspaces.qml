import QtQuick
import QtQuick.Layouts
import Quickshell
import "../common"

RowLayout {
    id: root
    height: Config.barHeight
    spacing: 0

    Repeater {
        model: niri.workspaces

        Rectangle {
            id: wsRect
            visible: index < 9
            width: 24
            height: Config.barHeight
            radius: 0

            // Active = filled teal; focused-not-active = subtle outline; idle = dim
            readonly property bool isActive: model.isActive || false
            readonly property bool isFocused: model.isFocused || false

            color: isActive ? "#83a598"
                 : (hoverHandler.hovered ? '#92665c54' : '#893c3836')


            Text {
                anchors.centerIn: parent
                text: String(index)
                font.pixelSize: 12
                font.bold: isActive
                color: isActive ? "#ebdbb2" : (hoverHandler.hovered ? "#282828" : "#ebdbb2")
            }

            HoverHandler {
                id: hoverHandler
                cursorShape: Qt.PointingHandCursor
            }

            TapHandler {
                onTapped: niri.focusWorkspaceById(model.id)
            }
        }
    }
}