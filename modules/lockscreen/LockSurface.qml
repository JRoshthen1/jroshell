import QtQuick
import QtQuick.Layouts
import "../common"

// LockSurface.qml
// The visible per-screen lock UI: clock + a single password field.
// State lives in LockContext so all screens stay in sync.
Rectangle {
    id: root

    required property LockContext context

    color: "#282828"

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 24

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDateTime(Time.now, "hh:mm")
            font.pixelSize: 96
            font.family: "BlexMono Nerd Font Mono, monospace"
            color: "#fbf1c7"
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDateTime(Time.now, "dddd, dd MMMM")
            font.pixelSize: 18
            font.family: "BlexMono Nerd Font Mono, monospace"
            color: "#a89984"
        }

        Rectangle {
            id: passwordField
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 24
            implicitWidth: 280
            implicitHeight: 44
            radius: 8
            color: "#3c3836"
            border.width: 1
            border.color: root.context.showFailure ? "#cc241d" : (passwordInput.activeFocus ? "#8ec07c" : "#504945")

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 8

                NerdIcon {
                    icon: ""
                    iconPixelSize: 14
                    color: "#a89984"
                }

                TextInput {
                    id: passwordInput
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    verticalAlignment: TextInput.AlignVCenter
                    font.pixelSize: 14
                    font.family: "BlexMono Nerd Font Mono, monospace"
                    color: "#ebdbb2"
                    echoMode: TextInput.Password
                    inputMethodHints: Qt.ImhSensitiveData
                    enabled: !root.context.unlockInProgress
                    focus: true
                    clip: true

                    onTextChanged: root.context.currentText = this.text;
                    onAccepted: root.context.tryUnlock();

                    Connections {
                        target: root.context
                        function onCurrentTextChanged() {
                            passwordInput.text = root.context.currentText;
                        }
                    }
                }
            }
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            visible: root.context.showFailure
            text: "Incorrect password"
            font.pixelSize: 12
            font.family: "BlexMono Nerd Font Mono, monospace"
            color: "#cc241d"
        }
    }
}
