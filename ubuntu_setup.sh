#!/bin/bash

# robust bash scripting
set -o errexit
set -o nounset

# get absolute path of this script
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)

#
# key and mouse bindings
#

# caps Lock: disabled
gsettings set org.gnome.desktop.input-sources xkb-options "['caps:none']"

# Alt+Tab: only current workspace
gsettings set org.gnome.shell.app-switcher current-workspace-only true

# Super+E: open file explorer
gsettings set org.gnome.settings-daemon.plugins.media-keys home "['<Super>e']"

# middle mouse click: paste marked text
gsettings set org.gnome.desktop.interface gtk-enable-primary-paste true

#
# dock appearance
#

# dock: move the "Show Apps" button to the top/left end
gsettings set org.gnome.shell.extensions.dash-to-dock show-apps-at-top true

# clock: show weekday
gsettings set org.gnome.desktop.interface clock-show-weekday true

# clock: show seconds
gsettings set org.gnome.desktop.interface clock-show-seconds true

# calendar: show week numbers
gsettings set org.gnome.desktop.calendar show-weekdate true

# battery: show percentage
gsettings set org.gnome.desktop.interface show-battery-percentage true

#
# apps
#

# file explorer: always show full path
gsettings set org.gnome.nautilus.preferences always-use-location-entry true

# file explorer: show absolute date and time
gsettings set org.gnome.nautilus.preferences date-time-format 'detailed'
