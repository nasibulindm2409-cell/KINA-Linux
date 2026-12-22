import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell.Io
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import Quickshell.Hyprland

Scope { // Scope
    id: root
    property bool pinned: Config.options?.dock.pinnedOnStartup ?? false

    readonly property bool magnifyEnabled: Config.options?.dock.magnify ?? false
    readonly property real magnification: Math.max(1, Math.min(2.2, Config.options?.dock.magnification ?? 1.2))
    readonly property real iconSize: Config.options?.dock.iconSize ?? 42
    readonly property real headroom: magnifyEnabled ? Math.ceil((magnification - 1) * (iconSize + 14)) + 6 : 0
    readonly property real dockThickness: (Config.options?.dock.height ?? 70) + Appearance.sizes.elevationMargin + Appearance.sizes.hyprlandGapsOut

    Variants {
        // For each monitor
        model: Quickshell.screens

        PanelWindow {
            id: dockRoot
            // Window
            required property var modelData
            screen: modelData
            visible: !GlobalStates.screenLocked

            property bool reveal: root.pinned || (Config.options?.dock.hoverToReveal && dockMouseArea.containsMouse) || dockApps.requestDockShow

            anchors {
                bottom: true
                left: true
                right: true
            }

            exclusiveZone: root.pinned ? root.dockThickness - Appearance.sizes.elevationMargin : 0

            implicitWidth: dockBackground.implicitWidth
            WlrLayershell.namespace: "quickshell:dock"
            color: "transparent"

            implicitHeight: root.dockThickness + root.headroom

            readonly property bool magnifyHover: root.magnifyEnabled && dockMouseArea.containsMouse
            property real magnifyAmp: dockRoot.magnifyHover ? 1 : 0

            Behavior on magnifyAmp {
                NumberAnimation {
                    duration: 220
                    easing.type: Easing.OutCubic
                }
            }

            onMagnifyAmpChanged: {
                if (DockMagnify.window === dockRoot)
                    DockMagnify.amplitude = dockRoot.magnifyAmp;
            }

            function updatePointer(item, mouseX) {
                if (!root.magnifyEnabled)
                    return;
                DockMagnify.window = dockRoot;
                DockMagnify.amplitude = dockRoot.magnifyAmp;
                DockMagnify.pointer = item.mapToItem(null, mouseX, 0).x;
            }

            mask: Region {
                item: dockMouseArea
            }

            MouseArea {
                id: dockMouseArea
                height: parent.height
                anchors {
                    top: parent.top
                    topMargin: dockRoot.reveal ? 0 : Config.options?.dock.hoverToReveal ? (dockRoot.implicitHeight - Config.options.dock.hoverRegionHeight) : (dockRoot.implicitHeight + 1)
                    horizontalCenter: parent.horizontalCenter
                }
                width: implicitWidth
                implicitWidth: dockHoverRegion.implicitWidth + Appearance.sizes.elevationMargin * 2 + DockMagnify.totalExtra
                hoverEnabled: true

                onPositionChanged: mouse => dockRoot.updatePointer(dockMouseArea, mouse.x)
                onEntered: dockRoot.updatePointer(dockMouseArea, mouseX)
                onExited: {
                    if (DockMagnify.window === dockRoot)
                        DockMagnify.amplitude = 0;
                }

                Behavior on anchors.topMargin {
                    animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
                }

                Item {
                    id: dockHoverRegion
                    anchors.fill: parent
                    implicitWidth: dockBackground.implicitWidth + DockMagnify.totalExtra

                    Item { // Wrapper for the dock background
                        id: dockBackground
                        anchors {
                            bottom: parent.bottom
                            horizontalCenter: parent.horizontalCenter
                        }

                        width: implicitWidth
                        height: root.dockThickness
                        implicitWidth: dockRow.implicitWidth + 5 * 2

                        StyledRectangularShadow {
                            target: dockVisualBackground
                        }
                        GlassSurface { // The real rectangle that is visible
                            id: dockVisualBackground
                            property real margin: Appearance.sizes.elevationMargin
                            anchors.fill: parent
                            anchors.topMargin: Appearance.sizes.elevationMargin
                            anchors.bottomMargin: Appearance.sizes.hyprlandGapsOut
                            anchors.leftMargin: -DockMagnify.totalExtra / 2
                            anchors.rightMargin: -DockMagnify.totalExtra / 2
                            radius: Config.options?.dock.radius ?? 26
                            glassFill: LiquidGlass.panelMiddle
                            glassBorder: LiquidGlass.borderSubtle
                            glassSheen: false

                            // Specular glint: a soft top sheen plus a small
                            // diagonal streak. Kept inside the card so it does
                            // not need an expensive rounded-clip mask.
                            Rectangle {
                                anchors.fill: parent
                                radius: parent.radius
                                gradient: Gradient {
                                    GradientStop { position: 0.00; color: Qt.rgba(1, 1, 1, 0.20) }
                                    GradientStop { position: 0.16; color: Qt.rgba(1, 1, 1, 0.055) }
                                    GradientStop { position: 0.48; color: "transparent" }
                                    GradientStop { position: 1.00; color: "transparent" }
                                }
                            }

                            Rectangle {
                                anchors {
                                    top: parent.top
                                    left: parent.left
                                    right: parent.right
                                    topMargin: 1
                                    leftMargin: 14
                                    rightMargin: 14
                                }
                                height: 1
                                color: Qt.rgba(1, 1, 1, 0.22)
                            }

                            Rectangle {
                                width: parent.width * 0.34
                                height: parent.height * 0.34
                                x: parent.width * 0.14
                                y: parent.height * 0.08
                                rotation: -12
                                radius: height / 2
                                opacity: 0.55
                                gradient: Gradient {
                                    orientation: Gradient.Horizontal
                                    GradientStop { position: 0.0; color: "transparent" }
                                    GradientStop { position: 0.5; color: Qt.rgba(1, 1, 1, 0.16) }
                                    GradientStop { position: 1.0; color: "transparent" }
                                }
                            }
                        }

                        RowLayout {
                            id: dockRow
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: implicitWidth
                            spacing: 3
                            property real padding: 5

                            VerticalButtonGroup {
                                Layout.topMargin: Appearance.sizes.hyprlandGapsOut // why does this work
                                GroupButton {
                                    // Pin button
                                    baseWidth: 35
                                    baseHeight: 35
                                    clickedWidth: baseWidth
                                    clickedHeight: baseHeight + 20
                                    buttonRadius: Appearance.rounding.normal
                                    toggled: root.pinned
                                    onClicked: root.pinned = !root.pinned
                                    contentItem: MaterialSymbol {
                                        text: "keep"
                                        horizontalAlignment: Text.AlignHCenter
                                        iconSize: Appearance.font.pixelSize.larger
                                        color: root.pinned ? Appearance.m3colors.m3onPrimary : Appearance.colors.colOnLayer0
                                    }
                                }
                            }
                            DockSeparator {}
                            DockApps {
                                id: dockApps
                                buttonPadding: dockRow.padding
                            }
                            DockSeparator {}
                            DockButton {
                                Layout.fillHeight: true
                                onClicked: GlobalStates.overviewOpen = !GlobalStates.overviewOpen
                                topInset: Appearance.sizes.hyprlandGapsOut + dockRow.padding
                                bottomInset: Appearance.sizes.hyprlandGapsOut + dockRow.padding
                                contentItem: MaterialSymbol {
                                    anchors.fill: parent
                                    horizontalAlignment: Text.AlignHCenter
                                    font.pixelSize: parent.width / 2
                                    text: "apps"
                                    color: Appearance.colors.colOnLayer0
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
