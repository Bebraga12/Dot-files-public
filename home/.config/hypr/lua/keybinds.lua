-- Atalhos padrão (antes: configs/Keybinds.conf)
--
-- Atalhos que o UserKeybinds.conf antigo removia com "unbind" foram omitidos
-- aqui (SUPER+Q/W/E/S/SPACE/D/Escape/P/M, SUPER+SHIFT+setas, SUPER+ALT+setas).
-- As versões personalizadas estão em lua/user_keybinds.lua.

local v      = require("./lua/vars")
local u      = require("./lua/bindutil")
local bind   = u.bind
local exec   = u.exec
local dsp    = hl.dsp
local M      = v.mainMod
local S, US  = v.scriptsDir, v.UserScripts

-- Aplicativos / menus -------------------------------------------------------
bind(M, "B", "open default browser", exec('xdg-open "https://"'))
bind(M, "A", "desktop overview", exec(S .. "/OverviewToggle.sh"))
bind(M, "Return", "Open terminal", exec(v.term))
bind(M, "H", "help / cheat sheet", exec(S .. "/KeyHints.sh"))
bind(M .. " ALT", "R", "refresh bar and menus", exec(S .. "/Refresh.sh"))
bind(M .. " ALT", "E", "emoji menu", exec(S .. "/RofiEmoji.sh"))
bind(M .. " CTRL", "S", "window switcher", exec("rofi -show window"))
bind(M .. " ALT", "O", "toggle blur", exec(S .. "/ChangeBlur.sh"))
bind(M .. " SHIFT", "G", "toggle game mode", exec(S .. "/GameMode.sh"))
bind(M .. " ALT", "L", "toggle master/dwindle layout", exec(S .. "/ChangeLayout.sh"))
-- movido para SUPER+SHIFT+V em user_keybinds.lua
bind(M .. " CTRL", "R", "rofi theme selector", exec(S .. "/RofiThemeSelector.sh"))
bind(M .. " CTRL SHIFT", "R", "rofi theme selector (modified)", exec("pkill rofi || true && " .. S .. "/RofiThemeSelector-modified.sh"))

-- Janelas -------------------------------------------------------------------
bind(M .. " SHIFT", "F", "fullscreen", dsp.window.fullscreen())
bind(M .. " CTRL", "F", "maximize window", dsp.window.fullscreen({ mode = "maximized" }))
bind(M .. " ALT", "SPACE", "Float all windows", function()
    local ws = hl.get_active_workspace()
    if not ws then return end
    for _, w in ipairs(hl.get_workspace_windows(ws) or {}) do
        hl.dispatch(dsp.window.float({ action = "toggle", window = w }))
    end
end)
bind(M .. " SHIFT", "Return", "DropDown terminal", exec(S .. "/Dropterminal.sh " .. v.term))

-- Zoom do cursor
bind(M .. " ALT", "mouse_down", "zoom in", u.zoom(2.0))
bind(M .. " ALT", "mouse_up", "zoom out", u.zoom(0.5))

-- Waybar / temas / wallpaper ------------------------------------------------
bind(M .. " CTRL ALT", "B", "toggle waybar on/off", exec("pkill -SIGUSR1 waybar"))
bind(M .. " ALT", "B", "waybar layout menu", exec(S .. "/WaybarLayout.sh"))
bind(M, "N", "toggle night light", exec(S .. "/Hyprsunset.sh toggle"))
bind(M .. " SHIFT", "W", "wallpaper effects", exec(US .. "/WallpaperEffects.sh"))
bind("CTRL ALT", "W", "random wallpaper", exec(US .. "/WallpaperRandom.sh"))
bind(M .. " CTRL", "O", "toggle active window opacity", dsp.window.set_prop({ prop = "opaque", value = "toggle" }))
bind(M .. " SHIFT", "K", "search keybinds", exec(S .. "/KeyBinds.sh"))
bind(M .. " SHIFT", "A", "animations menu", exec(S .. "/Animations.sh"))
bind(M .. " SHIFT", "O", "change oh-my-zsh theme", exec(US .. "/ZshChangeTheme.sh"))

