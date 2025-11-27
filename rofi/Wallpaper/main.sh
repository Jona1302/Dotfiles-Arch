#!/usr/bin/env bash

choice=$(echo -e "Statisch\nLive\n󰈆 back" | rofi -dmenu -i -p "Auswahl")

[ -z "$choice" ] && exit

case "$choice" in
    "Statisch")
        bash "/home/$USER/.config/rofi/Wallpaper/static.sh"
        ;;
    "Live")
        bash "/home/$USER/.config/rofi/Wallpaper/live.sh"
        ;;
    "󰈆 back")
        bash "/home/$USER/.config/rofi/controll-pannel.sh"
        ;;
    *)
        exit
        ;;
esac