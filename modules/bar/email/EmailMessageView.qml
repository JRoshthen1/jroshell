import QtQuick
import QtQuick.Controls
import "../../../services"

// EmailMessageView.qml
// Read-only, selectable plain-text preview of an email body.
// Subject line sits above the scroll area.
Item {
    id: root

    property string subject: ""

    // Subject line
    Text {
        id: subjectLabel
        anchors { top: parent.top; left: parent.left; right: parent.right; leftMargin: 2 }
        text: root.subject
        font.pixelSize: 11
        color: "#a89984"
        elide: Text.ElideRight
    }

    ScrollView {
        anchors { top: subjectLabel.bottom; topMargin: 4; left: parent.left; right: parent.right; bottom: parent.bottom }
        clip: true
        contentWidth: availableWidth

        TextEdit {
            width: parent.width
            text: EmailService.previewLoading ? "Loading…" : EmailService.previewText
            font.pixelSize: 13
            font.family: "BlexMono Nerd Font Mono, monospace"
            color: EmailService.previewLoading ? "#928374" : "#ebdbb2"
            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
            selectByMouse: true
            readOnly: true
            selectionColor: "#458588"
            selectedTextColor: "#ebdbb2"
        }
    }
}