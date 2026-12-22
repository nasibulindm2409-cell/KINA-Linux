-- KINA live: отдельная минимальная сессия Hyprland ТОЛЬКО для live-ISO.
-- Показывает waybar + обои и запускает установщик Calamares.

-- Наборы endfour / aw1ks и i3 не затрагиваются.
local home = os.getenv("HOME") or "/home/live"
local wallpaper = home .. "/Themes_wall/blue.jpg"
local scripts = "/usr/share/kina-live"
local mod = "SUPER"

hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = "1",
})

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")


hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 2,
    },
    misc = {
        disable_hyprland_logo = true,
    },
    input = {
        kb_layout = "us,ru",
        kb_options = "grp:alt_shift_toggle",
    },
})

hl.on("hyprland.start", function()

    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    hl.exec_cmd("dunst")
    hl.exec_cmd("waybar")
    hl.exec_cmd("nm-applet")
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Ice 20")
    hl.exec_cmd("awww-daemon --namespace wayland-1 > /dev/null 2>&1")
    hl.exec_cmd("bash " .. scripts .. "/set-wallpaper.sh " .. wallpaper)
    hl.exec_cmd("bash " .. scripts .. "/start-calamares.sh")
end)

hl.bind(mod .. " + Return", hl.dsp.exec_cmd("kitty"))
hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + SHIFT + R", hl.dsp.exec_cmd("bash " .. scripts .. "/start-calamares.sh"))
