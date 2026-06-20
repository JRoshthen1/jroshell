import QtQuick
import QtQuick.Controls
import "../../../services"

// EmailListView.qml
// Scrollable list of unread emails. Emits emailSelected when a row is tapped.
ListView {
    id: root

    signal emailSelected(string id, string subject, string senderName)

    model: EmailService.emails
    clip: true
    spacing: 0

    ScrollBar.vertical: ScrollBar {
        policy: ScrollBar.AsNeeded
    }

    // Empty state
    Text {
        anchors.centerIn: parent
        visible: !EmailService.loading
                 && root.count === 0
                 && EmailService.error === ""
        text: "No unread emails"
        font.pixelSize: 12
        color: "#928374"
    }

    delegate: EmailItemDelegate {
        implicitWidth: root.width
        onEmailClicked: (id) => root.emailSelected(id, model.subject, model.senderName)
    }
}