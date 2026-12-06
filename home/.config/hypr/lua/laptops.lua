-- Notebook (antes: configs/Laptops.conf)

local v    = require("./lua/vars")
local u    = require("./lua/bindutil")
local bind = u.bind
local exec = u.exec
local M    = v.mainMod
local S    = v.scriptsDir

bind("", "xf86KbdBrightnessDown", "keyboard brightness down", exec(S .. "/BrightnessKbd.sh --dec"), { repeating = true })
bind("", "xf86KbdBrightnessUp", "keyboard brightness up", exec(S .. "/BrightnessKbd.sh --inc"), { repeating = true })
bind("", "xf86Launch1", "ROG control center", exec("rog-control-center"))
bind("", "xf86Launch3", "keyboard RGB profile", exec("asusctl led-mode -n"))
bind("", "xf86Launch4", "fan profile", exec("asusctl profile -n"))
bind("", "xf86MonBrightnessDown", "brightness down", exec(S .. "/Brightness.sh --dec"), { repeating = true })
bind("", "xf86MonBrightnessUp", "brightness up", exec(S .. "/Brightness.sh --inc"), { repeating = true })
bind("", "xf86TouchpadToggle", "toggle touchpad", exec(S .. "/TouchPad.sh"))

bind(M, "F6", "screenshot", exec(S .. "/ScreenShot.sh --now"))
bind(M .. " SHIFT", "F6", "screenshot (area)", exec(S .. "/ScreenShot.sh --area"))
bind(M .. " CTRL", "F6", "screenshot (5s)", exec(S .. "/ScreenShot.sh --in5"))
bind(M .. " ALT", "F6", "screenshot (10s)", exec(S .. "/ScreenShot.sh --in10"))
bind("ALT", "F6", "screenshot (active window)", exec(S .. "/ScreenShot.sh --active"))

-- Touchpad (o TouchPad.sh alterna isso via "hyprctl eval")
hl.device({
    name    = "asue1209:00-04f3:319f-touchpad",
    enabled = true,
})
