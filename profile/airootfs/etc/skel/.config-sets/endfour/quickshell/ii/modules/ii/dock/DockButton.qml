import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts

RippleButton {
    id: root

    property bool magnifiable: false
    property int magnifyId: -1
    readonly property var magnifyValue: root.magnifyId >= 0 ? (DockMagnify.values[root.magnifyId] ?? null) : null
    readonly property bool magnifyActive: (Config.options?.dock.magnify ?? false) && root.magnifiable

    Layout.fillHeight: true
    Layout.topMargin: Appearance.sizes.elevationMargin - Appearance.sizes.hyprlandGapsOut
    implicitWidth: implicitHeight - topInset - bottomInset
    buttonRadius: Appearance.rounding.normal

    background.implicitHeight: 50

    transformOrigin: Item.Bottom
    scale: root.magnifyActive && root.magnifyValue ? root.magnifyValue.scale : 1
    z: root.magnifyActive && root.magnifyValue ? root.magnifyValue.scale : 0

    Behavior on scale {
        SpringAnimation {
            spring: 3.4
            damping: 0.38
            mass: 0.75
            epsilon: 0.005
        }
    }

    transform: Translate {
        x: root.magnifyActive && root.magnifyValue ? root.magnifyValue.shift : 0
        Behavior on x {
            SpringAnimation {
                spring: 3.4
                damping: 0.42
                mass: 0.75
                epsilon: 0.005
            }
        }
    }

    Component.onCompleted: {
        if (root.magnifiable)
            root.magnifyId = DockMagnify.register(root);
    }
    Component.onDestruction: DockMagnify.unregister(root.magnifyId)
}
