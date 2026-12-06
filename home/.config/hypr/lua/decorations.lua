-- Decoração (antes: UserConfigs/UserDecorations.conf)
-- As cores vêm do wallust (wallust/wallust-hyprland.conf), que continua sendo
-- gerado normalmente quando você troca de wallpaper.

local compat = require("./lua/compat")
local c = compat.vars(os.getenv("HOME") .. "/.config/hypr/wallust/wallust-hyprland.conf")

local function col(name, fallback)
    return c[name] or fallback
end

hl.config({
    general = {
        border_size = 4,
        gaps_in     = 2,
        gaps_out    = 4,
        col = {
            active_border   = "rgba(ffffff66)",
            inactive_border = col("color1", "rgba(595959aa)"),
        },
    },

    decoration = {
        rounding           = 10,
        active_opacity     = 0.9,
        inactive_opacity   = 0.9,
        fullscreen_opacity = 1.0,
        dim_inactive       = true,
        dim_strength       = 0.1,
        dim_special        = 0.8,

        shadow = {
            enabled        = false,
            range          = 4,
            render_power   = 3,
            color          = col("color12", "rgba(1a1a1aee)"),
            color_inactive = col("color10", "rgba(1a1a1aee)"),
        },

        blur = {
            enabled  = true,
            size     = 1,
            passes   = 1,
            vibrancy = 0.1696,
        },
    },

    group = {
        col = {
            border_active = col("color15", "rgba(ffffffff)"),
        },
        groupbar = {
            col = {
                active = col("color0", "rgba(434342ff)"),
            },
        },
    },
})
