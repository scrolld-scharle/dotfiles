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
xfconf-query -c xfwm4 -p "/general/workspace_count" --create --type int --set 4
xfconf-query -c xfwm4 -p "/general/cycle_workspaces" --set true
xfconf-query -c xfwm4 -p "/general/wrap_cycle" --set false
xfconf-query -c xfwm4 -p "/general/prevent_focus_stealing" --create --type bool --set true
xfconf-query -c xfwm4 -p "/Net/ThemeName" --set "Greybird-dark"

# Power manager on battery and AC
xfconf-query -c xfce4-power-manager -p "/xfce4-power-manager/blank-on-battery" --set 10
xfconf-query -c xfce4-power-manager -p "/xfce4-power-manager/dpms-on-battery-sleep" --set 30
xfconf-query -c xfce4-power-manager -p "/xfce4-power-manager/dpms-on-battery-off" --set 60
xfconf-query -c xfce4-power-manager -p "/xfce4-power-manager/blank-on-ac" --set 0
xfconf-query -c xfce4-power-manager -p "/xfce4-power-manager/dpms-on-ac-sleep" --set 0
xfconf-query -c xfce4-power-manager -p "/xfce4-power-manager/dpms-on-ac-off" --set 0

# Workspace switcher and logout widget
#xfce4-panel --add=pager # Determine how to make it 4 desktops
#xfce4-panel --add=separator
#xfce4-panel --add=power_logout_thingy
#xfce4-panel --add=separator

#Modify the order of "panel-0" (the top bar) by atomically resetting the list on /panels/panel-0/plugin-ids

## Wallpapers



