#!/usr/bin/env bash
# Hide duplicate client-side window control buttons (close/minimize/maximize)
# in GTK/Chromium/Brave so only KWin's macOS traffic light titlebar is shown.
sleep 2
dconf write /org/gnome/desktop/wm/preferences/button-layout "':'" 2>/dev/null || true
sed -i 's/^gtk-decoration-layout=.*/gtk-decoration-layout=:/' ~/.config/gtk-3.0/settings.ini ~/.config/gtk-4.0/settings.ini 2>/dev/null || true
sed -i 's/^Gtk\/DecorationLayout .*/Gtk\/DecorationLayout ":"/' ~/.config/xsettingsd/xsettingsd.conf 2>/dev/null || true
killall -HUP xsettingsd 2>/dev/null || true
