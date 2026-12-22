pragma Singleton
import qs.modules.common
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

/**
 * Keep awake mirrors ~/.local/state/sleep-mode (single source of truth, written by sleep-toggle).
 */
Singleton {
    id: root

    readonly property string script: Quickshell.env("HOME") + "/.local/bin/sleep-toggle"
    readonly property string statePath: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/sleep-mode"

    property alias inhibit: idleInhibitor.enabled
    inhibit: false

    function toggleInhibit(active = null) {
        const next = (active === null) ? !root.inhibit : active;
        root.inhibit = next;
        setter.command = [root.script, "set", next ? "awake" : "normal"];
        setter.running = true;
    }

    FileView {
        path: root.statePath
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.inhibit = (text().trim() === "awake")
        onLoadFailed: root.inhibit = false
    }

    Process { id: setter }

    IdleInhibitor {
        id: idleInhibitor
        window: PanelWindow {
            // Inhibitor requires a "visible" surface
            implicitWidth: 0
            implicitHeight: 0
            color: "transparent"
            anchors {
                right: true
                bottom: true
            }
            mask: Region {
                item: null
            }
        }
    }
}
