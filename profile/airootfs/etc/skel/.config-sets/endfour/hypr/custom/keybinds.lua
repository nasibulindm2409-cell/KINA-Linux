hl.bind("CTRL+SUPER+ALT+Slash", hl.dsp.exec_cmd("xdg-open ~/.config/hypr/custom/keybinds.lua"), {description = "Edit user keybinds"} )

--# Apps
hl.bind("SUPER + U", hl.dsp.exec_cmd("chromium"), { description = "App: Chromium" })
hl.bind("SUPER + Y", hl.dsp.exec_cmd("AyuGram"), { description = "App: AyuGram Desktop" })
hl.bind("SUPER + H", hl.dsp.exec_cmd("nekobox"), { description = "App: NekoBox" })


--# Open search/overview only on a bare SUPER press.
--# The default binds toggle it on every SUPER release (even after a combo), so
--# remove them and use a modifier-release bind instead: Hyprland fires a
--# release-only keysym bind only when the modifier was not part of a combo.
hl.unbind("SUPER + SUPER_L")
hl.unbind("SUPER + SUPER_R")
hl.bind("Super_L", hl.dsp.exec_cmd("qs -c $qsConfig ipc call search toggle || pkill fuzzel || fuzzel"),
    { release = true, description = "Shell: Toggle overview (bare SUPER)" })
hl.bind("Super_R", hl.dsp.exec_cmd("qs -c $qsConfig ipc call search toggle || pkill fuzzel || fuzzel"),
    { release = true })

--# Wallpaper toggle
hl.bind("SUPER + SHIFT + W", hl.dsp.exec_cmd("$HOME/.config/hypr/custom/scripts/wallpaper-toggle.sh"), { description = "Wallpaper: Cycle violet/Arctic/Horison/forest" })

--# Sleep toggle
hl.bind("SUPER + X", hl.dsp.exec_cmd("/home/dmitriy/.local/bin/sleep-toggle toggle"), { description = "Sleep: toggle mode" })
hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd("/home/dmitriy/.local/bin/sleep-toggle suspend"), { locked = true })

--# Power modes: performance -> silent -> local AI
hl.bind("SUPER + ALT + P", hl.dsp.exec_cmd("/home/dmitriy/.local/bin/power-mode cycle"), { description = "Power: cycle Performance/Silent/Local AI" })
hl.bind("ALT + F7", hl.dsp.exec_cmd("/home/dmitriy/.local/bin/power-mode cycle"), { description = "Power: cycle Performance/Silent/Local AI" })

--# Config set switch
hl.bind("SUPER + CTRL + SHIFT + ALT + BackSpace", hl.dsp.exec_cmd("/home/dmitriy/.local/bin/session-menu"), { description = "Switch config set" })

--# Switch to i3
hl.bind("SUPER + F10", hl.dsp.exec_cmd("/home/dmitriy/.local/bin/switch-session i3"), { description = "Session: Switch to i3" })
