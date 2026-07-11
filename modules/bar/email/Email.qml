import QtQuick
import QtQuick.Layouts
import "../../common"
import "../../../services"

// Email.qml
// Bar button + popup shell. Owns view-state ("list" | "message") and
// delegates all rendering to the sub-components.
RowLayout {
    id: root

    implicitHeight: Config.barHeight
    spacing: 0

    property QtObject parentWindow: null
    readonly property bool popupOpen: PopupCoordinator.isOpen("email")

    // ── View state ─────────────────────────────────
    property string view: "list"
    property string selectedSubject: ""
    property string selectedSender: ""

    function _openMessage(id, subject, senderName) {
        root.selectedSubject = subject;
        root.selectedSender  = senderName;
        root.view = "message";
        EmailService.fetchPreview(id);
    }

    function _backToList() {
        root.view = "list";
        EmailService.clearPreview();
    }

    onPopupOpenChanged: {
        if (!popupOpen) _backToList();
    }

    // ── Bar button ─────────────────────────────────
    BarButton {
        id: emailBtn
        Layout.preferredHeight: Config.barHeight
        backgroundColor: "#3c3836"
        icon: "\uf42f"
        badgeCount: EmailService.unreadCount
        iconColor: EmailService.unreadCount > 0 ? "#fabd2f" : "#fbf1c7"
        textPixelSize: 18
        onClicked: PopupCoordinator.toggle("email")
    }

    // ── Popup ──────────────────────────────────────
    PopupAnchor {
        source: emailBtn
        parentWindow: root.parentWindow
        open: root.popupOpen
        placement: "below-right"
        offsetX: 0
        offsetY: 4
        implicitWidth: 380
        implicitHeight: root.view === "list"
            ? (emailListView.count === 0
                ? 168
                : Math.min(emailListView.count * 48 + 48, 400))
            : 440

        onDismissed: PopupCoordinator.close("email")

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 4

            EmailHeader {
                Layout.fillWidth: true
                view: root.view
                senderName: root.selectedSender
                onBackClicked: root._backToList()
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: "#504945"
            }

            EmailListView {
                id: emailListView
                visible: root.view === "list"
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredHeight: count === 0 ? 120 : Math.min(count * 48, 340)
                onEmailSelected: (id, subject, senderName) =>
                    root._openMessage(id, subject, senderName)
            }

            EmailMessageView {
                visible: root.view === "message"
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredHeight: 370
                subject: root.selectedSubject
            }
        }
    }
}