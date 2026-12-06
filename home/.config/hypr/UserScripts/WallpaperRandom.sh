#!/usr/bin/env bash
# Script for Random Wallpaper ( CTRL ALT W)

wallDIR="$HOME/Pictures/wallpapers"
SCRIPTSDIR="$HOME/.config/hypr/scripts"

# Buscando imagens na pasta
PICS=($(find -L ${wallDIR} -type f \( -name "*.jpg" -o -name "*.jpeg" -o -name "*.png" -o -name "*.pnm" -o -name "*.tga" -o -name "*.tiff" -o -name "*.webp" -o -name "*.bmp" -o -name "*.farbfeld" -o -name "*.gif" \)))
RANDOMPICS=${PICS[ $RANDOM % ${#PICS[@]} ]}

# Configuração da transição
FPS=30
TYPE="random"
DURATION=1
BEZIER=".43,1.19,1,.4"
SWWW_PARAMS="--transition-fps $FPS --transition-type $TYPE --transition-duration $DURATION --transition-bezier $BEZIER"

# Verifica se o swww está rodando, se não, inicia
swww query || swww-daemon --format xrgb

# --- AQUI ESTÁ A MUDANÇA ---
# Loop que pega o nome de CADA monitor e força a MESMA imagem neles
for monitor in $(hyprctl monitors | grep Monitor | awk '{print $2}'); do
    swww img -o $monitor "${RANDOMPICS}" $SWWW_PARAMS
done
# ---------------------------

# Gera as cores baseadas no novo wallpaper (Wallust/Pywal)
"$SCRIPTSDIR/WallustSwww.sh"
"$SCRIPTSDIR/VivaldiTheme.sh" "${RANDOMPICS}" &

# Atualiza a Waybar e outros componentes
sleep 2
"$SCRIPTSDIR/Refresh.sh"