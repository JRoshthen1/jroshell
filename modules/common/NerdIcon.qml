import QtQuick

// NerdIcon.qml
// A Text wrapper specialized for Nerd Font / Material Symbols rendering.
// Handles proper vertical centering, padding-based sizing, and the standard
// font-family fallback chain used throughout the Quickshell config.
Item {
    id: root

    // ── Public properties ─────────────────────────
    property string icon: ""
    property var iconPixelSize: null
    property int padding: 2
    property color color: "#fbf1c7"
    property string fontFamily: "Material Symbols Outlined, BlexMono Nerd Font Mono, monospace"
    property bool bold: false

    implicitWidth: nerdText.implicitWidth + padding * 2
    implicitHeight: nerdText.implicitHeight + padding * 2

    Text {
        id: nerdText
        anchors.centerIn: parent
        width: implicitWidth
        height: Math.max(1, parent.height - root.padding * 2)
        text: root.icon
        font.family: root.fontFamily
        font.pixelSize: root.iconPixelSize === null ? height : root.iconPixelSize
        font.bold: root.bold
        color: root.color
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
    }
}
