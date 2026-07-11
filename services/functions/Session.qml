pragma Singleton
import Quickshell
import qs.services
import qs.modules.common
// from https://github.com/end-4/dots-hyprland GPL-3.0 license 

Singleton {
    id: root

    // The actual WlSessionLock lives in shell.qml, bound to this property.
    property bool locked: false

    function lock() {
        root.locked = true;
    }

    function suspend() {
        Quickshell.execDetached(["bash", "-c", "systemctl suspend || loginctl suspend"]);
    }

    function logout() {
        Quickshell.execDetached(["niri", "msg", "action", "quit"]);
    }

    // function hibernate() {
    //     Quickshell.execDetached(["bash", "-c", `systemctl hibernate || loginctl hibernate`]);
    // }

    function poweroff() {
        Quickshell.execDetached(["bash", "-c", `systemctl poweroff || loginctl poweroff`]);
    }

    function reboot() {
        Quickshell.execDetached(["bash", "-c", `reboot || loginctl reboot`]);
    }

    function rebootToFirmware() {
        Quickshell.execDetached(["bash", "-c", `systemctl reboot --firmware-setup || loginctl reboot --firmware-setup`]);
    }
}
