import QtQuick

// BarButton.qml
// A bar-height clickable icon button with optional badge and background.
// Composes NerdIcon + Badge + MouseArea — replacing the repeated
// Item { Text + Rectangle + MouseArea } pattern across bar widgets.
Item {
    id: root

    property string icon: ""
    property int badgeCount: 0
    property color badgeColor: "#cc241d"
    property color iconColor: "#fbf1c7"
    property color backgroundColor: "transparent"
    property int backgroundRadius: 2
    signal clicked()

    implicitWidth: iconArea.implicitWidth + 4
    implicitHeight: 24

    // Optional background fill
    Rectangle {
        anchors.fill: parent
        color: root.backgroundColor
        radius: root.backgroundRadius
        visible: root.backgroundColor.a > 0
    }

    NerdIcon {
        id: iconArea
        anchors.centerIn: parent
        width: implicitWidth
        height: parent.height
        icon: root.icon
        color: root.iconColor
        padding: parent.height <= 20 ? 1 : (parent.height <= 28 ? 2 : 3)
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
