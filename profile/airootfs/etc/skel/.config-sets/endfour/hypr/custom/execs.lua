hl.on("hyprland.start", function ()
--     hl.exec_cmd("kdeconnectd")
--     hl.exec_cmd("kdeconnect-indicator")
    -- Polkit agent: needed for the pkexec fallback of the power-mode toggle
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    -- Hiddify VPN: прокси 127.0.0.1:12334 для sing-box tun0
    -- hl.exec_cmd("/home/dmitriy/.local/bin/Hiddify.AppImage")
end)
hl.on("hyprland.start", function ()
    hl.exec_cmd("~/.local/bin/kina-live-autostart")
end)


-- KINA: тёмная тема Illogical Impulse при первом запуске
hl.on("hyprland.start", function ()
    hl.exec_cmd("bash $HOME/.config/hypr/custom/scripts/kina-first-dark.sh")
end)
