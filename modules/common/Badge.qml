import QtQuick

// Badge.qml
// A small rounded pill that displays a count number.
// Positions itself via anchors from the parent (typically top-right).
// Caps display at "99+" for counts over 99.
Rectangle {
    id: root

    property int count: 0
    property color bgColor: "#cc241d"
    property color textColor: "#fbf1c7"
    property int fontSize: 10

    visible: count > 0
    width: count > 99 ? 22 : (count > 9 ? 18 : 14)
    height: 14
    radius: 3
    color: bgColor

    Text {
        anchors.centerIn: parent
        text: root.count > 99 ? "99+" : String(root.count)
        font.pixelSize: root.fontSize
        font.bold: true
        color: root.textColor
        horizontalAlignment: Text.AlignHCenter
    }
}
