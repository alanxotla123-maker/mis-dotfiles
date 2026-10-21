# Mis Dotfiles (Arch Linux + KDE Plasma)

Repositorio con mis archivos de configuración, temas y fondos de pantalla en Arch Linux con KDE Plasma.

## Contenido

- **`.config/`**:
  - Configuración de **KDE Plasma** (`kdeglobals`, `kwinrc`, `kwinrulesrc`, `plasmarc`, `plasmashellrc`, `plasma-org.kde.plasma.desktop-appletsrc`, `kscreenlockerrc`, `kcminputrc`, `kglobalshortcutsrc`, `dolphinrc`).
  - Configuración de **Ghostty** (`.config/ghostty/config`).
  - Tema **Kvantum** (`.config/Kvantum/WhiteSur`).
  - Flags de **Brave** (`.config/brave-flags.conf`).
- **`.local/share/wallpapers/PerroAzul/`**:
  - Paquete de fondo de pantalla `PerroAzul` para escritorio, bloqueo y encendido.
- **`etc/plasmalogin.conf`**:
  - Configuración del gestor de inicio de sesión (`plasmalogin`) con el fondo `PerroAzul`.
- **`scripts/set_login_wallpaper.cpp`**:
  - Utilidad en C++/Qt6 para sincronizar el fondo de pantalla con `plasmalogin` a través de `kcm_plasmalogin`.
- **`.bashrc` / `.bash_profile`**:
  - Configuración de la terminal.
