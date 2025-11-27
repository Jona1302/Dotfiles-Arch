#!/usr/bin/env bash

set -u
DUNST_ID=9999
ROFI_PROMPT="Arch Actions"
ROFI_PASS_PROMPT="Enter sudo password:"
MENU_OPTIONS=("Update Pacman" "Update yay" "Update All" "Find Best Mirror" "Cancel")

notify_persistent() {
    dunstify -r "${DUNST_ID}" -u normal -t 0 "$1"
}
notify_done() {
    dunstify -r "${DUNST_ID}" -u normal -t 5000 "$1"
}
notify_error() {
    dunstify -r "${DUNST_ID}" -u critical -t 8000 "$1"
}

for cmd in rofi dunstify pacman; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Required command not found: $cmd" >&2
        notify_error "Error: $cmd is missing. Please install it."
        exit 1
    fi
done

HAS_YAY=true
if ! command -v yay >/dev/null 2>&1; then
    HAS_YAY=false
fi
HAS_REFLECTOR=true
if ! command -v reflector >/dev/null 2>&1; then
    HAS_REFLECTOR=false
fi

CHOICE=$(printf '%s\n' "${MENU_OPTIONS[@]}" | rofi -dmenu -p "${ROFI_PROMPT}")

if [[ -z "$CHOICE" ]] || [[ "$CHOICE" == "Cancel" ]]; then
    exit 0
fi

ask_sudo_password() {
    PASS=$(printf '' | rofi -dmenu -password -p "${ROFI_PASS_PROMPT}")
    printf '%s' "${PASS}"
}

run_pacman_update() {
    local pass="$1"
    notify_persistent "Pacman: Updating system…"
    if printf '%s\n' "${pass}" | sudo -S -p '' pacman -Syu --noconfirm; then
        notify_done "Pacman: Update complete."
        return 0
    else
        notify_error "Pacman: Update failed. Check terminal."
        return 1
    fi
}

run_yay_update() {
    if ! $HAS_YAY; then
        notify_error "Error: yay not found."
        return 1
    fi
    notify_persistent "yay: Updating AUR & packages…"
    if yay -Syu --noconfirm; then
        notify_done "yay: Update complete."
        return 0
    else
        notify_error "yay: Update failed."
        return 1
    fi
}

run_reflector() {
    if ! $HAS_REFLECTOR; then
        notify_error "Error: reflector not installed."
        return 1
    fi

    PASS=$(ask_sudo_password)
    if [[ -z "$PASS" ]]; then
        notify_error "No password entered — cancelled."
        return 1
    fi

    notify_persistent "Reflector: Finding best mirrors (this may take a moment)…"
    if printf '%s\n' "${PASS}" | sudo -S -p '' reflector --latest 20 --sort rate --save /etc/pacman.d/mirrorlist; then
        notify_done "Reflector: Mirror list updated."
        notify_persistent "Pacman: Refreshing package database…"
        if printf '%s\n' "${PASS}" | sudo -S -p '' pacman -Syy --noconfirm; then
            notify_done "Pacman: Database refreshed."
            return 0
        else
            notify_error "Pacman: Failed to refresh database."
            return 1
        fi
    else
        notify_error "Reflector: Failed to update mirrors."
        return 1
    fi
}

case "$CHOICE" in
    "Update Pacman")
        PASS=$(ask_sudo_password)
        if [[ -z "$PASS" ]]; then
            notify_error "No password entered — cancelled."
            exit 1
        fi
        run_pacman_update "${PASS}"
        ;;

    "Update yay")
        run_yay_update
        ;;

    "Update All")
        PASS=$(ask_sudo_password)
        if [[ -z "$PASS" ]]; then
            notify_error "No password entered — cancelled."
            exit 1
        fi
        if run_pacman_update "${PASS}"; then
            run_yay_update
        else
            notify_error "Update All: pacman failed, skipping yay."
            exit 1
        fi
        ;;

    "Find Best Mirror")
        run_reflector
        ;;

    *)
        exit 0
        ;;
esac

exit 0
