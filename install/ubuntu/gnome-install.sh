#!/bin/bash

# Cannot set '-u' as DISPLAY env var will be tested
set -e

# Install a minimal GNOME desktop (GDM + gnome-shell, no full ubuntu-desktop)
sudo nala install -y --no-install-recommends \
    ubuntu-desktop-minimal \
    gnome-disk-utility

if [ -z "${DISPLAY}" ]; then
    # Do not restart the service while logged in as no further scripts will run
    sudo systemctl restart gdm3 2>/dev/null || sudo service gdm3 restart
fi
