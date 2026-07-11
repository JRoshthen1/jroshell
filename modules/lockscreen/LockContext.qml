import QtQuick
import Quickshell
import Quickshell.Services.Pam

// LockContext.qml
// Shared unlock state so every WlSessionLockSurface (one per screen) binds
// to the same in-progress attempt. Adapted from quickshell-examples/.
Scope {
    id: root

    signal unlocked()

    property string currentText: ""
    property bool unlockInProgress: false
    property bool showFailure: false

    onCurrentTextChanged: root.showFailure = false

    function tryUnlock() {
        if (root.currentText === "") return;

        root.unlockInProgress = true;
        pam.start();
    }

    PamContext {
        id: pam

        // Dedicated config so the lockscreen doesn't inherit unrelated
        // rules from the system's default pam service.
        configDirectory: "pam"
        config: "password.conf"

        onPamMessage: {
            if (this.responseRequired) this.respond(root.currentText);
        }

        onCompleted: result => {
            if (result === PamResult.Success) {
                root.unlocked();
            } else {
                root.currentText = "";
                root.showFailure = true;
            }
            root.unlockInProgress = false;
        }
    }
}
