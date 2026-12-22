import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts

RippleButton {
    id: button
    property string day
    property int isToday
    property bool bold

    Layout.fillWidth: false
    Layout.fillHeight: false
    implicitWidth: 38;
    implicitHeight: 38;

    toggled: (isToday == 1)
    buttonRadius: Appearance.rounding.small

    // Glass look: the button itself has no solid fill
    colBackground: "transparent"
    colBackgroundHover: LiquidGlass.withAlpha("#FFFFFF", 0.08)
    colBackgroundToggled: "transparent"
    colBackgroundToggledHover: LiquidGlass.withAlpha("#FFFFFF", 0.08)
    colRipple: LiquidGlass.withAlpha("#FFFFFF", 0.12)
    colRippleToggled: LiquidGlass.withAlpha("#FFFFFF", 0.20)

    // Accent pill for today, drawn below the label
    Rectangle {
        z: -1
        anchors.fill: parent
        radius: Appearance.rounding.full
        visible: button.isToday == 1
        gradient: Gradient {
            GradientStop { position: 0.0; color: LiquidGlass.accentGradientTop }
            GradientStop { position: 1.0; color: LiquidGlass.accentGradientBottom }
        }
    }

    contentItem: StyledText {
        anchors.fill: parent
        text: day
        horizontalAlignment: Text.AlignHCenter
        font.weight: bold ? Font.DemiBold : Font.Normal
        color: (isToday == 1) ? LiquidGlass.textOnAccent :
            (isToday == 0) ? LiquidGlass.textPrimary :
            LiquidGlass.textMuted

        Behavior on color {
            animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this)
        }
    }
}
