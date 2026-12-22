import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets

QuickToggleModel {
    id: root

    // Absolute path because the panel can be started with a minimal PATH.
    readonly property string script: "/home/dmitriy/.local/bin/power-mode"
    property string mode: "balanced"

    name: Translation.tr("Power mode")
    toggled: root.mode !== "balanced"
    icon: switch (root.mode) {
        case "performance": return "bolt"
        case "silent": return "bedtime"
        case "ai": return "memory"
        default: return "balance"
    }
    statusText: switch (root.mode) {
        case "performance": return Translation.tr("Performance")
        case "silent": return Translation.tr("Silent")
        case "ai": return Translation.tr("Local AI")
        default: return Translation.tr("Balanced")
    }

    mainAction: () => {
        if (switchProcess.running) return;
        switchProcess.running = true;
    }

    Process {
        id: readProcess
        command: [root.script, "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                const value = text.trim();
                if (["performance", "silent", "ai", "balanced"].includes(value))
                    root.mode = value;
            }
        }
    }

    Process {
        id: switchProcess
        command: [root.script, "cycle"]
        stderr: StdioCollector {
            id: switchError
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0) {
                if (!readProcess.running) readProcess.running = true;
            } else {
                console.warn("power-mode cycle failed:", exitCode, switchError.text);
                Quickshell.execDetached(["notify-send", "-a", "Power mode",
                    Translation.tr("Could not switch power mode"),
                    Translation.tr("Run once in a terminal:\nsudo ~/.local/bin/power-mode-setup"),
                ]);
            }
        }
    }

    // Keep the tile in sync if the mode is changed from a script or keybind.
    Timer {
        interval: 15000
        running: true
        repeat: true
        onTriggered: if (!readProcess.running) readProcess.running = true
    }

    Component.onCompleted: readProcess.running = true

    tooltipText: Translation.tr("Power mode: Performance → Silent → Local AI\nClick to switch (Super+Alt+P or Alt+F7)")
}