-- Layout de teclado (modificador + tecla modificadora)
bind("ALT", "SHIFT_L", "switch keyboard layout globally", exec(S .. "/SwitchKeyboardLayout.sh"), { locked = true, non_consuming = true })
bind("SHIFT", "ALT_L", "switch keyboard layout per-window", exec(S .. "/Per-Window-Layout-Switch.sh"), { locked = true, non_consuming = true })

bind(M .. " ALT", "C", "calculator", exec(US .. "/RofiCalc.sh"))

-- Workspaces entre monitores
bind(M .. " CTRL", "F9", "move workspace to left monitor", dsp.workspace.move({ monitor = "l" }))
bind(M .. " CTRL", "F10", "move workspace to right monitor", dsp.workspace.move({ monitor = "r" }))
bind(M .. " CTRL", "F11", "move workspace to up monitor", dsp.workspace.move({ monitor = "u" }))
bind(M .. " CTRL", "F12", "move workspace to down monitor", dsp.workspace.move({ monitor = "d" }))

-- Sessão --------------------------------------------------------------------
bind("CTRL ALT", "Delete", "exit Hyprland", dsp.exit())
bind(M .. " SHIFT", "Q", "Terminate active process", exec(S .. "/KillActiveProcess.sh"))
bind("CTRL ALT", "L", "lock screen", exec(S .. "/LockScreen.sh"))
bind("CTRL ALT", "P", "powermenu", exec(S .. "/Wlogout.sh"))
bind(M .. " SHIFT", "N", "notification panel", exec("swaync-client -t -sw"))
bind(M .. " SHIFT", "E", "Quick settings menu", exec(S .. "/Quick_Settings.sh"))

-- Layout master/dwindle -----------------------------------------------------
bind(M .. " CTRL", "D", "remove master", dsp.layout("removemaster"))
bind(M, "I", "add master", dsp.layout("addmaster"))
bind(M .. " CTRL", "Return", "swap with master", dsp.layout("swapwithmaster"))
bind(M .. " SHIFT", "I", "toggle split (dwindle)", dsp.layout("togglesplit"))

-- Antes em scripts/KeybindsLayoutInit.sh (que usava "hyprctl keyword")
bind(M, "J", "cycle next window", dsp.window.cycle_next())
bind(M, "K", "cycle previous window", dsp.window.cycle_next({ next = false }))

bind("ALT", "tab", "cycle next window", dsp.window.cycle_next())
bind("ALT", "tab", "bring active to top", dsp.window.bring_to_top())

-- Teclas multimídia ---------------------------------------------------------
bind("", "xf86audioraisevolume", "volume up", exec(S .. "/Volume.sh --inc"), { locked = true, repeating = true })
bind("", "xf86audiolowervolume", "volume down", exec(S .. "/Volume.sh --dec"), { locked = true, repeating = true })
bind("", "xf86AudioMicMute", "toggle mic mute", exec(S .. "/Volume.sh --toggle-mic"), { locked = true })
bind("", "xf86audiomute", "toggle mute", exec(S .. "/Volume.sh --toggle"), { locked = true })
bind("", "xf86Sleep", "sleep", exec("systemctl suspend"), { locked = true })
bind("", "xf86Rfkill", "airplane mode", exec(S .. "/AirplaneMode.sh"), { locked = true })
bind("", "xf86AudioPause", "pause", exec(S .. "/MediaCtrl.sh --pause"), { locked = true })
bind("", "xf86AudioPlay", "play", exec(S .. "/MediaCtrl.sh --pause"), { locked = true })
bind("", "xf86AudioNext", "next track", exec(S .. "/MediaCtrl.sh --nxt"), { locked = true })
bind("", "xf86AudioPrev", "previous track", exec(S .. "/MediaCtrl.sh --prv"), { locked = true })
bind("", "xf86audiostop", "stop", exec(S .. "/MediaCtrl.sh --stop"), { locked = true })

