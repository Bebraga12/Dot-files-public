#!/bin/bash

# --- 1. Configuração de Pastas (Baseado no seu script original) ---
BASE_DIR="$HOME/Pictures/wallpapers/Dynamic-Wallpapers"
DARK_DIR="$BASE_DIR/Dark"
LIGHT_DIR="$BASE_DIR/Light"

# Arquivo que guarda o estado
MODE_FILE="$HOME/.cache/.theme_mode"

# --- 2. Verifica o modo atual e define o próximo ---
if [ ! -f "$MODE_FILE" ]; then echo "Light" > "$MODE_FILE"; fi
CURRENT_MODE=$(cat "$MODE_FILE")

if [ "$CURRENT_MODE" == "Light" ]; then
    NEXT_MODE="Dark"
    TARGET_DIR="$DARK_DIR"
    WAL_FLAGS=""                 # Sem flag = Dark theme no Pywal
    GTK_THEME="prefer-dark"      # Avisa o Dolphin/GTK para ficar escuro
else
    NEXT_MODE="Light"
    TARGET_DIR="$LIGHT_DIR"
    WAL_FLAGS="-l"               # Flag -l = Light theme no Pywal
    GTK_THEME="prefer-light"     # Avisa o Dolphin/GTK para ficar claro
fi

# --- 3. Seleciona um Wallpaper Aleatório da pasta certa ---
# Se a pasta não existir ou estiver vazia, usa o diretório atual como fallback
if [ -d "$TARGET_DIR" ]; then
    RANDOM_WALL=$(find "$TARGET_DIR" -type f \( -iname "*.jpg" -o -iname "*.png" \) | shuf -n 1)
else
    # Fallback se as pastas Dynamic-Wallpapers não existirem
    RANDOM_WALL=$(find "$HOME/Pictures/wallpapers" -type f \( -iname "*.jpg" -o -iname "*.png" \) | shuf -n 1)
fi

if [ -z "$RANDOM_WALL" ]; then
    notify-send "Erro" "Nenhum wallpaper encontrado em $TARGET_DIR"
    exit 1
fi

# --- 4. APLICA TUDO ---

# A. Troca o Wallpaper visualmente
swww img "$RANDOM_WALL" --transition-type grow --transition-pos 0.925,0.977 --transition-step 90

# B. Gera as cores (Pywal) - Isso arruma Terminal e Waybar
wal -i "$RANDOM_WALL" $WAL_FLAGS --backend colorthief -n
"$HOME/.config/hypr/scripts/WalKvantum.py" >/dev/null 2>&1 ; "$HOME/.config/hypr/scripts/WalGtk.py" >/dev/null 2>&1

# C. Atualiza o modo do Sistema (Isso arruma o Dolphin e Apps)
gsettings set org.gnome.desktop.interface color-scheme "$GTK_THEME"

# D. Salva o novo modo
echo "$NEXT_MODE" > "$MODE_FILE"

# --- 5. REINICIA AS BARRAS E APPS ---

# Reinicia Waybar (para ler o style.css novo)
pkill -SIGUSR2 waybar || (killall waybar; waybar &)

# Atualiza Terminal
killall -SIGUSR1 kitty

# Tenta rodar o script de Refresh (se existir) para ícones e outros detalhes
REFRESH_SCRIPT="$HOME/.config/hypr/scripts/Refresh.sh"
if [ -f "$REFRESH_SCRIPT" ]; then
    bash "$REFRESH_SCRIPT" &
fi

# Notificação Final
notify-send "Tema Alterado" "Modo $NEXT_MODE ativado com: $(basename "$RANDOM_WALL")"