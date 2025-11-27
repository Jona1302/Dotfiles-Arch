#!/usr/bin/env bash

WALLPAPER_DIR="$HOME/Pictures/Wallpapers/Live"

temp_file=$(mktemp)
find "$WALLPAPER_DIR" -type f \( -iname "*.gif" -o -iname "*.webp" \) | sort > "$temp_file"

display_choices=$(cat "$temp_file" | while read -r path; do basename "$path"; done)

chosen_name=$(echo "$display_choices" | rofi -dmenu -i -p "Select a GIF Wallpaper:")

[ -z "$chosen_name" ] && rm "$temp_file" && exit

chosen_path=$(grep "/$chosen_name$" "$temp_file" | head -n 1)

rm "$temp_file"

[ -z "$chosen_path" ] && exit

swww img "$chosen_path" --transition-type any --transition-fps 60 --transition-duration 1