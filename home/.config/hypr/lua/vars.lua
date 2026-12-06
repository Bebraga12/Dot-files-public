-- Variáveis compartilhadas (antes: $mainMod, $scriptsDir, 01-UserDefaults.conf)

local home = os.getenv("HOME")

return {
    mainMod       = "SUPER",
    home          = home,
    scriptsDir    = home .. "/.config/hypr/scripts",
    UserScripts   = home .. "/.config/hypr/UserScripts",
    UserConfigs   = home .. "/.config/hypr/UserConfigs",

    -- 01-UserDefaults
    edit          = os.getenv("EDITOR") or "code",
    term          = "kitty",
    files         = "dolphin",
    Search_Engine = "https://www.google.com/search?q={}",
}
