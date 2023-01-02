#!/bin/bash

#
# Ubuntu 18.04 specific configuration
#

set -eu

rm -f ~/.dmrc

apps="autostart flameshot remmina redshift terminator variety"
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
# Directly set customizations, preferences, and keyboard shortcuts.
# These properties manifest as XML under $XDG_CONFIG_DIR/xfce4/xfconf/xfce4-perchannel-xml.
#

# Prevent the super key from auto-binding to raise the start menu
cat >|~/.config/autostart/xcape-super-binding.desktop << EOF
[Desktop Entry]
Hidden=true
EOF

# Application super-key (Windows key) shortcuts
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>1" --create --type string --set "terminator"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>2" --create --type string --set "google-chrome"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>3" --create --type string --set "element-desktop"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>4" --create --type string --set "google-chrome fastmail.com"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Alt>F2" --create --type string --set "xfce4-appfinder"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Alt>F3" --create --type string --set "xfrun4"

# Print screen application and cursor highlight keyboard shortcuts
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/Print" --create --type string --set "flameshot gui"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>space" --create --type string --set "xfce4-find-cursor"

# Workspace and window movement
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Primary><Super>Left" --create --type string --set "left_workspace_key"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Primary><Super>Right" --create --type string --set "right_workspace_key"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Primary><Alt>Left" --create --type string --set "true"      # Cannot be same as above
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Primary><Alt>Right" --create --type string --set "true"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Shift><Super>Left" --create --type string --set "move_window_left_workspace_key"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Shift><Super>Right" --create --type string --set "move_window_right_workspace_key"

# Theme and desktop preferences
xfconf-query -c xfwm4 -p "/general/workspace_count" --set 4
xfconf-query -c xfwm4 -p "/general/cycle_workspaces" --set true
xfconf-query -c xfwm4 -p "/general/wrap_cycle" --set false
xfconf-query -c xfwm4 -p "/general/prevent_focus_stealing" --set true
xfconf-query -c thunar-volman -p "/autobrowse/enable" --set false
xfconf-query -c xsettings -p "/Net/ThemeName" --set "Greybird-dark"
xfconf-query -c xfce4-desktop -p "/desktop-icons/primary" --set true
xfconf-query -c xfce4-desktop -p "/desktop-icons/file-icons/show-home" --set false
xfconf-query -c xfce4-desktop -p "/desktop-icons/file-icons/show-trash" --set false
xfconf-query -c xfce4-desktop -p "/desktop-icons/file-icons/show-filesystem" --set true
xfconf-query -c xfce4-desktop -p "/desktop-icons/file-icons/show-removable" --set true

# Power manager on battery and AC
xfconf-query -c xfce4-power-manager -p "/xfce4-power-manager/blank-on-battery" --set 10
xfconf-query -c xfce4-power-manager -p "/xfce4-power-manager/dpms-on-battery-sleep" --set 30
xfconf-query -c xfce4-power-manager -p "/xfce4-power-manager/dpms-on-battery-off" --set 60
xfconf-query -c xfce4-power-manager -p "/xfce4-power-manager/blank-on-ac" --set 0
xfconf-query -c xfce4-power-manager -p "/xfce4-power-manager/dpms-on-ac-sleep" --set 0
xfconf-query -c xfce4-power-manager -p "/xfce4-power-manager/dpms-on-ac-off" --set 0

xfconf-query -c xfce4-panel -p "/plugins/plugin-10/digital-format" --set "%a %d %b %H:%M"
xfconf-query -c xfce4-panel -p "/plugins/plugin-10/timezone" --create --type string --set "EST"

# Add workspace switcher and logout action widget to top bar.
# Each new panel gets a new ID so confirm that the additions start at 11.
panel_count=$(xfconf-query -c xfce4-panel -p "/panels/panel-0/plugin-ids" | tail -n +3 | wc -l)
if [ "${panel_count}" -lt "11" ]; then
    xfce4-panel --add=pager         # ID 11
    xfce4-panel --add=actions       # ID 12
    xfce4-panel --add=separator     # ID 13
    xfce4-panel --add=separator     # ID 14
    xfce4-panel --add=separator     # ID 15

    xfconf-query -c xfce4-panel -p "/panels/panel-0/plugin-ids" \
        --set 1  --set 2  --set 3  --set 4  \
        --set 11 --set 13 --set 5  --set 6  \
        --set 7  --set 8  --set 9  --set 14 \
        --set 10 --set 13 --set 12
fi

# Setup wallpapers if available.
# Kinda lame: just look for wallpapers.tar.xz next to parent directory of dotfiles
script_dir=$(dirname $(reaadlink $0))
wallpapers=${script_dir}/../../wallpapers.tar.xz

if [ -f ${wallpapers} ]; then
    cp ${wallpapers} ~/Pictures/
    (cd ~/Pictures && tar -xvpf $(basename ${wallpapers}))
fi

