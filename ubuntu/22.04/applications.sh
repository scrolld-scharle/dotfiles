#!/bin/bash

# Google Chrome
wget -q -O - https://dl-ssl.google.com/linux/linux_signing_key.pub | sudo apt-key add -
sudo add-apt-repository -y "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main"

sudo apt -y update
sudo apt -y upgrade

sudo apt install -y         \
    exfatprogs              \
    flameshot               \
    gnome-disk-utility      \
    google-chrome-stable    \
    gvfs                    \
    libllvm11               \
    libtinfo5               \
    net-tools               \
    netcat                  \
    ristretto               \
    redshift                \
    redshift-gtk            \
    snap                    \
    universal-ctags         \
    variety

sudo snap install clion --classic
sudo snap install element-desktop
sudo snap install remmina       # RDP client
sudo snap install vlc

# Cleanup the duplicate entry that is created
sudo rm -rf /etc/apt/sources.list.d/archive_uri-http_dl_google_com_linux_chrome*
