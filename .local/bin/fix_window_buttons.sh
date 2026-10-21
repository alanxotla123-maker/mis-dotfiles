#!/usr/bin/env bash
# Enforce macOS layout (close,minimize,maximize:) for GTK and Flatpak applications
sleep 2
dconf write /org/gnome/desktop/wm/preferences/button-layout "'close,minimize,maximize:'" 2>/dev/null || true
sed -i 's/^gtk-decoration-layout=.*/gtk-decoration-layout=close,minimize,maximize:/' ~/.config/gtk-3.0/settings.ini ~/.config/gtk-4.0/settings.ini 2>/dev/null || true
sed -i 's/^Gtk\/DecorationLayout .*/Gtk\/DecorationLayout "close,minimize,maximize:"/' ~/.config/xsettingsd/xsettingsd.conf 2>/dev/null || true
killall -HUP xsettingsd 2>/dev/null || true
