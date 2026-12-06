#!/usr/bin/env bash
# Player Winamp do Spotifast:
# - quando aparece (ex.: clique no ícone da bandeja), vai para o canto superior direito
# - quando muda de tamanho (expandir/recolher), mantém o topo e a borda direita no lugar,
#   crescendo só para baixo
# - fora isso, pode ser arrastado livremente
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/spotifast-anchor.lock"; flock -n 9 || exit 0
MARGIN=10
prev=""   # "addr x y w h" da última leitura
while sleep 0.15; do
  info=$(hyprctl clients -j | jq -r '.[]|select(.class=="spotifast" and .floating and .fullscreen==0 and .hidden==false and .mapped)|"\(.address) \(.at[0]) \(.at[1]) \(.size[0]) \(.size[1]) \(.monitor)"' | head -1)
  if [ -z "$info" ]; then prev=""; continue; fi
  read -r addr x y w h mon <<<"$info"
  read -r mx my mw rtop < <(hyprctl monitors -j | jq -r ".[]|select(.id==$mon)|\"\(.x) \(.y) \(.width/.scale|floor) \(.reserved[1])\"")
  if [ -z "$prev" ] || [ "${prev%% *}" != "$addr" ]; then
    # acabou de aparecer: canto superior direito
    x=$((mx + mw - w - MARGIN)); y=$((my + rtop + MARGIN))
    hyprctl dispatch "hl.dsp.window.move({ x = $x, y = $y, window = 'address:$addr' })" >/dev/null
  else
    read -r _ px py pw ph <<<"$prev"
    if [ "$w" != "$pw" ] || [ "$h" != "$ph" ]; then
      # mudou de tamanho: mantém topo e borda direita
      x=$((px + pw - w)); y=$py
      hyprctl dispatch "hl.dsp.window.move({ x = $x, y = $y, window = 'address:$addr' })" >/dev/null
    fi
  fi
  prev="$addr $x $y $w $h"
done
