# auto-bspwm-0xHuachimingo

![Kali Linux](https://img.shields.io/badge/Kali_Linux-557C94?style=for-the-badge&logo=kalilinux&logoColor=white)
![Bash](https://img.shields.io/badge/Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)
![bspwm](https://img.shields.io/badge/bspwm-Alucard-8b0000?style=for-the-badge)

Instalador automatizado de mi entorno **bspwm** con estética **Alucard** (oscuro/rojo), diseñado específicamente para **Kali Linux**.

## Vista previa

![Preview](assets/preview.png)

## Qué incluye
* **bspwm + sxhkd** — gestor de ventanas en mosaico y atajos de teclado.
* **Polybar + Rofi** — barra superior y menús (`launcher`, `powermenu`) con paleta Alucard.
* **Kitty + Zsh + Powerlevel10k** — terminal configurada con `fastfetch` personalizado.
* **Wallpapers y fuentes** — recursos visuales listos en el repositorio.
* **Respaldo automático** — guarda tu configuración previa antes de sobrescribir.

## Instalación en Kali Linux

```bash
git clone https://github.com/0xHuachimingo/auto-bspwm-0xHuachimingo.git
cd auto-bspwm-0xHuachimingo
chmod +x install.sh
./install.sh
```

## Estructura

```text
auto-bspwm-0xHuachimingo/
├── assets/       # Capturas para la vista previa
├── config/       # Dotfiles (bspwm, sxhkd, kitty, polybar, rofi, fastfetch, .zshrc, .p10k.zsh)
├── fonts/        # Fuentes / Nerd Fonts
├── wallpapers/   # Fondos de pantalla
├── .gitignore
├── install.sh
└── README.md
```

