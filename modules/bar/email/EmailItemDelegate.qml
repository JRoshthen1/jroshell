import QtQuick
import QtQuick.Layouts
import "../../../services"

// EmailItemDelegate.qml
// A single email entry in the popup list. Shows sender initial,
// sender name, subject, date, and signals click with the email id.
// Roles come from ListModel — access via model.roleName, not modelData.
Rectangle {
    id: delegateRoot

    height: 48
    color: mouseArea.containsMouse ? "#3c3836" : "transparent"

    signal emailClicked(string id)

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 6
        anchors.rightMargin: 6
        spacing: 8

        // Sender initial circle
        Rectangle {
            width: 30
            height: 30
            radius: 15
            color: "#458588"

            Text {
                anchors.centerIn: parent
                text: model.senderName.charAt(0).toUpperCase()
                font.pixelSize: 14
                font.bold: true
                color: "#ebdbb2"
            }
        }

        // Sender + subject + date
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Text {
                    text: model.senderName
                    font.pixelSize: 11
                    font.bold: true
                    color: "#ebdbb2"
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Text {
                    text: model.dateFormatted
                    font.pixelSize: 10
                    color: "#928374"
                }
            }

            Text {
                text: model.subject
                font.pixelSize: 11
                color: "#a89984"
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: delegateRoot.emailClicked(model.emailId)
    }
}