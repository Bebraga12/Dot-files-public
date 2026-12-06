-- Aplicativos de inicialização (antes: exec-once em configs/Startup_Apps.conf,
-- UserConfigs/Startup_Apps.conf e hyprland.conf)

local v = require("./lua/vars")

local startup = {
    -- Script inicial do tema/wallpaper
    v.home .. "/.config/hypr/initial-boot.sh",

    -- Wallpaper
    "swww-daemon --format xrgb",
    [[sh -c 'sleep 1; if [ -f "$HOME/.config/hypr/wallpaper_effects/.wallpaper_current" ]; then swww img "$HOME/.config/hypr/wallpaper_effects/.wallpaper_current"; "$HOME/.config/hypr/scripts/WallustSwww.sh"; sleep 0.2; hyprctl reload; fi']],

    -- Ambiente / portal
    "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP",
    "systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP",
    "sleep 1 && systemctl --user reset-failed xdg-desktop-portal-hyprland && systemctl --user restart xdg-desktop-portal-hyprland xdg-desktop-portal",

    v.scriptsDir .. "/KeybindsLayoutInit.sh",
    v.scriptsDir .. "/Dropterminal.sh kitty &",
    v.scriptsDir .. "/Polkit.sh",

    -- Bandeja, notificações, barra
    "nm-applet --indicator",
    "nm-tray",
    "swaync",
    "GDK_BACKEND=wayland waybar",
    "qs -c overview",

    -- Clipboard
    "wl-paste --type text --watch cliphist store",
    "wl-paste --type image --watch cliphist store",

    -- Idle / luz noturna
    "hypridle",
    v.scriptsDir .. "/Hyprsunset.sh init",

    -- UserConfigs/Startup_Apps.conf
    v.UserScripts .. "/spotifast-anchor.sh",
}

hl.on("hyprland.start", function()
    for _, cmd in ipairs(startup) do
        hl.exec_cmd(cmd)
    end
end)
