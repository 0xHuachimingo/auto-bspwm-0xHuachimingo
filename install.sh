#!/usr/bin/env bash
set -euo pipefail

RED="\e[1;31m"
GREEN="\e[1;32m"
YELLOW="\e[1;33m"
BLUE="\e[1;34m"
RESET="\e[0m"

info() { echo -e "${BLUE}[*]${RESET} $*"; }
ok()   { echo -e "${GREEN}[+]${RESET} $*"; }
warn() { echo -e "${YELLOW}[!]${RESET} $*"; }
err()  { echo -e "${RED}[-]${RESET} $*" >&2; }

trap 'echo -e "\n${RED}[!] Cancelado por el usuario.${RESET}"; exit 130' INT

if [[ "$EUID" -eq 0 ]]; then
  err "No ejecutes este script como root. Usa tu usuario normal (pedirá sudo cuando haga falta)."
  exit 1
fi

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
FONTS_DIR="$HOME/.local/share/fonts"
WALL_DIR="$HOME/Pictures/wallpapers"

if [[ ! -d "$REPO_DIR/config" ]]; then
  err "No existe $REPO_DIR/config. Verifica que clonaste el repositorio completo."
  exit 1
fi

# 1. Validar Kali Linux e instalar paquetes
if [[ ! -f /etc/os-release ]]; then
  err "No se encontró /etc/os-release."
  exit 1
fi
source /etc/os-release

if [[ "${ID:-}" != "kali" ]]; then
  err "Este instalador es exclusivo para Kali Linux (detectado: ${ID:-desconocida})."
  exit 1
fi

info "Instalando paquetes para Kali Linux..."
sudo apt-get update
sudo apt-get install -y \
  bspwm sxhkd polybar rofi kitty picom zsh fastfetch git curl unzip fontconfig \
  xclip feh jq pamixer wmname lsd bat fzf htop flameshot \
  zsh-autosuggestions zsh-syntax-highlighting

if command -v batcat >/dev/null 2>&1 && ! command -v bat >/dev/null 2>&1; then
  sudo ln -sf "$(command -v batcat)" /usr/local/bin/bat
fi
ok "Paquetes de Kali Linux instalados."

# 2. Oh My Zsh, Powerlevel10k y plugins (usuario y root)
install_omz_stack() {
  local target_home="$1"
  local use_sudo="$2"
  local omz_dir="$target_home/.oh-my-zsh"
  local custom_dir="$omz_dir/custom"
  local tmp_omz=""

  if [[ "$use_sudo" == "true" ]]; then
    if ! sudo test -d "$omz_dir"; then
      info "Instalando Oh My Zsh para root..."
      tmp_omz="$(mktemp /tmp/omz-install-XXXXXX.sh)"
      if curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh -o "$tmp_omz"; then
        sudo env HOME="$target_home" RUNZSH=no CHSH=no sh "$tmp_omz" --unattended --keep-zshrc \
          || warn "No se pudo instalar Oh My Zsh para root."
      else
        warn "No se pudo descargar el instalador de Oh My Zsh."
      fi
      rm -f "$tmp_omz"
    fi
    if sudo test -d "$omz_dir"; then
      sudo test -d "$custom_dir/themes/powerlevel10k" \
        || sudo git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$custom_dir/themes/powerlevel10k" \
        || warn "No se pudo clonar powerlevel10k para root."
      sudo test -d "$custom_dir/plugins/zsh-autosuggestions" \
        || sudo git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "$custom_dir/plugins/zsh-autosuggestions" \
        || warn "No se pudo clonar zsh-autosuggestions para root."
      sudo test -d "$custom_dir/plugins/zsh-syntax-highlighting" \
        || sudo git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting "$custom_dir/plugins/zsh-syntax-highlighting" \
        || warn "No se pudo clonar zsh-syntax-highlighting para root."
    fi
  else
    if [[ ! -d "$omz_dir" ]]; then
      info "Instalando Oh My Zsh para $USER..."
      tmp_omz="$(mktemp /tmp/omz-install-XXXXXX.sh)"
      if curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh -o "$tmp_omz"; then
        RUNZSH=no CHSH=no sh "$tmp_omz" --unattended --keep-zshrc \
          || warn "No se pudo instalar Oh My Zsh para $USER."
      else
        warn "No se pudo descargar el instalador de Oh My Zsh."
      fi
      rm -f "$tmp_omz"
    fi
    if [[ -d "$omz_dir" ]]; then
      [[ -d "$custom_dir/themes/powerlevel10k" ]] \
        || git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$custom_dir/themes/powerlevel10k" \
        || warn "No se pudo clonar powerlevel10k para $USER."
      [[ -d "$custom_dir/plugins/zsh-autosuggestions" ]] \
        || git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "$custom_dir/plugins/zsh-autosuggestions" \
        || warn "No se pudo clonar zsh-autosuggestions para $USER."
      [[ -d "$custom_dir/plugins/zsh-syntax-highlighting" ]] \
        || git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting "$custom_dir/plugins/zsh-syntax-highlighting" \
        || warn "No se pudo clonar zsh-syntax-highlighting para $USER."
    fi
  fi
}

install_omz_stack "$HOME" "false"
install_omz_stack "/root" "true"
ok "Oh My Zsh y Powerlevel10k listos."

# 3. Fuentes Nerd Font (del repo o descarga JetBrainsMono Nerd Font)
info "Configurando fuentes en $FONTS_DIR..."
mkdir -p "$FONTS_DIR"
if [[ -d "$REPO_DIR/fonts" ]] && [[ -n "$(ls -A "$REPO_DIR/fonts" 2>/dev/null)" ]]; then
  cp -r "$REPO_DIR/fonts/." "$FONTS_DIR/"
  ok "Fuentes copiadas desde el repositorio."
