#!/bin/bash

# Cannot set '-u' as DISPLAY env var will be tested
set -e

# Install a minimal xfce desktop
sudo nala install -y --no-install-recommends \
    xubuntu-core \
    gnome-disk-utility \
    thunar-archive-plugin \
    variety \
    xfce4-power-manager-plugins \
    xfce4-whiskermenu-plugin

if [ -z "${DISPLAY}" ]; then
    # Do not restart the service while logged in as no further scripts will run
    sudo service lightdm restart
fi
