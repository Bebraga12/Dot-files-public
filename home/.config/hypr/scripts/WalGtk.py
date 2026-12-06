#!/usr/bin/env python3
"""Gera um tema GTK3/GTK4 com as cores do pywal, a partir do Flat-Remix-GTK-Blue-Dark.
Alterna entre Wal-GTK-a e Wal-GTK-b para os apps abertos recarregarem o tema na hora."""
import json, os, re, shutil, subprocess

HOME = os.path.expanduser("~")
SRC = f"{HOME}/.themes/Flat-Remix-GTK-Blue-Dark"
THEMES = f"{HOME}/.themes"

# cores do WALLUST (as mesmas da waybar/hyprland/vivaldi); se faltar, cai pro pywal
def load_palette():
    f = f"{HOME}/.config/hypr/wallust/wallust-hyprland.conf"
    try:
        vals = dict(re.findall(r"^\$(\w+)\s*=\s*rgb\(([0-9A-Fa-f]{6})\)", open(f).read(), re.M))
        c = {k: "#" + v.lower() for k, v in vals.items() if k.startswith("color")}
        return c, "#" + vals["background"].lower(), "#" + vals["foreground"].lower()
    except Exception:
        wal = json.load(open(f"{HOME}/.cache/wal/colors.json"))
        return wal["colors"], wal["special"]["background"], wal["special"]["foreground"]
c, bg, fg = load_palette()

def rgb(h): h = h.lstrip("#"); return [int(h[i:i+2], 16) for i in (0, 2, 4)]
def hexc(r): return "#%02x%02x%02x" % tuple(max(0, min(255, round(v))) for v in r)
def mix(a, b, t): return hexc([x + (y - x) * t for x, y in zip(rgb(a), rgb(b))])
def lum(h): r, g, b = rgb(h); return (0.299*r + 0.587*g + 0.114*b) / 255
def sat(h):
    r, g, b = (v / 255 for v in rgb(h)); mx, mn = max(r, g, b), min(r, g, b)
    return 0 if mx == mn else (mx - mn) / (1 - abs(mx + mn - 1))

