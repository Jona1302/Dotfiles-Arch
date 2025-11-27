#!/bin/bash

WALLPAPER_DIR="$HOME/Pictures/Wallpapers/Static"

wallpapers=$(ls "$WALLPAPER_DIR")

chosen=$(echo "$wallpapers" | rofi -dmenu -i -p "Wallpaper")

[ -z "$chosen" ] && exit

pgrep swww >/dev/null || swww init

swww img "$WALLPAPER_DIR/$chosen" --transition-type grow --transition-fps 60
