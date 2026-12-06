#!/usr/bin/env bash
# Ajusta a janela do Spotifast quando alterna o modo Winamp (Ctrl+M)
sleep 0.4
[ "$(hyprctl activewindow -j | jq -r .class)" = "spotifast" ] || exit 0
s=~/.config/spotifast/settings.json
if [ "$(jq -r .winamp_window "$s")" = "true" ]; then
  scale=$(jq -r .skin_scale "$s")
  hyprctl dispatch "hl.dsp.window.fullscreen_state({ internal = 0, client = 0 })"
  hyprctl dispatch "hl.dsp.window.float({ action = 'enable', window = 'class:spotifast' })"
  hyprctl dispatch "hl.dsp.window.resize({ x = $((275*scale)), y = $((406*scale)), window = 'class:spotifast' })"
else
  hyprctl dispatch "hl.dsp.window.float({ action = 'disable', window = 'class:spotifast' })"
fi
