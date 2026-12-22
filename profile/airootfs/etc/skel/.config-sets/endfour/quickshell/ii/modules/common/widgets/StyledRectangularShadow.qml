import QtQuick
import QtQuick.Effects
import qs.modules.common

RectangularShadow {
    required property var target
    anchors.fill: target
    radius: target.radius
    blur: 2.0 * Appearance.sizes.elevationMargin
    offset: Qt.vector2d(0.0, 4.0)
    spread: 1
    color: Appearance.colors.colShadow
    cached: true
}
