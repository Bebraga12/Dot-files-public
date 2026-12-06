#!/usr/bin/env bash
# Aplica as cores do wallpaper no Vivaldi.
# O Vivaldi só lê o CSS (~/Documentos/vivaldi-mods) ao abrir, então se ele estiver aberto
# é fechado com calma (as abas são restauradas) e reaberto no mesmo workspace.
# Uso: VivaldiTheme.sh [/caminho/do/wallpaper]

MODS="$HOME/Documentos/vivaldi-mods"
WALL="$1"

# wallpaper reduzido para o fundo da tela inicial (o CSS aponta para wallpaper.jpg)
if [[ -n "$WALL" && -f "$WALL" ]] && command -v magick >/dev/null; then
  # nome novo a cada troca, senão o Vivaldi mostra a imagem antiga do cache
  name="wallpaper-$(date +%s).jpg"
  if magick "$WALL"'[0]' -resize '1920x1080^' -quality 85 "$MODS/$name" 2>/dev/null; then
    find "$MODS" -maxdepth 1 -name 'wallpaper*.jpg' ! -name "$name" -delete
    sed -i "s|url(\"wallpaper[^\"]*\.jpg\")|url(\"$name\")|" "$MODS/wallust.css"
  fi
fi

# com o live-reload instalado o Vivaldi troca as cores sozinho: não precisa reiniciar
grep -q 'live-reload.js' /opt/vivaldi/resources/vivaldi/window.html 2>/dev/null && exit 0

main_pid=$(pgrep -x vivaldi-bin -a | grep -v -- '--type=' | awk 'NR==1{print $1}')
[[ -z "$main_pid" ]] && exit 0

# workspace onde a janela do Vivaldi está agora
ws=$(hyprctl clients -j | jq -r '[.[] | select(.class=="vivaldi-stable")][0].workspace.id // empty')

kill -TERM "$main_pid"
for _ in $(seq 1 40); do kill -0 "$main_pid" 2>/dev/null || break; sleep 0.25; done

setsid -f vivaldi-stable >/dev/null 2>&1

# devolve a janela ao workspace original sem trocar o seu foco
if [[ -n "$ws" ]]; then
  for _ in $(seq 1 40); do
    addr=$(hyprctl clients -j | jq -r '[.[] | select(.class=="vivaldi-stable")][0].address // empty')
    [[ -n "$addr" ]] && break
    sleep 0.25
  done
  [[ -n "$addr" ]] && hyprctl dispatch "hl.dsp.window.move({ workspace = \"$ws\", follow = false, window = \"address:$addr\" })" >/dev/null 2>&1
fi
