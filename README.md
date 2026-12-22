# auto-bspwm-0xHuachimingo

![Kali Linux](https://img.shields.io/badge/Kali_Linux-557C94?style=for-the-badge&logo=kalilinux&logoColor=white)
![Bash](https://img.shields.io/badge/Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)
![bspwm](https://img.shields.io/badge/bspwm-Alucard-8b0000?style=for-the-badge)

Instalador automatizado de mi entorno **bspwm** con estética **Alucard** (oscuro/rojo), diseñado específicamente para **Kali Linux**.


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
├── config/       # Dotfiles (bspwm, sxhkd, kitty, polybar, rofi, fastfetch, .zshrc, .p10k.zsh)
├── wallpapers/   # Fondos de pantalla
├── .gitignore
├── install.sh
└── README.md
```


## Atajos de teclado

> `super + alt + q` pide confirmación (`rofi` / `dmenu`) antes de cerrar `bspwm`. El grab de `XF86AudioMute` (keycode 121) se omitió para evitar colisiones; el mute queda en `ctrl + shift + m`.

### bspwm / sxhkd

| Atajo | Acción |
| :--- | :--- |
| `super + Return` | Abrir `kitty` |
| `super + shift + Return` | Abrir `kitty` en `~/pentest` |
| `super + d` | Launcher `rofi` (`launcher.rasi`) |
| `super + Escape` | Recargar `sxhkd` (`pkill -USR1 -x sxhkd`) |
| `super + alt + r` | Reiniciar `bspwm` (`bspc wm -r`) |
| `super + alt + q` | Confirmación antes de salir de `bspwm` |
| `super + {_,shift + }w` | Cerrar o matar ventana (`bspc node -{c,k}`) |
| `super + m` | Siguiente layout de escritorio (`bspc desktop -l next`) |
| `super + y` | Mover nodo marcado más reciente |
| `super + g` | Intercambiar con la ventana más grande |
| `super + {t,shift + t,s,f}` | Modo `tiled`, `pseudo_tiled`, `floating` o `fullscreen` |
| `super + ctrl + {m,x,y,z}` | Marcar / bloquear / fijar / aislar nodo |
| `super + {_,shift + }{Left,Down,Up,Right}` | Enfocar o mover nodo (`west`, `south`, `north`, `east`) |
| `super + {p,b,comma,period}` | Enfocar `parent`, `brother`, `first` o `second` |
| `super + {_,shift + }c` | Ciclar ventana local siguiente/anterior |
| `super + bracket{left,right}` | Escritorio anterior/siguiente local |
| `super + {grave,Tab}` | Último nodo o escritorio |
| `super + {o,i}` | Historial de foco (`older`/`newer` pausando `wm -h`) |
| `super + {_,shift + }{1-9,0}` | Cambiar o enviar nodo a escritorios `1-10` |
| `super + ctrl + alt + {Left,Down,Up,Right}` | Preseleccionar dirección |
| `super + ctrl + {1-9}` | Ratio de preselección (`0.1`–`0.9`) |
| `super + ctrl + alt + space` | Cancelar preselección del nodo |
| `super + ctrl + shift + space` | Cancelar preselecciones del escritorio |
| `super + ctrl + Escape` | Atajo rápido para cancelar preselecciones |
| `super + ctrl + {Left,Down,Up,Right}` | Mover ventana flotante (`-20`/px) |
| `alt + super + {Left,Down,Up,Right}` | Redimensionar con `bspwm_resize` |
| `super + shift + f` | Abrir `firefox` |
| `super + shift + b` | Abrir `burpsuite` |
| `super + shift + p` | Alternar visibilidad de Polybar |
| `super + shift + v` | Copiar IP de `tun0` (o IP local) al portapapeles |
| `super + shift + t` | Copiar target activo al portapapeles |
| `ctrl + alt + l` | Bloquear pantalla (`i3lock-fancy`) |
| `ctrl + shift + Up` / `XF86AudioRaiseVolume` | Subir volumen (`pamixer --increase 5`) |
| `ctrl + shift + Down` / `XF86AudioLowerVolume` | Bajar volumen (`pamixer --decrease 5`) |
| `ctrl + shift + m` | Silenciar/activar audio (`pamixer --toggle-mute`) |
| `@Print` | Captura completa (`flameshot full`) |
| `ctrl + @Print` | Captura interactiva (`flameshot gui`) |

### Kitty

| Atajo | Acción |
| :--- | :--- |
| `ctrl+left/right/up/down` | Mover foco entre paneles (`neighboring_window`) |
| `f1` / `f2` | Copiar / pegar en buffer `a` |
| `f3` / `f4` | Copiar / pegar en buffer `b` |
| `ctrl+shift+z` | Alternar layout `stack` |
| `ctrl+shift+enter` | Nueva ventana manteniendo el directorio (`cwd`) |
| `ctrl+shift+t` | Nueva pestaña manteniendo el directorio (`cwd`) |
| `ctrl+shift+f5` | Recargar `kitty.conf` |

### Alias en Zsh

| Alias | Comando |
| :--- | :--- |
| `ll`, `la`, `l`, `lla`, `ls` | Wrappers de `lsd` con `--group-dirs=first` |
| `cat`, `catnl` | `batcat` (sin paginación en `catnl`) |
| `catn` | `/usr/bin/cat` |
