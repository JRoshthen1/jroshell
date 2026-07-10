pragma Singleton
import QtQuick
import Quickshell

// Time.qml
// Wraps Quickshell's SystemClock so bar modules can bind to formatted
// time/date strings without each owning a Timer.
Singleton {
    id: root

    readonly property date now: clock.date
    readonly property string time: Qt.formatDateTime(clock.date, "dd.MM ddd hh:mm")

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
