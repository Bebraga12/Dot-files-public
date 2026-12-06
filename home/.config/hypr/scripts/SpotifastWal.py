#!/usr/bin/env python3
"""Gera o tema "Wallpaper" do Spotifast a partir de ~/.cache/wal/colors.json
(~/.config/spotifast/themes/Wallpaper.json). Disparado pelo spotifast-pywal.path
sempre que o wallpaper/tema do PC muda."""
import json, os, tempfile

w = json.load(open(os.path.expanduser("~/.cache/wal/colors.json")))
s, c = w["special"], w["colors"]

def rgb(h): h = h.lstrip("#"); return [int(h[i:i + 2], 16) for i in (0, 2, 4)]
def hexc(v): return "#%02x%02x%02x" % tuple(max(0, min(255, round(x))) for x in v)
def mix(a, b, t): return hexc([x + (y - x) * t for x, y in zip(rgb(a), rgb(b))])
def lum(h): r, g, b = rgb(h); return 0.299 * r + 0.587 * g + 0.114 * b
def chroma(h): v = rgb(h); return max(v) - min(v)

bg, fg = s["background"], s["foreground"]
dark = lum(bg) < 128
accent = max((c[f"color{i}"] for i in range(1, 7)), key=chroma)  # cor mais viva
up = "#ffffff" if dark else "#000000"                             # direção do "realce"
window = mix(bg, accent, 0.10 if dark else 0.06)
# garante que o destaque seja legível sobre o fundo
if abs(lum(accent) - lum(window)) < 60:
    accent = mix(accent, up, 0.35)

theme = {
    "base": "dark" if dark else "light",
    "colors": {
        "window": window,
        "panel": mix(window, up, 0.03),
        "surface": mix(window, up, 0.07),
        "surface_hover": mix(window, up, 0.11),
        "surface_active": mix(window, up, 0.16),
        "outline": mix(window, accent, 0.30),
        "text": fg,
        "secondary": mix(fg, window, 0.30),
        "dim": mix(fg, window, 0.50),
        "accent": accent,
        "accent_hover": mix(accent, up, 0.10),
        "on_accent": "#111111" if lum(accent) > 150 else "#ffffff",
        "danger": "#f7768e" if dark else "#d20f39",
        "warning": "#e0af68" if dark else "#df8e1d",
    },
}

out = os.path.expanduser("~/.config/spotifast/themes/Wallpaper.json")
os.makedirs(os.path.dirname(out), exist_ok=True)
new = json.dumps(theme, indent=2) + "\n"
try:
    if open(out).read() == new:
        raise SystemExit(0)
except FileNotFoundError:
    pass
fd, tmp = tempfile.mkstemp(dir=os.path.dirname(out))
with os.fdopen(fd, "w") as f:
    f.write(new)
os.chmod(tmp, 0o644)
os.replace(tmp, out)
