-- Variáveis de ambiente (antes: configs/ENVariables.conf + SystemSettings.conf)

local env = {
    { "GDK_BACKEND", "wayland,x11,*" },
    { "QT_QPA_PLATFORM", "wayland;xcb" },
    { "CLUTTER_BACKEND", "wayland" },
    { "XDG_CURRENT_DESKTOP", "Hyprland" },
    { "XDG_SESSION_DESKTOP", "Hyprland" },
    { "XDG_SESSION_TYPE", "wayland" },
    { "QT_AUTO_SCREEN_SCALE_FACTOR", "1" },
    { "QT_WAYLAND_DISABLE_WINDOWDECORATION", "1" },
    { "QT_QPA_PLATFORMTHEME", "qt5ct" }, -- valor final que valia no .conf antigo
    { "QT_QUICK_CONTROLS_STYLE", "org.hyprland.style" },
    { "GDK_SCALE", "1" },
    { "QT_SCALE_FACTOR", "1" },
    { "HYPRCURSOR_THEME", "Bibata-Modern-Ice" },
    { "HYPRCURSOR_SIZE", "24" },
    { "MOZ_ENABLE_WAYLAND", "1" },
    { "ELECTRON_OZONE_PLATFORM_HINT", "auto" },

    -- NVIDIA
    { "LIBVA_DRIVER_NAME", "nvidia" },
    { "__GLX_VENDOR_LIBRARY_NAME", "nvidia" },
    { "NVD_BACKEND", "direct" },
    { "GSK_RENDERER", "ngl" },
}

for _, e in ipairs(env) do
    hl.env(e[1], e[2])
end
