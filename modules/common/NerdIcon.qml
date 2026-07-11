import QtQuick

// NerdIcon.qml
// A Text wrapper specialized for Nerd Font / Material Symbols rendering.
// Sizes itself from the glyph's own font metrics, so callers pass
// iconPixelSize explicitly rather than relying on the item's own height
// (binding font size to an item's own implicit-size chain is circular).
Item {
    id: root

    // ── Public properties ─────────────────────────
    property string icon: ""
    property int iconPixelSize: 16
    property int padding: 2
    property color color: "#fbf1c7"
    property string fontFamily: "Material Symbols Outlined, BlexMono Nerd Font Mono, monospace"
    property bool bold: false

    implicitWidth: nerdText.implicitWidth + padding * 2
    implicitHeight: nerdText.implicitHeight + padding * 2

    Text {
        id: nerdText
        anchors.centerIn: parent
        text: root.icon
        font.family: root.fontFamily
        font.pixelSize: root.iconPixelSize
        font.bold: root.bold
        color: root.color
    }
}
