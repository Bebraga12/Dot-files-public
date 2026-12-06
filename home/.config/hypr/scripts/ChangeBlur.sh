#!/usr/bin/env bash
# Script for changing blurs on the fly
# Cycle: Normal -> Less -> None -> Opaque -> Normal

STATE_FILE="${XDG_RUNTIME_DIR:-/tmp}/hypr_blur_opaque"

set_all_opaque() {
	for a in $(hyprctl -j clients | jq -r '.[].address'); do
		hyprctl dispatch "hl.dsp.window.set_prop({ prop = 'opaque', value = '$1', window = 'address:$a' })" >/dev/null
	done
}

ENABLED=$(hyprctl -j getoption decoration:blur:enabled | jq -r 'if .bool == null then .int else (if .bool then 1 else 0 end) end')
PASSES=$(hyprctl -j getoption decoration:blur:passes | jq ".int")

if [ -f "$STATE_FILE" ]; then
	# Opaque -> Normal (reload drops the dynamic opaque rule)
	rm -f "$STATE_FILE"
	hyprctl reload >/dev/null
	set_all_opaque 0
	hyprctl eval "hl.config({ decoration = { blur = { enabled = true, size = 5, passes = 2 } } })"
elif [ "${ENABLED}" == "0" ]; then
	# None -> Opaque (no transparency at all)
	touch "$STATE_FILE"
	hyprctl eval "hl.window_rule({ match = { class = '.*' }, opaque = true })" >/dev/null
	set_all_opaque 1
elif [ "${PASSES}" == "2" ]; then
	# Normal -> Less
	hyprctl eval "hl.config({ decoration = { blur = { size = 2, passes = 1 } } })"
else
	# Less -> None
	hyprctl eval "hl.config({ decoration = { blur = { enabled = false } } })"
fi
