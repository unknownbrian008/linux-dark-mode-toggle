#!/usr/bin/env bash

# ============================================
# Linux Dark Mode Toggle Script
# Supports: GNOME, KDE Plasma, XFCE, Cinnamon
# ============================================

set -e

SCRIPT_NAME=$(basename "$0")

show_help() {
    echo "Usage: $SCRIPT_NAME [dark|light|toggle|--help]"
    echo
    echo "Commands:"
    echo "  dark     Enable dark mode"
    echo "  light    Enable light mode"
    echo "  toggle   Toggle between dark and light"
    echo "  --help   Show this help message"
    exit 0
}

if [[ "$1" == "--help" || -z "$1" ]]; then
    show_help
fi

MODE=$1
DESKTOP_ENV=$(echo "$XDG_CURRENT_DESKTOP" | tr '[:upper:]' '[:lower:]')

echo "Detected desktop environment: $DESKTOP_ENV"

enable_gnome_dark() {
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
    gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark'
}

enable_gnome_light() {
    gsettings set org.gnome.desktop.interface color-scheme 'default'
    gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita'
}

toggle_gnome() {
    CURRENT=$(gsettings get org.gnome.desktop.interface gtk-theme | tr -d "'")
    if [[ "$CURRENT" == *"dark"* ]]; then
        enable_gnome_light
    else
        enable_gnome_dark
    fi
}

enable_kde_dark() {
    lookandfeeltool -a org.kde.breezedark.desktop
}

enable_kde_light() {
    lookandfeeltool -a org.kde.breeze.desktop
}

toggle_kde() {
    CURRENT=$(lookandfeeltool -l | grep "current")
    if [[ "$CURRENT" == *"breezedark"* ]]; then
        enable_kde_light
    else
        enable_kde_dark
    fi
}

enable_xfce_dark() {
    xfconf-query -c xsettings -p /Net/ThemeName -s "Adwaita-dark"
}

enable_xfce_light() {
    xfconf-query -c xsettings -p /Net/ThemeName -s "Adwaita"
}

toggle_xfce() {
    CURRENT=$(xfconf-query -c xsettings -p /Net/ThemeName)
    if [[ "$CURRENT" == *"dark"* ]]; then
        enable_xfce_light
    else
        enable_xfce_dark
    fi
}

enable_cinnamon_dark() {
    gsettings set org.cinnamon.desktop.interface gtk-theme 'Adwaita-dark'
}

enable_cinnamon_light() {
    gsettings set org.cinnamon.desktop.interface gtk-theme 'Adwaita'
}

toggle_cinnamon() {
    CURRENT=$(gsettings get org.cinnamon.desktop.interface gtk-theme | tr -d "'")
    if [[ "$CURRENT" == *"dark"* ]]; then
        enable_cinnamon_light
    else
        enable_cinnamon_dark
    fi
}

case "$DESKTOP_ENV" in
    *gnome*)
        case "$MODE" in
            dark) enable_gnome_dark ;;
            light) enable_gnome_light ;;
            toggle) toggle_gnome ;;
            *) show_help ;;
        esac
        ;;
    *kde*|*plasma*)
        case "$MODE" in
            dark) enable_kde_dark ;;
            light) enable_kde_light ;;
            toggle) toggle_kde ;;
            *) show_help ;;
        esac
        ;;
    *xfce*)
        case "$MODE" in
            dark) enable_xfce_dark ;;
            light) enable_xfce_light ;;
            toggle) toggle_xfce ;;
            *) show_help ;;
        esac
        ;;
    *cinnamon*)
        case "$MODE" in
            dark) enable_cinnamon_dark ;;
            light) enable_cinnamon_light ;;
            toggle) toggle_cinnamon ;;
            *) show_help ;;
        esac
        ;;
    *)
        echo "Unsupported or undetected desktop environment."
        exit 1
        ;;
esac

echo "Operation completed successfully."
