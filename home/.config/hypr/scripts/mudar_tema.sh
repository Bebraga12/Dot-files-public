#!/bin/bash
# Uso: ./mudar_tema.sh /caminho/do/wallpaper.jpg

WALLPAPER=$1

# 1. Muda o wallpaper (swww)
swww img "$WALLPAPER" --transition-type grow

# 2. Gera as cores com Pywal
wal -i "$WALLPAPER" -n
"$HOME/.config/hypr/scripts/WalKvantum.py" >/dev/null 2>&1 ; "$HOME/.config/hypr/scripts/WalGtk.py" >/dev/null 2>&1

# 3. Injeta as cores no Kvantum (Dolphin)
# O pywal gera um tema chamado 'wal' para o kvantum automaticamente
kvantummanager --set wal

# 4. Atualiza o cache do GTK e outros componentes
pywalfox update # Se usares firefox com extensão pywalfox