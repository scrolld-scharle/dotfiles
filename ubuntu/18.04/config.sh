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
# Fix for Dell touchpads registering two separate devices
#
sudo rm /usr/share/X11/xorg.conf.d/51-synaptics-quirks.conf
(cd $HOME/dotfiles && sudo stow --target=/usr/ --dir=ubuntu/18.04 xorg)
