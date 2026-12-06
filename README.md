# Dot-files

Arch Linux + Hyprland (config em Lua) · zsh + oh-my-zsh + p10k · kitty · waybar · rofi · swaync · quickshell.

O sistema inteiro muda de cor junto com o papel de parede: barra, terminal, menus, notificações, bordas das janelas, apps GTK/Qt, cava, Vivaldi e Spotifast.

## Instalação

```bash
git clone https://github.com/Bebraga12/Dot-files-public.git ~/dotfiles
~/dotfiles/install.sh
```

O `install.sh` instala os pacotes (`packages/pacman.txt` e `packages/aur.txt`), o oh-my-zsh com plugins, cria os symlinks e gera as primeiras cores.
Os arquivos em `~/.config/...` viram symlinks para `home/` deste repo (`link.sh`, igual ao GNU stow). Se já existir algo no destino, ele vai para `~/.dotfiles-backup/<data>/`.

## Como trocar o tema pelo papel de parede

Aperte **SUPER + ALT + W** (ou clique no ícone de wallpaper na waybar), escolha uma imagem no rofi e pronto: em ~1 segundo tudo fica com as cores dela.

| Atalho | O que faz |
|---|---|
| `SUPER + ALT + W` | Escolher wallpaper (rofi com prévia) |
| `CTRL + ALT + W` | Wallpaper aleatório |
| `SUPER + SHIFT + W` | Efeitos no wallpaper atual (blur, preto e branco...) |
| `SUPER + H` | Lista de atalhos |

Para adicionar wallpapers, coloque as imagens em `~/Pictures/wallpapers/`.

### O que acontece por trás

```
WallpaperSelect.sh
 ├─ swww img            → troca o wallpaper com transição
 ├─ wal -i <imagem>     → pywal gera a paleta em ~/.cache/wal/
 │    ├─ WalKvantum.py  → tema Kvantum "Wal" (Dolphin e apps Qt)
 │    └─ systemd .path  → SpotifastWal.py / orca-pywal recriam o tema desses apps
 ├─ WallustSwww.sh
 │    ├─ wallust run    → preenche os templates de ~/.config/wallust/templates/
 │    └─ WalGtk.py      → tema GTK3/GTK4 com as mesmas cores
 ├─ VivaldiTheme.sh     → CSS do Vivaldi
 └─ pkill -SIGUSR2 waybar + swaync-client --reload-css
```

**pywal** e **wallust** fazem a mesma coisa (extrair as cores de uma imagem). Os dois rodam porque alguns apps leem um e outros leem o outro.

O wallust é configurado em `~/.config/wallust/wallust.toml`. Cada template vira um arquivo de cores:

| Template | Vira | Usado por |
|---|---|---|
| `colors-hyprland.conf` | `hypr/wallust/wallust-hyprland.conf` | bordas das janelas, hyprlock |
| `colors-waybar.css` | `waybar/wallust/colors-waybar.css` | waybar |
| `colors-rofi.rasi` | `rofi/wallust/colors-rofi.rasi` | menus do rofi |
| `colors-kitty.conf` | `kitty/kitty-themes/01-Wallust.conf` | terminal |
| `colors-swaync.css` | `swaync/wallust/colors-wallust.css` | notificações |
| `colors-cava` | `cava/config` | visualizador de áudio |
| `qml_color.json` | `quickshell/qml_color.json` | quickshell |

No GTK tem um truque: o `WalGtk.py` copia o Flat-Remix, troca a paleta e alterna entre `Wal-GTK-a` e `Wal-GTK-b`, porque os apps abertos só recarregam o tema quando o nome dele muda.

### Trocar sem o menu

```bash
~/.config/hypr/scripts/mudar_tema.sh /caminho/da/imagem.jpg
```

### Pôr as cores em outro app

1. Crie um template em `~/.config/wallust/templates/` usando `{{color0}}` … `{{color15}}`, `{{background}}` e `{{foreground}}`.
2. Registre no `wallust.toml`:
   ```toml
   meuapp.template = 'colors-meuapp.css'
   meuapp.target   = '~/.config/meuapp/colors.css'
   ```
3. Faça o app ler esse arquivo. Na próxima troca de wallpaper ele já muda junto.

## Dependências principais

`hyprland swww python-pywal wallust waybar rofi swaync kitty kvantum cava hyprlock hypridle` (lista completa em `packages/`).
