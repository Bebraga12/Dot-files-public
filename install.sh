#!/usr/bin/env bash
# Restaura o ambiente num Arch recém-instalado.
#   git clone https://github.com/Bebraga12/Dot-files-public.git ~/dotfiles
#   ~/dotfiles/install.sh
set -euo pipefail
cd "$(dirname "$0")"

echo "==> Pacotes oficiais"
sudo pacman -Syu --needed - < packages/pacman.txt

echo "==> yay"
if ! command -v yay >/dev/null; then
  sudo pacman -S --needed git base-devel
  tmp=$(mktemp -d); git clone https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
  (cd "$tmp/yay-bin" && makepkg -si --noconfirm); rm -rf "$tmp"
fi

echo "==> Pacotes AUR"
yay -S --needed - < packages/aur.txt

echo "==> Temas de ícones/cursor (não versionados, 600MB+)"
yay -S --needed bibata-cursor-theme-bin flat-remix || echo "!! instale os ícones manualmente"

echo "==> oh-my-zsh + plugins"
[ -d ~/.oh-my-zsh ] || RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
Z=~/.oh-my-zsh/custom
clone() { [ -d "$2" ] || git clone --depth=1 "$1" "$2"; }
clone https://github.com/romkatv/powerlevel10k.git              $Z/themes/powerlevel10k
clone https://github.com/marlonrichert/zsh-autocomplete          $Z/plugins/zsh-autocomplete
clone https://github.com/zsh-users/zsh-autosuggestions           $Z/plugins/zsh-autosuggestions
clone https://github.com/zsh-users/zsh-completions               $Z/plugins/zsh-completions
clone https://github.com/zsh-users/zsh-history-substring-search  $Z/plugins/zsh-history-substring-search
clone https://github.com/zsh-users/zsh-syntax-highlighting       $Z/plugins/zsh-syntax-highlighting

echo "==> Symlinks"
./link.sh

# a waybar precisa de caminho absoluto no @import do CSS
sed -i "s#@import \"/home/[^/]*/#@import \"$HOME/#" "home/.config/waybar/style/[TOP] Principal.css"

echo "==> Cores iniciais a partir de um wallpaper"
WP=$(ls home/Pictures/wallpapers/*.{png,jpg,jpeg} 2>/dev/null | head -n1 || true)
[ -n "$WP" ] && { wal -i "$WP" -n -q || true; wallust run -s "$WP" || true; }

echo "==> Temas automáticos (Spotifast/Orca seguem o pywal)"
systemctl --user enable --now spotifast-pywal.path orca-pywal.path 2>/dev/null || true

echo "==> Shell padrão"
[ "$SHELL" = "$(command -v zsh)" ] || chsh -s "$(command -v zsh)"

echo
echo "Pronto! Falta manualmente:"
echo "  - reiniciar a sessão (Hyprland)"
