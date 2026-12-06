#!/usr/bin/env python3
"""Gera o tema Kvantum 'Wal' (Dolphin e apps Qt) a partir das cores do pywal.
Usa o catppuccin-mocha-blue como base e troca a paleta pelas cores do wallpaper."""
import colorsys, json, os, re, subprocess

HOME = os.path.expanduser("~")
BASE = f"{HOME}/.config/Kvantum/catppuccin-mocha-blue/catppuccin-mocha-blue"
OUT_DIR = f"{HOME}/.config/Kvantum/Wal"

wal = json.load(open(f"{HOME}/.cache/wal/colors.json"))
c = wal["colors"]
bg, fg = wal["special"]["background"], wal["special"]["foreground"]

def rgb(h): h = h.lstrip("#"); return [int(h[i:i+2], 16) for i in (0, 2, 4)]
def hexc(r): return "#%02x%02x%02x" % tuple(max(0, min(255, round(v))) for v in r)
def mix(a, b, t): return hexc([x + (y - x) * t for x, y in zip(rgb(a), rgb(b))])
def sat(h):
    r, g, b = (v / 255 for v in rgb(h)); return colorsys.rgb_to_hls(r, g, b)[2]

# cor de destaque = a mais saturada entre color1..color6
accent = max((c[f"color{i}"] for i in range(1, 7)), key=sat)

mapping = {
    "#181825": bg,                 # base / fundo das listas
    "#1e1e2e": mix(bg, fg, 0.05),  # janela
    "#313244": mix(bg, fg, 0.14),  # botões / superfícies
    "#45475a": mix(bg, fg, 0.24),
    "#585b70": mix(bg, fg, 0.40),  # texto desativado
    "#cdd6f4": fg,                 # texto
    "#89b4fa": accent,             # seleção / destaque
    "#f38ba8": c["color1"],
    "#cba6f7": c["color5"],
    "#f5e0dc": c["color6"],        # links
}
pat = re.compile("|".join(mapping), re.I)
sub = lambda s: pat.sub(lambda m: mapping[m.group(0).lower()], s)

os.makedirs(OUT_DIR, exist_ok=True)
with open(BASE + ".svg") as f: svg = sub(f.read())
with open(BASE + ".kvconfig") as f: kv = sub(f.read())
open(f"{OUT_DIR}/Wal.svg", "w").write(svg)
open(f"{OUT_DIR}/Wal.kvconfig", "w").write(kv)

# ativa o tema Wal no Kvantum
cfg = f"{HOME}/.config/Kvantum/kvantum.kvconfig"
txt = open(cfg).read() if os.path.exists(cfg) else "[General]\n"
txt = re.sub(r"(?m)^theme=.*$", "theme=Wal", txt) if "theme=" in txt else txt.replace("[General]", "[General]\ntheme=Wal")
open(cfg, "w").write(txt)
