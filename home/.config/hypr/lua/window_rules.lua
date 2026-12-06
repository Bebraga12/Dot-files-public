-- Regras de janela (antes: configs/WindowRules.conf, UserConfigs/WindowRules.conf
-- e a regra de Picture-in-Picture do hyprland.conf)

local function rule(match, effects)
    effects.match = match
    hl.window_rule(effects)
end

local function tag(t, match, extra)
    local e = extra or {}
    e.tag = "+" .. t
    rule(match, e)
end

-- TAGS ----------------------------------------------------------------------
tag("browser", { class = "^([Gg]oogle-chrome(-beta|-dev|-unstable)?)$" })
tag("browser", { class = "^(chrome-.+-Default)$" })
tag("browser", { class = "^([Cc]hromium)$" })
tag("browser", { class = "^([Mm]icrosoft-edge(-stable|-beta|-dev|-unstable))$" })
tag("browser", { class = "^([Tt]horium-browser|[Cc]achy-browser)$" })
tag("browser", { class = "^(zen-alpha|zen)$" })
tag("notif", { class = "^(swaync-control-center|swaync-notification-window|swaync-client|class)$" })
tag("Cheat", { title = "^(Quick Cheat Sheet)$" })
tag("QSettings", { title = "^(Hyprland Settings)$" })
tag("Settings-Apps", { class = "^(nwg-displays|nwg-look)$" })
tag("terminal", { class = "^(Alacritty|kitty|kitty-dropterm)$" })
tag("email", { class = "^([Tt]hunderbird|org.gnome.Evolution)$" })
tag("email", { class = "^(eu.betterbird.Betterbird)$" })
tag("projects", { class = "^(codium|codium-url-handler|VSCodium)$" })
tag("projects", { class = "^(VSCode|code|code-url-handler)$" })
tag("projects", { class = "^(jetbrains-.+)$" })
tag("screenshare", { class = "^(com.obsproject.Studio)$" })
tag("im", { class = "^([Dd]iscord|[Ww]ebCord|[Vv]esktop)$" })
tag("im", { class = "^([Ff]erdium)$" }, { center = true, float = true, size = "(monitor_w*0.6) (monitor_h*0.7)" })
tag("im", { class = "^([Ww]hatsapp-for-linux)$" })
tag("im", { class = "^(ZapZap|com.rtosta.zapzap)$" })
tag("im", { class = "^(org.telegram.desktop|io.github.tdesktop_x64.TDesktop)$" })
tag("im", { class = "^(teams-for-linux)$" })
tag("im", { class = "^(im.riot.Riot|Element)$" })
tag("games", { class = "^(gamescope)$" })
tag("games", { class = "^(steam_app_\\d+)$" })
tag("gamestore", { class = "^([Ss]team)$" })
tag("gamestore", { title = "^([Ll]utris)$" })
tag("gamestore", { class = "^(com.heroicgameslauncher.hgl)$" })
tag("file-manager", { class = "^([Tt]hunar|org.gnome.Nautilus|[Pp]cmanfm-qt)$" })
tag("file-manager", { class = "^(app.drey.Warp)$" })
tag("wallpaper", { class = "^([Ww]aytrogen)$" })
tag("multimedia", { class = "^([Aa]udacious)$" })
tag("multimedia_video", { class = "^([Mm]pv|vlc)$" })
tag("settings", { title = "^(ROG Control)$" }, { center = true })
tag("settings", { class = "^(wihotspot(-gui)?)$" })
tag("settings", { class = "^([Bb]aobab|org.gnome.[Bb]aobab)$" })
tag("settings", { class = "^(gnome-disks|wihotspot(-gui)?)$" })
tag("settings", { title = "(Kvantum Manager)" })
tag("settings", { class = "^(file-roller|org.gnome.FileRoller)$" })
tag("settings", { class = "^(nm-applet|nm-connection-editor|blueman-manager)$" })
tag("settings", { class = "^(pavucontrol|org.pulseaudio.pavucontrol|com.saivert.pwvucontrol)$" }, { center = true })
tag("settings", { class = "^(qt5ct|qt6ct|[Yy]ad)$" })
tag("settings", { class = "(xdg-desktop-portal-gtk)" })
tag("settings", { class = "^(org.kde.polkit-kde-authentication-agent-1)$" })
tag("settings", { class = "^([Rr]ofi)$" })
tag("viewer", { class = "^(gnome-system-monitor|org.gnome.SystemMonitor|io.missioncenter.MissionCenter)$" })
tag("viewer", { class = "^(evince)$" })
tag("viewer", { class = "^(eog|org.gnome.Loupe)$" })

