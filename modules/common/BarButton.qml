import QtQuick
import QtQuick.Controls.Basic

// BarButton.qml
// A bar-height clickable icon/text button with optional badge and background.
// Built on Control rather than ToolButton: AbstractButton's built-in `icon`
// grouped property would collide with our plain-string `icon` (nerd font
// codepoint), so press/hover state comes from TapHandler/HoverHandler instead.
Control {
    id: root

    property string icon: ""
    property string text: ""
    property real textPixelSize: 12
    property color textColor: root.iconColor
    property int maximumTextWidth: -1
    property int badgeCount: 0
    property color badgeColor: "#cc241d"
    property color iconColor: "#fbf1c7"
    property color backgroundColor: "transparent"
    property int backgroundRadius: 0
    property int horizontalMargin: 4
    readonly property bool down: tapHandler.pressed
    signal clicked()

    implicitHeight: 24
    padding: 0
    leftPadding: root.horizontalMargin
    rightPadding: root.horizontalMargin
    hoverEnabled: true

    background: Rectangle {
        color: root.backgroundColor
        radius: root.backgroundRadius
        visible: root.backgroundColor.a > 0
        opacity: root.down ? 0.8 : 1.0
    }

    contentItem: Row {
        spacing: 4

        NerdIcon {
            visible: root.icon.length > 0
            anchors.verticalCenter: parent.verticalCenter
            icon: root.icon
            iconPixelSize: root.textPixelSize
            color: root.iconColor
            padding: root.height <= 20 ? 1 : (root.height <= 28 ? 2 : 3)
        }

        Text {
            visible: root.text.length > 0
            anchors.verticalCenter: parent.verticalCenter
            width: root.maximumTextWidth > 0 ? Math.min(root.maximumTextWidth, implicitWidth) : implicitWidth
            text: root.text
            elide: Text.ElideRight
            font.pixelSize: root.textPixelSize
            font.family: "BlexMono Nerd Font Mono, monospace"
            color: root.textColor
        }
    }

    Badge {
        z: 1
        anchors.top: parent.top
        anchors.topMargin: -2
        anchors.right: parent.right
        anchors.rightMargin: -4
        count: root.badgeCount
        bgColor: root.badgeColor
    }

    HoverHandler {
        id: hoverHandler
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        id: tapHandler
        onTapped: root.clicked()
    }
}