-- Screenshots ---------------------------------------------------------------
bind(M, "Print", "screenshot now", exec(S .. "/ScreenShot.sh --now"))
bind(M .. " SHIFT", "Print", "screenshot (area)", exec(S .. "/ScreenShot.sh --area"))
bind(M .. " CTRL", "Print", "screenshot in 5s", exec(S .. "/ScreenShot.sh --in5"))
bind(M .. " CTRL SHIFT", "Print", "screenshot in 10s", exec(S .. "/ScreenShot.sh --in10"))
bind("ALT", "Print", "screenshot active window", exec(S .. "/ScreenShot.sh --active"))
bind(M .. " SHIFT", "S", "screenshot (swappy)", exec(S .. "/ScreenShot.sh --swappy"))

-- Mover / trocar janelas ----------------------------------------------------
for key, dir in pairs({ left = "left", right = "right", up = "up", down = "down" }) do
    bind(M .. " CTRL", key, "move window " .. dir, dsp.window.move({ direction = dir }))
    bind(M, key, "focus " .. dir, dsp.focus({ direction = dir }))
end

-- Grupos --------------------------------------------------------------------
bind(M, "G", "toggle group", dsp.group.toggle())
bind(M, "Tab", "Change Group Forward", dsp.group.next())
bind(M .. " CTRL", "tab", "change active in group", dsp.group.next())
bind(M .. " SHIFT", "Tab", "Change Group Back", dsp.group.prev())
bind(M .. " CTRL", "K", "Move left into group", dsp.window.move({ into_group = "left" }))
bind(M .. " CTRL", "L", "Move Right into group", dsp.window.move({ into_group = "right" }))
bind(M .. " CTRL", "H", "Move active out of group", dsp.window.move({ out_of_group = true }))

-- Workspaces ----------------------------------------------------------------
bind(M, "tab", "next workspace", dsp.focus({ workspace = "m+1" }))
bind(M .. " SHIFT", "tab", "previous workspace", dsp.focus({ workspace = "m-1" }))

bind(M .. " SHIFT", "U", "move to special workspace", dsp.window.move({ workspace = "special" }))
bind(M, "U", "toggle special workspace", dsp.workspace.toggle_special())

-- code:10..19 = teclas 1..0 (independente do layout do teclado)
for i = 1, 10 do
    local code = "code:" .. (9 + i)
    bind(M, code, "workspace " .. i, dsp.focus({ workspace = tostring(i) }))
    bind(M .. " SHIFT", code, "move to workspace " .. i, dsp.window.move({ workspace = tostring(i) }))
    bind(M .. " CTRL", code, "move silently to workspace " .. i, dsp.window.move({ workspace = tostring(i), follow = false }))
end

bind(M .. " SHIFT", "bracketleft", "move to previous workspace", dsp.window.move({ workspace = "-1" }))
bind(M .. " SHIFT", "bracketright", "move to next workspace", dsp.window.move({ workspace = "+1" }))
bind(M .. " CTRL", "bracketleft", "move silently to previous workspace", dsp.window.move({ workspace = "-1", follow = false }))
bind(M .. " CTRL", "bracketright", "move silently to next workspace", dsp.window.move({ workspace = "+1", follow = false }))

bind(M, "mouse_down", "next workspace", dsp.focus({ workspace = "e+1" }))
bind(M, "mouse_up", "previous workspace", dsp.focus({ workspace = "e-1" }))
bind(M, "period", "next workspace", dsp.focus({ workspace = "e+1" }))
bind(M, "comma", "previous workspace", dsp.focus({ workspace = "e-1" }))

-- Mouse
bind(M, "mouse:272", "move window", dsp.window.drag(), { mouse = true })
bind(M, "mouse:273", "resize window", dsp.window.resize(), { mouse = true })
