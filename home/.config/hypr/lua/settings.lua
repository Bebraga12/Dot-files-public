-- Configurações do sistema (antes: configs/SystemSettings.conf)

local v = require("./lua/vars")
local u = require("./lua/bindutil")

hl.config({
    dwindle = {
        preserve_split       = true,
    },

    master = {
        new_status = "master",
        new_on_top = true,
        mfact      = 0.5,
    },

    general = {
        resize_on_border = true,
        layout           = "dwindle",
    },

    input = {
        kb_layout  = "br",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        repeat_rate        = 50,
        repeat_delay       = 300,
        sensitivity        = -0.8, -- sensibilidade do mouse
        numlock_by_default = true,
        left_handed        = false,
        follow_mouse       = 1,
        float_switch_override_focus = 0,

        touchpad = {
            disable_while_typing    = true,
            natural_scroll          = true,
            clickfinger_behavior    = false,
            middle_button_emulation = false,
            tap_to_click            = true,
            drag_lock               = 0,
        },

        touchdevice = {
            enabled = true,
        },

        tablet = {
            transform   = 0,
            left_handed = false,
        },
    },

    gestures = {
        workspace_swipe_distance           = 500,
        workspace_swipe_invert             = true,
        workspace_swipe_min_speed_to_force = 30,
        workspace_swipe_cancel_ratio       = 0.5,
        workspace_swipe_create_new         = true,
        workspace_swipe_forever            = true,
    },

    misc = {
        disable_hyprland_logo      = true,
        disable_splash_rendering   = true,
        vrr                        = 0,  -- 2 causava tela preta em fullscreen (monitor sem adaptive sync no DP)
        mouse_move_enables_dpms    = true,
        enable_swallow             = false,
        swallow_regex              = "^(kitty)$",
        focus_on_activate          = false,
        initial_workspace_tracking = 0,
        middle_click_paste         = false,
        enable_anr_dialog          = true,
        anr_missed_pings           = 15,
        allow_session_lock_restore = true,
    },

    binds = {
        workspace_back_and_forth = true,
        allow_workspace_cycles   = true,
        pass_mouse_when_bound    = false,
    },

    xwayland = {
        enabled            = true,
        force_zero_scaling = true,
    },

    render = {
        direct_scanout = 0,
        -- 1 (padrão) liga HDR sozinho em tela cheia -> o monitor AOC no DP
        -- entra em loop de modeset e fica preto. 0 = nunca troca para HDR.
        cm_auto_hdr    = 0,
    },

    cursor = {
        sync_gsettings_theme     = true,
        no_hardware_cursors      = 1,
        enable_hyprcursor        = true,
        warp_on_change_workspace = 0,
        no_warps                 = true,
    },
})

-- Gestos do touchpad
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 4, direction = "up", action = u.zoom(1.5) })
hl.gesture({ fingers = 4, direction = "down", action = u.zoom(1 / 1.5) })
hl.gesture({ fingers = 3, direction = "up", action = function()
    hl.exec_cmd(v.scriptsDir .. "/OverviewToggle.sh")
end })
