#!/usr/bin/env bash
# Clipboard Manager. This script uses cliphist, rofi, and wl-copy.
# Personalizado: miniaturas de imagens, grade de imagens (Ctrl+I) e colar automático.

# Variables
rofi_theme="$HOME/.config/rofi/config-clipboard.rasi"
msg='👀 CTRL DEL = apagar item   ALT DEL = apagar tudo   CTRL I = grade de imagens'
msg_grid='🖼️ CTRL I = voltar à lista   CTRL DEL = apagar imagem'
grid_theme='
window { width: 70%; }
listview { columns: 4; lines: 2; spacing: 12px; fixed-height: true; }
element { orientation: vertical; children: [ element-icon ]; padding: 8px; }
element-icon { size: 220px; margin: 0px; }
'

# Check if rofi is already running
if pidof rofi > /dev/null; then
  pkill rofi
fi

# Gera miniaturas das imagens e passa como ícone pro rofi
thumb_dir="${XDG_CACHE_HOME:-$HOME/.cache}/cliphist-thumbs"
mkdir -p "$thumb_dir"
img_re='^([0-9]+)[[:space:]]+\[\[ binary data .*(png|jpg|jpeg|bmp|webp|gif)'

# $1 = "images" para listar só imagens
clip_list() {
    cliphist list | while IFS= read -r line; do
        if [[ "$line" =~ $img_re ]]; then
            thumb="$thumb_dir/${BASH_REMATCH[1]}.png"
            [[ -s "$thumb" ]] || cliphist decode <<<"$line" | magick - -thumbnail 400x400 "$thumb" 2>/dev/null
            printf '%s\0icon\x1f%s\n' "$line" "$thumb"
        elif [[ "$1" != images ]]; then
            printf '%s\n' "$line"
        fi
    done
}

# Copia e cola automaticamente na janela ativa (igual Win+V)
paste_entry() {
    cliphist decode <<<"$1" | wl-copy
    if command -v wtype >/dev/null; then
        sleep 0.2
        class=$(hyprctl activewindow -j | jq -r '.class // ""')
        case "${class,,}" in
            *kitty*|*alacritty*|*foot*|*wezterm*|*konsole*|*terminal*|*ghostty*)
                wtype -M ctrl -M shift v -m shift -m ctrl ;;
            *)
                wtype -M ctrl v -m ctrl ;;
        esac
    fi
}

mode=list
while true; do
    if [[ $mode == grid ]]; then
        result=$(
            rofi -i -dmenu -show-icons \
                -kb-custom-1 "Control-Delete" \
                -kb-custom-3 "Control-i" \
                -config "$rofi_theme" -theme-str "$grid_theme" \
                -mesg "$msg_grid" < <(clip_list images)
        )
    else
        result=$(
            rofi -i -dmenu -show-icons \
                -kb-custom-1 "Control-Delete" \
                -kb-custom-2 "Alt-Delete" \
                -kb-custom-3 "Control-i" \
                -config "$rofi_theme" \
                -mesg "$msg" < <(clip_list)
        )
    fi

    case "$?" in
        1)
            exit
            ;;
        0)
            [[ -z "$result" ]] && continue
            paste_entry "$result"
            exit
            ;;
        10)
            cliphist delete <<<"$result"
            ;;
        11)
            cliphist wipe; rm -f "$thumb_dir"/*.png
            ;;
        12)
            [[ $mode == grid ]] && mode=list || mode=grid
            ;;
    esac
done
