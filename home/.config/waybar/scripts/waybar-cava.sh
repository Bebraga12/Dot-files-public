#!/bin/bash

# Cria uma configuração temporária forçando a saída em texto RAW
config_file="/tmp/waybar_cava_config"

cat > "$config_file" <<EOF
[general]
framerate = 60
bars = 14

[input]
method = pipewire
source = auto

[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 7
EOF

# Executa o Cava e substitui os números pelas barras correspondentes em tempo real
# --hide-silent: linha vazia quando não há som (a Waybar esconde o módulo)
hide=""
[ "$1" = "--hide-silent" ] && hide='s/^ *$//;'

cava -p "$config_file" | sed -u "s/;//g; s/0/ /g; s/1/▂/g; s/2/▃/g; s/3/▄/g; s/4/▅/g; s/5/▆/g; s/6/▇/g; s/7/█/g; $hide"