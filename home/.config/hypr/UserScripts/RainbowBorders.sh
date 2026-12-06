#!/usr/bin/env bash
# for rainbow borders animation

function random_hex() {
    random_hex=("'rgb($(openssl rand -hex 3))'")
    echo $random_hex
}

# rainbow colors only for active window
colors=""; for i in $(seq 10); do colors+="$(random_hex),"; done
hyprctl eval "hl.config({ general = { col = { active_border = { colors = { ${colors%,} }, angle = 270 } } } })"

# rainbow colors for inactive window (uncomment to take effect)
#hyprctl keyword general:col.inactive_border $(random_hex) $(random_hex) $(random_hex) $(random_hex) $(random_hex) $(random_hex) $(random_hex) $(random_hex) $(random_hex) $(random_hex) 270deg