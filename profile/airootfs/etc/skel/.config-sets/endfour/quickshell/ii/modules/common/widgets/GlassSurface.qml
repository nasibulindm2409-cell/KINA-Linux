import qs.modules.common
import QtQuick

/**
 * A translucent "liquid glass" card.
 *
 * It is made of three stacked rectangles:
 *  1. a soft violet fill (semi transparent, so the compositor blur shows through),
 *  2. a specular sheen that fades out towards the bottom,
 *  3. a thin light border that gives the glass its edge.
 *
 * Set @p glass to false to get a completely transparent surface.
 */
Rectangle {
    id: root

    property bool glass: true
    property color glassFill: LiquidGlass.cardFill
    property color glassBorder: LiquidGlass.borderSubtle
    property bool glassSheen: true

    color: "transparent"

    // Fill
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        visible: root.glass
        color: root.glassFill
    }

    // Specular highlight coming from the top
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        visible: root.glass && root.glassSheen
        gradient: Gradient {
            GradientStop { position: 0.0; color: LiquidGlass.sheenTop }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    // Hairline border (last, so that it is not covered by the fill)
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        visible: root.glass
        color: "transparent"
        border.width: 1
        border.color: root.glassBorder
    }
}