import colorsys
def hls(h): return colorsys.rgb_to_hls(*(v / 255 for v in rgb(h)))
def from_hls(h, l, s): return hexc([v * 255 for v in colorsys.hls_to_rgb(h, l, s)])
# destaque: a cor mais saturada DENTRO da tonalidade dominante da paleta (evita pegar um dourado/azul fora do tom)
pal = [c[f"color{i}"] for i in range(1, 7)]
hues = sorted(hls(x)[0] for x in pal)
dom = hues[len(hues) // 2]
def hdist(a, b): d = abs(a - b) % 1; return min(d, 1 - d)
near = [x for x in pal if hdist(hls(x)[0], dom) < 0.11] or pal
accent = max(near, key=lambda x: sat(x) * (0.4 + lum(x)))
BG_H, _, BG_S = hls(bg)
AC_H, _, AC_S = hls(accent)
on_accent = bg if lum(accent) > 0.55 else "#ffffff"
BLACK = "#000000"

mapping = {
    "#13151a": mix(bg, BLACK, 0.35),   # bordas
    "#1a1c23": mix(bg, BLACK, 0.15),   # headerbar / sidebar
    "#1d2027": mix(bg, BLACK, 0.10),
    "#23252e": mix(bg, fg, 0.05),      # janela
    "#242731": mix(bg, fg, 0.06),
    "#272a34": bg,                     # área de arquivos / listas
    "#292c37": mix(bg, fg, 0.07),
    "#303340": mix(bg, fg, 0.10),      # popovers / diálogos
    "#323643": mix(bg, fg, 0.11),
    "#383c4a": mix(bg, fg, 0.14),
    "#414657": mix(bg, fg, 0.18),
    "#43495a": mix(bg, fg, 0.20),
    "#888a8d": mix(bg, fg, 0.50),      # texto apagado
    "#97999f": mix(bg, fg, 0.56),
    "#eeeeec": fg,                     # texto
    "#2777ff": accent,                 # destaque / seleção
    "#317dff": mix(accent, "#ffffff", 0.08),
    "#1d71ff": mix(accent, BLACK, 0.05),
    "#2667d5": mix(accent, BLACK, 0.15),
    "#005af3": mix(accent, BLACK, 0.20),
    "#00348d": mix(accent, BLACK, 0.50),
}
pat = re.compile("|".join(mapping), re.I)

def tint(h):
    """Cores que sobraram do tema original (cinzas azulados, azuis): puxa pra tonalidade do wallpaper."""
    H, L, S = hls(h)
    if S < 0.02 or L < 0.02 or L > 0.98:
        return h
    if S < 0.35:
        return from_hls(BG_H, L, min(S, max(BG_S, 0.08)))
    return from_hls(AC_H, L, min(1, max(AC_S, 0.35)))

ANY = re.compile(r"#[0-9a-fA-F]{6}\b|rgba?\(\s*\d+\s*,\s*\d+\s*,\s*\d+")

def convert(css):
    def sub(m):
        t = m.group(0)
        if t.startswith("#"):
            return mapping.get(t.lower()) or tint(t)
        pre, nums = t.split("(", 1)
        r, g, b = (int(x) for x in nums.split(","))
        nr, ng, nb = rgb(tint(hexc([r, g, b])))
        return f"{pre}({nr}, {ng}, {nb}"
    css = ANY.sub(sub, css)
    # texto sobre a cor de destaque: escuro se o destaque for claro
    css = re.sub(r"(@define-color (?:theme_|theme_unfocused_)?selected_fg_color )[^;]+;", rf"\g<1>{on_accent};", css)
    css = re.sub(r"(@define-color accent_fg_color )[^;]+;", rf"\g<1>{on_accent};", css)
    return css

cur = subprocess.run(["gsettings", "get", "org.gnome.desktop.interface", "gtk-theme"],
                     capture_output=True, text=True).stdout.strip().strip("'")
name = "Wal-GTK-b" if cur == "Wal-GTK-a" else "Wal-GTK-a"
dst = f"{THEMES}/{name}"
shutil.rmtree(dst, ignore_errors=True)
os.makedirs(dst)
for sub in ("gtk-3.0", "gtk-4.0"):
    os.makedirs(f"{dst}/{sub}")
    for f in os.listdir(f"{SRC}/{sub}"):
        s = f"{SRC}/{sub}/{f}"
        if f.endswith(".css") and not os.path.islink(s):
            open(f"{dst}/{sub}/{f}", "w").write(convert(open(s).read()))
        elif f.endswith(".css"):
            os.symlink(os.readlink(s), f"{dst}/{sub}/{f}")
        else:
            os.symlink(s, f"{dst}/{sub}/{f}")   # assets/imagens: reaproveita
open(f"{dst}/index.theme", "w").write(
    f"[Desktop Entry]\nType=X-GNOME-Metatheme\nName={name}\n\n[X-GNOME-Metatheme]\nGtkTheme={name}\n")

# ícones: pastas do Flat-Remix recoloridas com o destaque (alterna a/b pra recarregar ao vivo)
ICON_SRC = f"{HOME}/.icons/Flat-Remix-Blue-Dark"
iname = name.replace("Wal-GTK", "Wal-Icons")
idst = f"{HOME}/.icons/{iname}"
shutil.rmtree(idst, ignore_errors=True)
folder = {"#367bf0": accent, "#2b62c0": mix(accent, BLACK, 0.25), "#5294e2": accent}
fpat = re.compile("|".join(folder), re.I)
for root, dirs, files in os.walk(f"{ICON_SRC}/places"):
    out = root.replace(ICON_SRC, idst)
    os.makedirs(out, exist_ok=True)
    for f in files:
        s_, d_ = f"{root}/{f}", f"{out}/{f}"
        if os.path.islink(s_):
            os.symlink(os.readlink(s_), d_)
        elif f.endswith(".svg"):
            open(d_, "w").write(fpat.sub(lambda m: folder[m.group(0).lower()], open(s_).read()))
        else:
            shutil.copy(s_, d_)
idx = open(f"{ICON_SRC}/index.theme").read()
idx = re.sub(r"(?m)^Name=.*", f"Name={iname}", idx, count=1)
idx = re.sub(r"(?m)^Inherits=.*", "Inherits=Flat-Remix-Blue-Dark,breeze-dark,hicolor", idx, count=1)
open(f"{idst}/index.theme", "w").write(idx)
subprocess.run(["gsettings", "set", "org.gnome.desktop.interface", "icon-theme", iname])
other_i = f"{HOME}/.icons/{'Wal-Icons-a' if iname == 'Wal-Icons-b' else 'Wal-Icons-b'}"
shutil.rmtree(other_i, ignore_errors=True)

subprocess.run(["gsettings", "set", "org.gnome.desktop.interface", "gtk-theme", name])
other = f"{THEMES}/{'Wal-GTK-a' if name == 'Wal-GTK-b' else 'Wal-GTK-b'}"
shutil.rmtree(other, ignore_errors=True)
