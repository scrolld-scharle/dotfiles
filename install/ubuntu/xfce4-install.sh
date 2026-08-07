#!/bin/bash

# Cannot set '-u' as DISPLAY env var will be tested
set -e

# If sudo is required, use auth to not require it for later scripts.
# This allows the lengthy initial install to not require it multiple times.
# It will be undone at the end of `chezmoi apply`.
#
if ! sudo -n true 2>/dev/null; then
    echo "${USER} ALL=(ALL) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/99-"${USER}"-chezmoi-tmp
fi

# These files aren't managed by chezmoi per se, just copied once
APT_CONF_D=etc/apt/apt.conf.d
sudo cp "${CHEZMOI_SOURCE_DIR}/${APT_CONF_D}/"* /${APT_CONF_D}

#
# Enable Magic SysRq
# Alt + SysRq + r = take keyboard out of raw mode
# Alt + SysRq + k = kills programs on current virtual console
# Alt + SysRq + reisub = [delay between each letter] cleanly reboot system
#
sudo sed -i 's/kernel.sysrq = .*/kernel.sysrq = 1/g' /etc/sysctl.d/10-magic-sysrq.conf

sudo apt update -q

# Install nala, a pretty wrapper for apt
sudo apt install -y -q nala

# Install a minimal xfce desktop
sudo nala install -y --no-install-recommends \
    xubuntu-core \
    gnome-disk-utility \
    thunar-archive-plugin \
    variety \
    xfce4-whiskermenu-plugin

if [ -z "${DISPLAY}" ]; then
    # Do not restart the service while logged in as no further scripts will run
    sudo service lightdm restart
fi
