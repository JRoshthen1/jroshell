import QtQuick
import QtQuick.Layouts

// CalendarStrip.qml
// Simple relative-day view: lists `rangeDays` days before and after today
// in a scrollable strip, today highlighted. Not a full month grid — swap
// this component out for one later if a real calendar view is needed;
// DateTime.qml only depends on it filling the popup and taking `open`.
Item {
    id: root

    property int rangeDays: 14
    property bool open: false

    readonly property date today: new Date()

    onOpenChanged: if (open) list.positionViewAtIndex(root.rangeDays, ListView.Center)
    Component.onCompleted: list.positionViewAtIndex(root.rangeDays, ListView.Center)

    ListView {
        id: list
        anchors.fill: parent
        clip: true
        spacing: 2
        model: 2 * root.rangeDays + 1

        delegate: Rectangle {
            id: dayRow
            width: list.width
            height: 26
            radius: 4
            color: isToday ? "#3c3836" : "transparent"

            readonly property int offset: index - root.rangeDays
            readonly property date dayDate: {
                let d = new Date(root.today);
                d.setDate(d.getDate() + offset);
                return d;
            }
            readonly property bool isToday: offset === 0

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                spacing: 8

                Text {
                    text: Qt.formatDateTime(dayRow.dayDate, "ddd")
                    color: dayRow.isToday ? "#b8bb26" : "#a89984"
                    font.pixelSize: 12
                    font.bold: dayRow.isToday
                    Layout.preferredWidth: 32
                }

                Text {
                    text: Qt.formatDateTime(dayRow.dayDate, "dd.MM.yyyy")
                    color: dayRow.isToday ? "#fbf1c7" : "#d5c4a1"
                    font.pixelSize: 12
                    font.bold: dayRow.isToday
                    Layout.fillWidth: true
                }
            }
        }
    }
}
