import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import "../common"
import "../../services"

// Mpris.qml
// Minimal media controls: previous / play-pause / next, plus a clickable
// title/artist that opens a popup with cover art and loop/shuffle options.
RowLayout {
    id: root

    property QtObject parentWindow: null
    readonly property bool popupOpen: PopupCoordinator.isOpen("mpris")

    implicitHeight: Config.barHeight
    spacing: 0
    visible: MprisController.activePlayer !== null

    function cycleLoop() {
        const s = MprisController.loopState;
        if (s === MprisLoopState.None) MprisController.setLoopState(MprisLoopState.Playlist);
        else if (s === MprisLoopState.Playlist) MprisController.setLoopState(MprisLoopState.Track);
        else MprisController.setLoopState(MprisLoopState.None);
    }

    BarButton {
        Layout.preferredHeight: Config.barHeight
        backgroundColor: "#3c3836"
        icon: "\uf048"
        iconColor: MprisController.canGoPrevious ? "#fbf1c7" : "#665c54"
        onClicked: MprisController.previous()
    }

    BarButton {
        Layout.preferredHeight: Config.barHeight
        backgroundColor: "#3c3836"
        icon: MprisController.isPlaying ? "\uf04c" : "\uf04b"
        iconColor: MprisController.isPlaying ? "#b8bb26" : "#fbf1c7"
        onClicked: MprisController.togglePlaying()
    }

    BarButton {
        id: trackBtn
        Layout.preferredHeight: Config.barHeight
        Layout.alignment: Qt.AlignVCenter
        backgroundColor: "#3c3836"
        maximumTextWidth: 160
        textColor: "#ebdbb2"
        text: [
            MprisController.activeTrack?.title,
            MprisController.activeTrack?.artist
        ].filter(s => s && s.length > 0).join(" - ")
        onClicked: PopupCoordinator.toggle("mpris")
    }

    BarButton {
        Layout.preferredHeight: Config.barHeight
        backgroundColor: "#3c3836"
        icon: "\uf051"
        iconColor: MprisController.canGoNext ? "#fbf1c7" : "#665c54"
        onClicked: MprisController.next()
    }

    PopupAnchor {
        source: trackBtn
        parentWindow: root.parentWindow
        open: root.popupOpen
        placement: "below-center"
        offsetX: 0
        offsetY: 4
        implicitWidth: 220
        implicitHeight: popupContent.implicitHeight + 20

        onDismissed: PopupCoordinator.close("mpris")

        ColumnLayout {
            id: popupContent
            anchors.fill: parent
            anchors.margins: 10
            spacing: 8

            Rectangle {
                id: coverArt
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 180
                Layout.preferredHeight: 180
                radius: 4
                color: "#3c3836"
                clip: true

                Image {
                    anchors.fill: parent
                    source: MprisController.activeTrack?.artUrl || ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    visible: !!MprisController.activeTrack?.artUrl
                }

                NerdIcon {
                    anchors.fill: parent
                    visible: !MprisController.activeTrack?.artUrl
                    icon: "\uf001"
                    iconPixelSize: 60
                    color: "#665c54"
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    Layout.fillWidth: true
                    text: MprisController.activeTrack?.title ?? ""
                    elide: Text.ElideRight
                    font.pixelSize: 13
                    font.bold: true
                    color: "#ebdbb2"
                }

                Text {
                    Layout.fillWidth: true
                    text: MprisController.activeTrack?.artist ?? ""
                    elide: Text.ElideRight
                    font.pixelSize: 12
                    color: "#d5c4a1"
                }

                Text {
                    Layout.fillWidth: true
                    visible: text.length > 0
                    text: MprisController.activeTrack?.album ?? ""
                    elide: Text.ElideRight
                    font.pixelSize: 11
                    color: "#a89984"
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignHCenter
                spacing: 8
                visible: MprisController.shuffleSupported || MprisController.loopSupported

                BarButton {
                    Layout.preferredHeight: 24
                    visible: MprisController.shuffleSupported
                    backgroundColor: "#3c3836"
                    icon: "\uf074"
                    iconColor: MprisController.hasShuffle ? "#b8bb26" : "#928374"
                    onClicked: MprisController.setShuffle(!MprisController.hasShuffle)
                }

                BarButton {
                    Layout.preferredHeight: 24
                    visible: MprisController.loopSupported
                    backgroundColor: "#3c3836"
                    icon: "\uf01e"
                    text: MprisController.loopState === MprisLoopState.Track ? "1" : ""
                    textColor: "#b8bb26"
                    iconColor: MprisController.loopState === MprisLoopState.None ? "#928374" : "#b8bb26"
                    onClicked: root.cycleLoop()
                }
            }
        }
    }
}
