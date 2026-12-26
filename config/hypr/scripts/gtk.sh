#!/usr/bin/env bash
# GTK on Wayland reads these from gsettings, not settings.ini
s="org.gnome.desktop.interface"
gsettings set $s color-scheme prefer-dark
gsettings set $s gtk-theme Adwaita
gsettings set $s cursor-theme Adwaita
gsettings set $s cursor-size 24
