#!/usr/bin/env bash
set -euo pipefail

DOTS="${DOTFILES_DIR:-$HOME/.dotfiles}"
export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=/run/user/$(id -u)/bus}"

/usr/bin/dconf load / < "$DOTS/dconf/gnome-workflow.dconf"
/usr/bin/dconf load /org/gnome/nautilus/preferences/ < "$DOTS/dconf/nautilus-preferences.dconf"
/usr/bin/gsettings set org.gnome.desktop.wm.preferences focus-mode 'click'
/usr/bin/gsettings set org.gnome.desktop.wm.preferences auto-raise false
"$DOTS/bin/gnome-wm-binds.sh"
