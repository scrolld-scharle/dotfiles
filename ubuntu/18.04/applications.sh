#!/bin/bash

# Google Chrome
wget -q -O - https://dl-ssl.google.com/linux/linux_signing_key.pub | sudo apt-key add -
sudo add-apt-repository "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main"

#
# XXX: As of 201907 installing monodevelop from MS's repos breaks the ubuntu install
#
# Monodevelop
sudo apt install -y apt-transport-https dirmngr
sudo apt-key adv --keyserver hkp://keyserver.ubuntu.com:80 --recv-keys 3FA7E0328081BFF6A14DA29AA6A19B38D3D831EF
sudo add-apt-repository "deb https://download.mono-project.com/repo/ubuntu vs-bionic main"

sudo apt -y update
sudo apt -y upgrade

sudo apt install -y         \
    flameshot               \
    gajim                   \
    gnome-disk-utility      \
    google-chrome-stable    \
    gvfs                    \
    gvfs-bin                \
    mono-devel              \
    redshift                \
    redshift-gtk            \
    snap                    \
    virtualbox

sudo snap install clion --classic
sudo snap install remmina       # RDP client
sudo snap install vlc
