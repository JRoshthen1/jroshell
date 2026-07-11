pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import "../common"
import "../../services"
import "../../services/functions"

RowLayout {
    id: root

    implicitHeight: Config.barHeight
    spacing: 0

    property QtObject parentWindow: null
    readonly property bool popupOpen: PopupCoordinator.isOpen("power")


    // ── Bar button ─────────────────────────────────
    BarButton {
        id: powermenuBtn
        Layout.preferredHeight: Config.barHeight
        backgroundColor: "#3c3836"
        icon: ""
        textPixelSize: 14
        onClicked: PopupCoordinator.toggle("power")
    }

    // ── Popup ──────────────────────────────────────
    PopupAnchor {
        source: powermenuBtn
        parentWindow: root.parentWindow
        open: root.popupOpen
        placement: "below-right"
        offsetX: 0
        offsetY: 4
        implicitWidth: 380
        implicitHeight: contentColumn.implicitHeight + contentColumn.anchors.margins * 2
        onDismissed: PopupCoordinator.close("power")

        ColumnLayout {
            id: contentColumn
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 8
            spacing: 4

            // show power options
            Repeater {
                model: ListModel {
                    // holdDelay: ms the item must be held before it fires.
                    // Lock is near-instant; destructive actions require a hold
                    // so a stray click can't suspend/reboot/shut down the box.
                    ListElement { label: "Lock";  glyph: ""; actionKind: "lock"; holdDelay: 1 }
                    ListElement { label: "Suspend";  glyph: ""; actionKind: "suspend"; holdDelay: 550 }
                    ListElement { label: "Reboot";   glyph: ""; actionKind: "reboot"; holdDelay: 650 }
                    ListElement { label: "Shutdown"; glyph: ""; actionKind: "poweroff"; holdDelay: 750 }
                }

                delegate: DelayButton {
                    id: optionDelegate
                    required property string label
                    required property string glyph
                    required property string actionKind
                    required property int holdDelay

                    Layout.fillWidth: true
                    height: 36
                    delay: holdDelay
                    hoverEnabled: true
                    padding: 0

                    background: Rectangle {
                        radius: 4
                        color: optionDelegate.pressed ? "#504945" : (optionDelegate.hovered ? "#3c3836" : "transparent")

                        // Fill sliver showing hold progress while pressed.
                        Rectangle {
                            visible: optionDelegate.pressed
                            anchors.left: parent.left
                            anchors.bottom: parent.bottom
                            width: parent.width * optionDelegate.progress
                            height: 2
                            radius: 1
                            color: "#fb4934"
                        }
                    }

                    contentItem: RowLayout {
                        spacing: 8

                        NerdIcon {
                            icon: optionDelegate.glyph
                            color: "#ebdbb2"
                        }

                        Text {
                            text: optionDelegate.label
                            font.pixelSize: 12
                            color: "#ebdbb2"
                            Layout.fillWidth: true
                        }
                    }

                    onActivated: {
                        PopupCoordinator.close("power");
                        switch (optionDelegate.actionKind) {
                        case "lock":  Session.lock();  break;
                        case "suspend":  Session.suspend();  break;
                        case "reboot":   Session.reboot();   break;
                        case "poweroff": Session.poweroff(); break;
                        }
                    }
                }
            }
        }
    }
}