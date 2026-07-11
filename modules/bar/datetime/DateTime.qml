import QtQuick
import QtQuick.Layouts
import "../../common"
import "../../../services"

// DateTime.qml
// Bar button showing time (hh:mm) and date (dd.MM.yyyy). Click opens a
// popup with a scrollable strip of nearby days (see CalendarStrip).
RowLayout {
    id: root

    implicitHeight: Config.barHeight
    spacing: 0

    property QtObject parentWindow: null
    readonly property bool popupOpen: PopupCoordinator.isOpen("datetime")

    // ── Bar button ─────────────────────────────────
    BarButton {
        id: dtBtn
        Layout.preferredHeight: Config.barHeight
        text: Time.time
        textPixelSize: 13
        iconColor: "#fbf1c7"
        textColor: "#8ec07c"
        backgroundColor: "#3c3836"
        onClicked: PopupCoordinator.toggle("datetime")
    }

    // ── Popup ──────────────────────────────────────
    PopupAnchor {
        source: dtBtn
        parentWindow: root.parentWindow
        open: root.popupOpen
        placement: "below-right"
        offsetX: 0
        offsetY: 4
        implicitWidth: 220
        implicitHeight: 320

        onDismissed: PopupCoordinator.close("datetime")

        CalendarStrip {
            anchors.fill: parent
            anchors.margins: 8
            open: root.popupOpen
        }
    }
}
