import QtQuick

// BarButton.qml
// A bar-height clickable icon/text button with optional badge and background.
// Composes NerdIcon + Text + Badge + MouseArea — replacing the repeated
// Item { Text + Rectangle + MouseArea } pattern across bar widgets.
Item {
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
    signal clicked()

    implicitWidth: content.implicitWidth + root.horizontalMargin * 2
    implicitHeight: 24

    // Optional background fill
    Rectangle {
        anchors.fill: parent
        color: root.backgroundColor
        radius: root.backgroundRadius
        visible: root.backgroundColor.a > 0

    }

    Row {
        id: content
        anchors.centerIn: parent
        height: parent.height
        spacing: 4

        NerdIcon {
            id: iconArea
            visible: root.icon.length > 0
            width: implicitWidth
            height: parent.height
            icon: root.icon
            iconPixelSize: root.textPixelSize
            color: root.iconColor
            padding: parent.height <= 20 ? 1 : (parent.height <= 28 ? 2 : 3)
        }

        Text {
            id: label
            visible: root.text.length > 0
            width: root.maximumTextWidth > 0 ? Math.min(root.maximumTextWidth, implicitWidth) : implicitWidth
            height: parent.height
            text: root.text
            elide: Text.ElideRight
            font.pixelSize: root.textPixelSize
            font.family: "BlexMono Nerd Font Mono, monospace"
            color: root.textColor
            verticalAlignment: Text.AlignVCenter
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

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
