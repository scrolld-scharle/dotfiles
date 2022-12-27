#!/bin/bash

# Google Chrome
wget -q -O - https://dl-ssl.google.com/linux/linux_signing_key.pub | sudo apt-key add -
sudo add-apt-repository -y "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main"

sudo apt -y update
sudo apt -y upgrade

sudo apt install -y         \
    ctags                   \
    exfat-utils             \
    flameshot               \
    gajim                   \
    gnome-disk-utility      \
    google-chrome-stable    \
    gvfs                    \
    gvfs-bin                \
    redshift                \
    redshift-gtk            \
    snap                    \
    virtualbox

sudo snap install clion --classic
sudo snap install remmina       # RDP client
sudo snap install vlc
