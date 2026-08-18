#!/bin/bash
set -eu

google_pubkey="EB4C 1BFD 4F04 2F6D DDCC  EC91 7721 F63B D38B 4796"

if ! apt-key list | grep -q "${google_pubkey}"; then
    # Key fetched by chezmoi's linux_signing_key.pub external (online or vendor/).
    sudo apt-key add ~/.local/share/chrome/linux_signing_key.pub
    sudo add-apt-repository -y "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main"
fi

sudo nala update
sudo nala install google-chrome-stable -y

# Cleanup the duplicate entry that is created
sudo rm -rf /etc/apt/sources.list.d/archive_uri-http_dl_google_com_linux_chrome*

# Install the policy that turns off AI and telemetry
sudo mkdir -p /etc/opt/chrome/policies/managed
sudo cp -p ~/.local/share/chrome/policies/managed/managed_policies.json /etc/opt/chrome/policies/managed/

# Install the Ublock Origin Lite extension
sudo mkdir -p /opt/google/chrome/extensions
sudo cp ~/.local/share/chrome/extensions/* /opt/google/chrome/extensions/

