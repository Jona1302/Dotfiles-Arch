#!/usr/bin/env bash

MENU_ENTRIES=(
    " Shutdown|systemctl poweroff"
    "󰜉 Reboot|systemctl reboot"
    "󰈆 Logout|"
    " Lock|hyprlock &"
    "󰜗 hipernade|systemctl hibernate"
    " Back|bash /home/$USER/.config/rofi/controll-pannel.sh"

)

MENU_OPTIONS=$(printf "%s\n" "${MENU_ENTRIES[@]}" | cut -d'|' -f1)

CHOICE=$(echo "$MENU_OPTIONS" | rofi -dmenu -p "Settings:")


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
