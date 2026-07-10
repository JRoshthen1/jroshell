pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "../common"
import "../../services"
import "../../services/functions"

RowLayout {
    id: root

    implicitHeight: Config.barHeight
    spacing: 0

    property QtObject parentWindow: null
    property bool popupOpen: false


    // ── Bar button ─────────────────────────────────
    BarButton {
        id: powermenuBtn
        Layout.preferredHeight: Config.barHeight
        backgroundColor: "#3c3836"
        icon: ""
        textPixelSize: 14
        onClicked: root.popupOpen = !root.popupOpen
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
        implicitHeight: 150
        onDismissed: root.popupOpen = false

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 4

            // show power options
            ListView {
                id: powerOptionsList
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 2
                clip: true

                model: ListModel {
                    ListElement { label: "Suspend";  icon: ""; action: "suspend" }
                    ListElement { label: "Reboot";   icon: ""; action: "reboot" }
                    ListElement { label: "Shutdown"; icon: ""; action: "poweroff" }
                }

                delegate: Rectangle {
                    id: optionDelegate
                    required property string label
                    required property string icon
                    required property string action

                    width: powerOptionsList.width
                    height: 36
                    radius: 4
                    color: optionMouseArea.containsMouse ? "#3c3836" : "transparent"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        spacing: 8

                        NerdIcon {
                            icon: optionDelegate.icon
                            color: "#ebdbb2"
                        }

                        Text {
                            text: optionDelegate.label
                            font.pixelSize: 12
                            color: "#ebdbb2"
                            Layout.fillWidth: true
                        }
                    }

                    MouseArea {
                        id: optionMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.popupOpen = false;
                            switch (optionDelegate.action) {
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
}