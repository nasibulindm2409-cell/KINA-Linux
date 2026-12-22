import qs
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

// Small bottom-center pill shown when the laptop power mode changes.
// Triggered from ~/.local/bin/power-mode via:
//   qs -c ii ipc call powerModeOsd show <performance|silent|ai|balanced>
Scope {
    id: root

    property string mode: "balanced"
    property bool windowVisible: false
    property bool contentVisible: false

    readonly property int bottomMargin: 56
    readonly property var focusedScreen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name)

    readonly property var modeInfo: ({
        performance: {
            icon: "bolt",
            label: Translation.tr("Performance"),
            accent: Appearance.colors.colPrimary
        },
        silent: {
            icon: "bedtime",
            label: Translation.tr("Silent"),
            accent: Appearance.colors.colSecondary
        },
        ai: {
            icon: "memory",
            label: Translation.tr("Local AI"),
            accent: Appearance.colors.colTertiary
        },
        balanced: {
            icon: "balance",
            label: Translation.tr("Balanced"),
            accent: Appearance.colors.colOnLayer0
        }
    })
    readonly property var info: root.modeInfo[root.mode] ?? root.modeInfo.balanced

    function show(modeName) {
        if (!["performance", "silent", "ai", "balanced"].includes(modeName))
            modeName = "balanced";

        root.mode = modeName;
        hideTimer.stop();
        unloadTimer.stop();

        if (!root.windowVisible) {
            root.contentVisible = false;
            root.windowVisible = true;
            appearTimer.start();
        } else {
            root.contentVisible = true;
        }

        hideTimer.restart();
    }

    Timer {
        id: appearTimer
        interval: 16
        repeat: false
        onTriggered: root.contentVisible = true
    }

    Timer {
        id: hideTimer
        interval: 2200
        repeat: false
        onTriggered: root.contentVisible = false
    }

    Timer {
        id: unloadTimer
        interval: 220
        repeat: false
        onTriggered: root.windowVisible = false
    }

    Connections {
        target: root
        function onContentVisibleChanged() {
            if (!root.contentVisible)
                unloadTimer.restart();
        }
    }

    Loader {
        id: osdLoader
        active: root.windowVisible

        sourceComponent: PanelWindow {
            id: osdWindow
            color: "transparent"
            visible: true
            screen: root.focusedScreen

            WlrLayershell.namespace: "quickshell:powerModeOsd"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            anchors {
                bottom: true
                left: true
                right: true
            }

            implicitHeight: root.bottomMargin + contentItem.implicitHeight
            exclusionMode: ExclusionMode.Ignore
            exclusiveZone: 0

            mask: Region {
                item: root.contentVisible ? contentItem : null
            }

            Connections {
                target: root
                function onFocusedScreenChanged() {
                    osdWindow.screen = root.focusedScreen;
                }
            }

            Item {
                id: contentItem
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    bottom: parent.bottom
                    bottomMargin: root.bottomMargin
                }
                implicitWidth: pill.implicitWidth + Appearance.sizes.elevationMargin * 2
                implicitHeight: pill.implicitHeight + Appearance.sizes.elevationMargin * 2
                opacity: root.contentVisible ? 1 : 0

                transform: Translate {
                    y: root.contentVisible ? 0 : 20

                    Behavior on y {
                        NumberAnimation {
                            duration: root.contentVisible ? 280 : 180
                            easing.type: root.contentVisible ? Easing.OutCubic : Easing.InCubic
                        }
                    }
                }

                Behavior on opacity {
                    NumberAnimation {
                        duration: root.contentVisible ? 220 : 160
                        easing.type: Easing.OutCubic
                    }
                }

                StyledRectangularShadow {
                    target: pill
                }

                Rectangle {
                    id: pill
                    anchors.centerIn: parent
                    implicitWidth: pillRow.implicitWidth + 40
                    implicitHeight: 52
                    radius: height / 2
                    color: Appearance.colors.colLayer0
                    border.width: 1
                    border.color: ColorUtils.transparentize(root.info.accent, 0.65)

                    RowLayout {
                        id: pillRow
                        anchors.centerIn: parent
                        spacing: 10

                        MaterialSymbol {
                            text: root.info.icon
                            iconSize: 22
                            color: root.info.accent
                        }

                        StyledText {
                            text: root.info.label
                            color: Appearance.colors.colOnLayer0
                            font.pixelSize: Appearance.font.pixelSize.large
                            font.weight: Font.Medium
                        }
                    }
                }
            }
        }
    }

    IpcHandler {
        target: "powerModeOsd"

        function show(modeName: string): void {
            root.show(modeName);
        }

        function hide(): void {
            root.contentVisible = false;
            hideTimer.stop();
        }
    }
}
