#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"

source /etc/os-release

case "${ID:-}" in
  kali|ubuntu|debian)
    sudo apt update
    sudo apt install -y bspwm sxhkd polybar rofi kitty picom zsh fastfetch git curl
    ;;
  arch|endeavouros|manjaro)
    sudo pacman -Syu --needed bspwm sxhkd polybar rofi kitty picom zsh fastfetch git curl
    ;;
  *)
    echo "Distro no soportada automáticamente: ${ID:-desconocida}"
    exit 1
    ;;
esac

mkdir -p "$BACKUP_DIR" "$HOME/.config"
for d in bspwm sxhkd kitty polybar rofi fastfetch; do
  [[ -e "$HOME/.config/$d" ]] && mv "$HOME/.config/$d" "$BACKUP_DIR/"
  cp -r "$REPO_DIR/config/$d" "$HOME/.config/"
done

for f in .zshrc .p10k.zsh; do
  [[ -e "$HOME/$f" ]] && mv "$HOME/$f" "$BACKUP_DIR/"
  cp "$REPO_DIR/config/$f" "$HOME/$f"
done

chmod +x "$HOME/.config/bspwm/bspwmrc"
echo "Listo. Respaldo en: $BACKUP_DIR"

# Copiar wallpapers
if [[ -d "$REPO_DIR/wallpapers" ]]; then
  mkdir -p "$HOME/Pictures/wallpapers"
  cp -r "$REPO_DIR/wallpapers/." "$HOME/Pictures/wallpapers/"
fi


cat <<'EOF' >> ~/auto-bspwm-0xHuachimingo/install.sh

# Instalar xclip automáticamente si no está disponible (requerido para copiar target/VPN en Polybar)
if ! command -v xclip >/dev/null 2>&1; then
  echo "[*] xclip no encontrado. Instalando..."
  sudo apt-get update -qq && sudo apt-get install -y xclip
else
  echo "[+] xclip ya está instalado."
fi
EOF