-- REGRAS --------------------------------------------------------------------
rule({ tag = "multimedia_video*" }, { no_blur = true, opacity = "1.0" })
rule({ tag = "Cheat*" }, { center = true, float = true, size = "(monitor_w*0.65) (monitor_h*0.9)" })
rule({ class = "([Tt]hunar)", title = "negative:(.*[Tt]hunar.*)" }, { center = true, float = true })
rule({ tag = "Settings-Apps*" }, { center = true, float = true })
rule({ title = "^(Keybindings)$" }, { center = true })
rule({ class = "^([Ww]hatsapp-for-linux|ZapZap|com.rtosta.zapzap)$" }, { center = true, size = "(monitor_w*0.6) (monitor_h*0.7)" })
rule({ title = "^(Picture-in-Picture)$" }, {
    move = "((monitor_w*0.72)) ((monitor_h*0.07))", float = true, pin = true, keep_aspect_ratio = true,
})
rule({ fullscreen = true }, { idle_inhibit = "fullscreen" })
rule({ tag = "wallpaper*" }, { float = true, opacity = "0.9 0.7", size = "(monitor_w*0.7) (monitor_h*0.7)" })
rule({ tag = "settings*" }, { float = true, opacity = "0.8 0.7", size = "(monitor_w*0.7) (monitor_h*0.7)" })
rule({ tag = "viewer*" }, { float = true, opacity = "0.82 0.75" })
rule({ class = "([Zz]oom|onedriver|onedriver-launcher)$" }, { float = true })
rule({ class = "(org.gnome.Calculator)", title = "(Calculator)" }, { float = true })
rule({ class = "^(mpv|com.github.rafostar.Clapper)$" }, { float = true })
rule({ class = "^([Qq]alculate-gtk)$" }, { float = true })
rule({ title = "^(Authentication Required)$" }, { float = true, center = true })
rule({ class = "(codium|codium-url-handler|VSCodium)", title = "negative:(.*codium.*|.*VSCodium.*)" }, { float = true })
rule({ class = "^(com.heroicgameslauncher.hgl)$", title = "negative:(Heroic Games Launcher)" }, { float = true })
rule({ class = "^([Ss]team)$", title = "negative:^([Ss]team)$" }, { float = true })
rule({ title = "^(Add Folder to Workspace)$" }, { float = true, size = "(monitor_w*0.7) (monitor_h*0.6)", center = true })
rule({ title = "^(Save As)$" }, { float = true, size = "(monitor_w*0.7) (monitor_h*0.6)", center = true })
rule({ initial_title = "(Open Files)" }, { float = true, size = "(monitor_w*0.7) (monitor_h*0.6)", center = true })
-- Seletores de arquivo (Vivaldi/Chromium/GTK): flutuando, tamanho fixo e no meio da tela
rule({ title = "^(Select a file.*|Open File.*|Save File.*|Select.*[Ff]older.*|Choose.*[Ff]ile.*|Abrir.*|Salvar.*|Selecionar.*)$" },
    { float = true, size = "(monitor_w*0.6) (monitor_h*0.6)", center = true })

-- Opacidade
rule({ tag = "browser*" }, { opacity = "0.99 0.8" })
rule({ tag = "projects*" }, { opacity = "0.9 0.8" })
rule({ tag = "im*" }, { opacity = "0.94 0.86" })
rule({ tag = "multimedia*" }, { opacity = "0.94 0.86" })
rule({ tag = "file-manager*" }, { opacity = "0.9 0.8" })
rule({ tag = "terminal*" }, { opacity = "0.9 0.7" })
rule({ class = "^(gedit|org.gnome.TextEditor|mousepad)$" }, { opacity = "0.8 0.7" })
rule({ class = "^(deluge)$" }, { opacity = "0.9 0.8" })
rule({ class = "^(seahorse)$" }, { opacity = "0.9 0.8" })

rule({ tag = "games*" }, { no_blur = true, fullscreen = true })
rule({ class = "^(jetbrains-*)" }, { no_initial_focus = true })
rule({ title = "^(wind.*)$" }, { no_initial_focus = true })

-- USUÁRIO (antes: UserConfigs/WindowRules.conf) -----------------------------
-- Obs.: as linhas "windowrulev" do arquivo antigo eram inválidas (o Hyprland
-- nunca as aplicou), por isso não foram convertidas.
rule({ class = "^(spotifast)$" }, { suppress_event = "maximize", border_size = 0, rounding = 0, no_shadow = true })
rule({ class = "^([Mm]pv|vlc|org.videolan.VLC)$" }, { no_blur = true, opacity = "1.0 override 1.0 override 1.0 override" })

-- Picture in picture (antes: final do hyprland.conf)
rule({ title = "(Picture in picture)" }, {
    float = true, pin = true,
    move = "((monitor_w*0.72)) ((monitor_h*0.72))",
    size = "(monitor_w*0.25) (monitor_h*0.25)",
    border_size = 0, keep_aspect_ratio = true,
})

-- PiP sempre 100% opaco (fica por último para vencer a regra de opacidade do browser)
rule({ title = "^([Pp]icture[- ]in[- ][Pp]icture)$" }, {
    no_blur = true, opacity = "1.0 override 1.0 override 1.0 override",
})

-- Seletores de arquivo (portal GTK e diálogos do Vivaldi/Chromium): sempre 100% opacos e no meio
rule({ class = "(xdg-desktop-portal-gtk)" }, {
    center = true, no_blur = true, opacity = "1.0 override 1.0 override 1.0 override",
})
rule({ title = "^(Select a file.*|Open File.*|Save File.*|Select.*[Ff]older.*|Choose.*[Ff]ile.*|Abrir.*|Salvar.*|Selecionar.*)$" }, {
    center = true, no_blur = true, opacity = "1.0 override 1.0 override 1.0 override",
})
