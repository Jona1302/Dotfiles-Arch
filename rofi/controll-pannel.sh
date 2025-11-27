#!/usr/bin/env bash

MENU_ENTRIES=(
    "󰚰 Updates|bash /home/$USER/.config/rofi/Updater/update.sh"
    " Wallpaper|bash /home/$USER/.config/rofi/Wallpaper/main.sh"
    " Settings|bash /home/$USER/.config/rofi/Settings/settings.sh"
    "󱛆 Wifi|bash /home/$USER/.config/rofi/Wifi/wifi.sh"
    "󰂳 Bluetooth|bash /home/$USER/.config/rofi/Bluetooth/bluetooth.sh"
    "󰐥 Power|bash /home/$USER/.config/rofi/Power/power.sh"
    "󰈆 EXIT|exit 0"
)

MENU_OPTIONS=$(printf "%s\n" "${MENU_ENTRIES[@]}" | cut -d'|' -f1)

CHOICE=$(echo "$MENU_OPTIONS" | rofi -dmenu -p "Settings")

if [[ -n "$CHOICE" ]]; then
    for ENTRY in "${MENU_ENTRIES[@]}"; do
        NAME=$(echo "$ENTRY" | cut -d'|' -f1)
        CMD=$(echo "$ENTRY" | cut -d'|' -f2-)
        if [[ "$CHOICE" == "$NAME" ]]; then
            eval "$CMD" &
            break
        fi
    done
fi
exit 0