elif ! fc-list | grep -qi "JetBrainsMono.*Nerd"; then
  TMP_FONT="$(mktemp /tmp/jetbrains-nerd-XXXXXX.zip)"
  if curl -fL -o "$TMP_FONT" "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip"; then
    mkdir -p "$FONTS_DIR/JetBrainsMono"
    unzip -oq "$TMP_FONT" -d "$FONTS_DIR/JetBrainsMono"
    ok "JetBrainsMono Nerd Font instalada."
  else
    warn "No se pudo descargar JetBrainsMono Nerd Font."
  fi
  rm -f "$TMP_FONT"
fi
fc-cache -fv >/dev/null 2>&1 || true

# 4. Respaldo y copia de carpetas desde config/
mkdir -p "$BACKUP_DIR" "$HOME/.config" "$HOME/.config/bin"

missing=0
for d in bspwm sxhkd kitty polybar rofi fastfetch picom; do
  if [[ -d "$REPO_DIR/config/$d" ]]; then
    if [[ -e "$HOME/.config/$d" || -L "$HOME/.config/$d" ]]; then
      mv "$HOME/.config/$d" "$BACKUP_DIR/"
    fi
    cp -r "$REPO_DIR/config/$d" "$HOME/.config/"
    ok "Configurado: ~/.config/$d"
  else
    warn "Falta en el repo: config/$d"
    missing=1
  fi
done

# Permisos de ejecución (incluye scripts sin extensión .sh)
if [[ -f "$HOME/.config/bspwm/bspwmrc" ]]; then
  chmod +x "$HOME/.config/bspwm/bspwmrc"
fi
if [[ -d "$HOME/.config/bspwm/scripts" ]]; then
  find "$HOME/.config/bspwm/scripts" -type f -exec chmod +x {} +
fi
if [[ -f "$HOME/.config/polybar/shapes/launch.sh" ]]; then
  chmod +x "$HOME/.config/polybar/shapes/launch.sh"
fi
if [[ -f "$HOME/.config/polybar/shapes/preview.sh" ]]; then
  chmod +x "$HOME/.config/polybar/shapes/preview.sh"
fi
if [[ -d "$HOME/.config/polybar/shapes/scripts" ]]; then
  find "$HOME/.config/polybar/shapes/scripts" -maxdepth 1 -type f ! -name "target" -exec chmod +x {} +
fi

# Archivos target compartidos entre usuario y root
touch "$HOME/.config/bin/target"
sudo mkdir -p /root/.config/bin
sudo ln -sf "$HOME/.config/bin/target" /root/.config/bin/target
if [[ -d "$HOME/.config/polybar/shapes/scripts" ]]; then
  touch "$HOME/.config/polybar/shapes/scripts/target"
  sudo mkdir -p /root/.config/polybar/shapes/scripts
  sudo ln -sf "$HOME/.config/polybar/shapes/scripts/target" /root/.config/polybar/shapes/scripts/target
fi

# 5. Dotfiles de Zsh
for f in .zshrc .p10k.zsh; do
  if [[ -f "$REPO_DIR/config/$f" ]]; then
    if [[ -e "$HOME/$f" || -L "$HOME/$f" ]]; then
      mv "$HOME/$f" "$BACKUP_DIR/"
    fi
    cp "$REPO_DIR/config/$f" "$HOME/$f"
    sudo ln -sf "$HOME/$f" "/root/$f"
    ok "Configurado: ~/$f (enlazado en /root/$f)"
  else
    warn "Falta en el repo: config/$f"
    missing=1
  fi
done

# 6. Wallpapers
mkdir -p "$WALL_DIR"
if [[ -d "$REPO_DIR/wallpapers" ]] && [[ -n "$(ls -A "$REPO_DIR/wallpapers" 2>/dev/null)" ]]; then
  cp -r "$REPO_DIR/wallpapers/." "$WALL_DIR/"
  ok "Wallpapers copiados a $WALL_DIR"
else
  warn "Faltan imágenes en $REPO_DIR/wallpapers"
  missing=1
fi

# 7. Shell por defecto a zsh y completado de bspc
if command -v zsh >/dev/null 2>&1; then
  ZSH_PATH="$(command -v zsh)"
  if [[ "${SHELL:-}" != "$ZSH_PATH" ]]; then
    chsh -s "$ZSH_PATH" "$USER" || warn "Cambia tu shell manualmente con: chsh -s $ZSH_PATH"
  fi
fi

if [[ -f /usr/local/share/zsh/site-functions/_bspc ]]; then
  sudo chmod +x /usr/local/share/zsh/site-functions/_bspc
  sudo chown root:root /usr/local/share/zsh/site-functions/_bspc
fi

echo ""
if [[ "$missing" -eq 1 ]]; then
  warn "Instalación terminada con carpetas faltantes en el repo (revisa los avisos [!] arriba)."
else
  ok "Entorno Alucard desplegado al 100% desde config/."
fi
ok "Respaldo de configuraciones anteriores en: $BACKUP_DIR"
info "Cierra sesión y selecciona 'bspwm' arriba a la derecha en la pantalla de login."

read -r -p "$(echo -e "${YELLOW}[?]${RESET} ¿Reiniciar ahora? [s/N]: ")" REPLY
REPLY="${REPLY:-n}"
if [[ "$REPLY" =~ ^[SsYy]$ ]]; then
  sudo reboot
fi
