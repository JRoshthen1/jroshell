import QtQuick
import QtQuick.Layouts
import "../../../services"

// EmailHeader.qml
// Header row for the email popup. Handles back navigation in message view,
// shows the correct title, a loading spinner, and errors in list view.
RowLayout {
    id: root

    property string view: "list"
    property string senderName: ""

    signal backClicked()

    height: 24
    spacing: 6

    // Back button — message view only
    Rectangle {
        visible: root.view === "message"
        implicitWidth: 22
        implicitHeight: 22
        radius: 3
        color: backArea.containsMouse ? "#504945" : "#3c3836"

        Text {
            anchors.centerIn: parent
            text: "\uf060"
            font.family: "BlexMono Nerd Font Mono, monospace"
            font.pixelSize: 13
            color: "#ebdbb2"
        }

        MouseArea {
            id: backArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.backClicked()
        }
    }

    // Title: "Unread Emails" in list view, sender name in message view
    Text {
        text: root.view === "list" ? "Unread Emails" : root.senderName
        font.pixelSize: 14
        font.bold: true
        color: "#ebdbb2"
        elide: Text.ElideRight
        Layout.fillWidth: true
    }

    // Loading spinner
    Text {
        visible: root.view === "list" ? EmailService.loading : EmailService.previewLoading
        text: "\uf1ce"
        font.family: "BlexMono Nerd Font Mono, monospace"
        font.pixelSize: 14
        color: "#fabd2f"
    }

    // Error indicator — list view only
    Text {
        visible: root.view === "list" && EmailService.error !== ""
        text: "\uf071 " + EmailService.error
        font.pixelSize: 10
        color: "#fb4934"
        elide: Text.ElideRight
        Layout.maximumWidth: 200
    }
}