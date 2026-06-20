pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell

Singleton {
    id: root

    // ──────────────────────────────────────────────
    // Nerd Font icons for window appIds
    // ──────────────────────────────────────────────
    // Keys matched case-insensitively via String.includes()
    // First match in iteration order wins; "" is the fallback.
    property var windowIcons: ({
        "":      "",
        "foot":  "\uf120",
        "codium":  "\uf372",
        "zen": "\uf26b",
    })

    // Layout constants shared across bar modules
    property int barHeight: 24
    property int minimapIconThreshold: 12
}
