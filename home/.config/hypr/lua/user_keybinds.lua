-- Seus atalhos personalizados (antes: UserConfigs/UserKeybinds.conf)

local v    = require("./lua/vars")
local u    = require("./lua/bindutil")
local bind = u.bind
local exec = u.exec
local dsp  = hl.dsp
local M    = v.mainMod
local US   = v.UserScripts

local terminal    = "kitty"
local fileManager = "dolphin"
local menu        = "rofi -show drun"
local pushStep    = 25

bind(M, "Q", "terminal", exec(terminal))
bind(M, "E", "file manager", exec(fileManager))
bind(M, "Space", "app launcher", exec(menu))
bind(M, "V", "vivaldi", exec("vivaldi --ozone-platform=wayland"))
bind(M .. " SHIFT", "V", "clipboard history", exec(v.scriptsDir .. "/ClipManager.sh"))
bind(M, "W", "close active window", dsp.window.close())
bind(M, "M", "exit Hyprland", dsp.exit())
bind(M, "C", "toggle floating", dsp.window.float({ action = "toggle" }))
bind(M, "F", "fullscreen", dsp.window.fullscreen())
bind(M, "Escape", "toggle/restart waybar", exec("pkill -SIGUSR1 waybar || GDK_BACKEND=wayland waybar"))
bind(M, "P", "pseudo", dsp.window.pseudo())
bind(M, "D", "toggle split", dsp.layout("togglesplit"))

-- SUPER+SHIFT+setas: mover janela | SUPER+ALT+setas: redimensionar
bind(M .. " SHIFT", "left", "move window left", dsp.window.move({ direction = "left" }))
bind(M .. " SHIFT", "right", "move window right", dsp.window.move({ direction = "right" }))
bind(M .. " SHIFT", "up", "move window up", dsp.window.move({ direction = "up" }))
bind(M .. " SHIFT", "down", "move window down", dsp.window.move({ direction = "down" }))

bind(M .. " ALT", "left", "resize left", dsp.window.resize({ x = -pushStep, y = 0, relative = true }), { repeating = true })
bind(M .. " ALT", "right", "resize right", dsp.window.resize({ x = pushStep, y = 0, relative = true }), { repeating = true })
bind(M .. " ALT", "up", "resize up", dsp.window.resize({ x = 0, y = -pushStep, relative = true }), { repeating = true })
bind(M .. " ALT", "down", "resize down", dsp.window.resize({ x = 0, y = pushStep, relative = true }), { repeating = true })

-- Screenshot de área para ~/Imagens/prints
bind(M, "S", "screenshot (area) to ~/Imagens/prints",
    exec([[grim -g "$(slurp)" - | tee "$HOME/Imagens/prints/screenshot-$(date +'%Y-%m-%d-%H%M%S').png" | wl-copy]]))

bind(M .. " ALT", "W", "select wallpaper", exec(US .. "/WallpaperSelect.sh"))
bind(M .. " CTRL", "W", "wallpaper effects", exec(US .. "/WallpaperEffects.sh"))

bind("CTRL", "M", "spotifast winamp", exec(US .. "/spotifast-winamp.sh"), { non_consuming = true })

-- Flutuar + fixar (aperte de novo para soltar)
bind(M .. " SHIFT", "C", "float + pin", function()
    hl.dispatch(dsp.window.float({ action = "enable" }))
    hl.dispatch(dsp.window.pin())
end)

bind("", "F8", "Beam Eye Tracker", dsp.global("Beam Eye Tracker Demo:0"))
