#!/bin/bash

# Flex
sudo add-apt-repository ppa:nathan-renniewaldock/flux

# Google Chrome
wget -q -O - https://dl-ssl.google.com/linux/linux_signing_key.pub | sudo apt-key add -
sudo add-apt-repository "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main"

# Monodevelop
sudo apt install -y apt-transport-https dirmngr
sudo apt-key adv --keyserver hkp://keyserver.ubuntu.com:80 --recv-keys 3FA7E0328081BFF6A14DA29AA6A19B38D3D831EF
sudo add-apt-repository "deb https://download.mono-project.com/repo/ubuntu vs-bionic main"

# Virtualbox
wget -q https://www.virtualbox.org/download/oracle_vbox_2016.asc -O- | sudo apt-key add -
wget -q https://www.virtualbox.org/download/oracle_vbox.asc -O- | sudo apt-key add -
sudo add-apt-repository "deb [arch=amd64] http://download.virtualbox.org/virtualbox/debian bionic contrib"

sudo apt -y update
sudo apt -y upgrade

sudo apt install -y         \
    fluxgui                 \
    gajim                   \
    google-chrome-stable    \
    gvfs                    \
    gvfs-bin                \
    monodevelop             \
    snap                    \
    virtualbox-6.0

sudo snap install clion --classic
#sudo snap install pycharm-community --classic  # Superceded by CLion
sudo snap install vlc
