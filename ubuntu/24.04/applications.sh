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
    net-tools               \
    netcat-traditional      \
    ristretto               \
    redshift                \
    redshift-gtk            \
    remmina                 \
    remmina-plugin-rdp      \
    remmina-plugin-vnc      \
    snap                    \
    thunar-archive-plugin   \
    universal-ctags         \
    variety                 \
    vlc

# Cleanup the duplicate entry that is created
sudo rm -rf /etc/apt/sources.list.d/archive_uri-http_dl_google_com_linux_chrome*

# Visual Studio Code
sudo apt install -y wget gpg
wget -qO- https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > microsoft.gpg
sudo install -D -o root -g root -m 644 microsoft.gpg /usr/share/keyrings/microsoft.gpg
rm -f microsoft.gpg

sudo bash -c "cat >| /etc/apt/sources.list.d/vscode.sources" << EOF
Types: deb
URIs: https://packages.microsoft.com/repos/code
Suites: stable
Components: main
Architectures: amd64,arm64,armhf
Signed-By: /usr/share/keyrings/microsoft.gpg
EOF

sudo apt install -y apt-transport-https
sudo apt update
sudo apt install -y code

# Packer
wget -O - https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(grep -oP '(?<=UBUNTU_CODENAME=).*' /etc/os-release || lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install packer

# Taskfile
curl -1sLf 'https://dl.cloudsmith.io/public/task/task/setup.deb.sh' | sudo -E bash

sudo apt install -y task
