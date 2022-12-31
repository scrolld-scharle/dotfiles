#!/bin/bash

#
# Ubuntu 18.04 specific configuration
#

set -eu

rm -f ~/.dmrc

apps="autostart flameshot remmina redshift terminator xfce4"
for app in $apps; do
    rm -rf $HOME/.config/${app} || /bin/true
    (cd $HOME/dotfiles && stow --target=.. --dir=ubuntu/18.04 ${app})
done

#
# Plumb the remmina snap
#
sudo snap connect remmina:avahi-observe :avahi-observe
sudo snap connect remmina:cups-control :cups-control
sudo snap connect remmina:mount-observe :mount-observe
sudo snap connect remmina:password-manager-service :password-manager-service

#
# Directly set customizations. These properties manifest as XML under $XDG_CONFIG_DIR/xfce4/xfconf/xfce4-perchannel-xml.
#

# Application super-key (Windows key) shortcuts
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>1" --create --type string --set "terminator"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>2" --create --type string --set "google-chrome"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>3" --create --type string --set "element-desktop"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>4" --create --type string --set "google-chrome fastmail.com"

# Print screen application and cursor highlight
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/Print" --create --type string --set "flameshot gui"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/Super_L" --create --type string --set "xfce4-find-cursor"

# Theme and desktop preferences
xfconf-query -c xfwm4 -p "/general/workspace_count" --set 4
xfconf-query -c xfwm4 -p "/general/cycle_workspaces" --set true
xfconf-query -c xfwm4 -p "/general/wrap_cycle" --set false
xfconf-query -c xfwm4 -p "/general/prevent_focus_stealing" --set true
xfconf-query -c xfwm4 -p "/Net/ThemeName" --set "Greybird-dark"

# Power manager on battery and AC
xfconf-query -c xfce4-power-manager -p "/xfce4-power-manager/blank-on-battery" --set 10
xfconf-query -c xfce4-power-manager -p "/xfce4-power-manager/dpms-on-battery-sleep" --set 30
xfconf-query -c xfce4-power-manager -p "/xfce4-power-manager/dpms-on-battery-off" --set 60
xfconf-query -c xfce4-power-manager -p "/xfce4-power-manager/blank-on-ac" --set 0
xfconf-query -c xfce4-power-manager -p "/xfce4-power-manager/dpms-on-ac-sleep" --set 0
xfconf-query -c xfce4-power-manager -p "/xfce4-power-manager/dpms-on-ac-off" --set 0

# Add workspace switcher and logout action widget to top bar
xfce4-panel --add=pager         # ID 11
xfce4-panel --add=actions       # ID 12
xfce4-panel --add=separator     # ID 13
xfce4-panel --add=separator     # ID 14
xfce4-panel --add=separator     # ID 15

xfconf-query -c xfce4-panel -p "/plugins/plugin-10/digital-format" --set "%a %d %bm %H:%M"
xfconf-query -c xfce4-panel -p "/plugins/plugin-10/timezone" --set "EST"

# This is a bit fragile, each new panel gets a new ID so assume the additions above start at 11
# Also setting a list on the commandline is kludgey.
xfconf-query -c xfce4-panel -p "/panels/panel-0/plugin-ids" \
    --set 1  --set 2  --set 3  --set 4  \
    --set 11 --set 13 --set 5  --set 6  \
    --set 7  --set 8  --set 9  --set 14 \
    --set 10 --set 13 --set 12

## TODO: Wallpapers

