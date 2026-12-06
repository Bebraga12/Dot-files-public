-- ============================================================
-- Configuração principal do Hyprland (Lua, Hyprland >= 0.57)
-- Convertida do hyprland.conf em 2026-11-12.
-- Wiki: https://wiki.hypr.land/
--
-- Os módulos ficam em ~/.config/hypr/lua/. Os arquivos .conf antigos
-- (configs/, UserConfigs/) NÃO são mais lidos pelo Hyprland, exceto:
--   * UserConfigs/UserAnimations.conf  (escrito pelo Animations.sh)
--   * wallust/wallust-hyprland.conf    (escrito pelo wallust)
-- que são lidos por lua/compat.lua.
-- ============================================================

local compat = require("./lua/compat")
local home   = os.getenv("HOME")

-- Variáveis de ambiente
require("./lua/env")

-- Aplicativos de inicialização (exec-once)
require("./lua/startup")

-- Atalhos padrão
require("./lua/keybinds")

-- Notebook
require("./lua/laptops")

-- Regras de janelas
require("./lua/window_rules")

-- Configurações do sistema (input, misc, gestos, cursor...)
require("./lua/settings")

-- Decoração (cores do wallust)
require("./lua/decorations")

-- Animações (preset escolhido pelo SUPER+SHIFT+A / Animations.sh)
compat.load_animations(home .. "/.config/hypr/UserConfigs/UserAnimations.conf")

-- Seus atalhos personalizados
require("./lua/user_keybinds")

-- Monitores (gerado pelo nwg-displays)
--   DP-1:     AOC 27G4, 1920x1080 @ 180 Hz, principal
--   HDMI-A-1: AOC 2050, 1600x900 @ 60 Hz, à direita
require("./monitors")
