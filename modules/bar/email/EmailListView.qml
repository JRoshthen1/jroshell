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
    Column {
        anchors.centerIn: parent
        spacing: 8
        visible: !EmailService.loading
                 && root.count === 0
                 && EmailService.error === ""

        Image {
            anchors.horizontalCenter: parent.horizontalCenter
            source: "../../../assets/empty-mail.svg"
            // SVGs rasterize at their native viewBox size unless told otherwise;
            // sourceSize sets the actual raster resolution so it stays crisp
            sourceSize: Qt.size(64, 64)
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "No unread emails"
            font.pixelSize: 12
            color: "#928374"
        }
    }

    delegate: EmailItemDelegate {
        implicitWidth: root.width
        onEmailClicked: (id) => root.emailSelected(id, model.subject, model.senderName)
    }
}