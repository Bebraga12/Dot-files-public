#!/usr/bin/env bash
# Cria symlinks de ~/Documentos/dotfiles/home/* para ~ (igual ao GNU stow).
# Se já existir um arquivo/pasta real no destino, ele é movido para ~/.dotfiles-backup/<data>/
set -euo pipefail
DOT="$(cd "$(dirname "$0")" && pwd)/home"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

link() {  # $1 = caminho relativo a home/
  local src="$DOT/$1" dst="$HOME/$1"
  if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$(readlink -f "$src")" ]; then return; fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mkdir -p "$BACKUP/$(dirname "$1")"; mv "$dst" "$BACKUP/$1"; echo "backup: ~/$1"
  fi
  mkdir -p "$(dirname "$dst")"; ln -s "$src" "$dst"; echo "link:   ~/$1"
}

cd "$DOT"
# Pastas cujo conteúdo é linkado item a item (não a pasta inteira)
NESTED=".config .local/bin Pictures"
for d in $NESTED; do
  [ -d "$d" ] || continue
  for f in "$d"/* "$d"/.[!.]*; do [ -e "$f" ] && link "$f"; done
done
# Demais itens no topo de home/
for f in * .[!.]*; do
  [ -e "$f" ] || continue
  case "$f" in .config|.local|Pictures) continue;; esac
  link "$f"
done
