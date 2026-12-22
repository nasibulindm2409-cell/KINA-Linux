pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

/**
 * Liquid Glass palette for the ii system menu (right sidebar).
 *
 * How the real blur works here:
 *  - Hyprland blurs everything that sits below a layer surface (see
 *    ~/.config/hypr/hyprland/rules.lua, namespace "quickshell:sidebarRight",
 *    blur = true + ignore_alpha = 0.55).
 *  - A fragment of the menu is only blurred when its alpha is HIGHER than
 *    "ignore_alpha", and the blurred wallpaper is then mixed into the
 *    fragment: result = (1 - alpha) * blurredBackdrop + alpha^2 * ownColor.
 *  - Therefore every surface below has to keep an alpha above that threshold,
 *    otherwise it would simply stay transparent without any blur.
 *
 * That is why the panel alphas live here: they are the single knob that
 * decides how much of the blurred wallpaper is visible through the glass.
 */
Singleton {
    id: root

    // ---- Panel (the big glass sheet) -------------------------------------
    // Alphas must stay above the compositor threshold (0.55).
    readonly property real panelAlphaTop: 0.60
    readonly property real panelAlphaMiddle: 0.65
    readonly property real panelAlphaBottom: 0.74

    readonly property color panelTop: Qt.rgba(0.105, 0.072, 0.165, panelAlphaTop)
    readonly property color panelMiddle: Qt.rgba(0.075, 0.050, 0.120, panelAlphaMiddle)
    readonly property color panelBottom: Qt.rgba(0.045, 0.030, 0.080, panelAlphaBottom)

    // ---- Cards (quick settings, notifications, calendar) -----------------
    // A light violet wash: stacked on top of the dark panel it reads as
    // frosted glass and is clearly lighter than the panel itself.
    readonly property color cardFill: Qt.rgba(0.82, 0.75, 1.0, 0.10)
    readonly property color cardFillHover: Qt.rgba(0.86, 0.80, 1.0, 0.16)
    readonly property color cardFillActive: Qt.rgba(0.90, 0.85, 1.0, 0.22)

    // ---- Tiles (individual quick toggle buttons) -------------------------
    readonly property color tileFill: Qt.rgba(1, 1, 1, 0.09)
    readonly property color tileFillHover: Qt.rgba(1, 1, 1, 0.15)
    readonly property color tileFillActive: Qt.rgba(1, 1, 1, 0.21)

    // ---- Borders ----------------------------------------------------------
    readonly property color borderStrong: Qt.rgba(1, 1, 1, 0.22)
    readonly property color borderSubtle: Qt.rgba(1, 1, 1, 0.11)
    readonly property color borderAccent: Qt.rgba(0.85, 0.62, 1, 0.45)

    // ---- Specular sheen ---------------------------------------------------
    readonly property color sheenTop: Qt.rgba(1, 1, 1, 0.075)
    readonly property color sheenStrong: Qt.rgba(1, 1, 1, 0.16)

    // ---- Accents (pink / magenta / lilac) ---------------------------------
    readonly property color accentPink: "#F7A8D9"
    readonly property color accentMagenta: "#E879F9"
    readonly property color accentPurple: "#B388FF"
    readonly property color accentLilac: "#DCC0FF"
    readonly property color accentGradientTop: accentPink
    readonly property color accentGradientBottom: accentPurple

    // ---- Text -------------------------------------------------------------
    readonly property color textPrimary: "#F3ECFF"
    readonly property color textSecondary: "#C6B5DC"
    readonly property color textMuted: "#9B8CB2"
    readonly property color textOnAccent: "#2A0F3E"

    // ---- Helpers ----------------------------------------------------------
    /**
     * Returns @p color with the given opacity (0 - 1).
     */
    function withAlpha(color, alpha) {
        const c = Qt.color(color);
        return Qt.rgba(c.r, c.g, c.b, alpha);
    }
}
