#!/usr/bin/env bash
# Atualiza as listas de pacotes instalados explicitamente
cd "$(dirname "$0")"
pacman -Qqen > pacman.txt   # repositórios oficiais
pacman -Qqem > aur.txt      # AUR / externos
echo "pacman: $(wc -l < pacman.txt)  aur: $(wc -l < aur.txt)"
