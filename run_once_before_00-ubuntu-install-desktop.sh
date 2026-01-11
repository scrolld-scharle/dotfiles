#!/bin/bash
set -eux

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

# Install nala, a pretty wrapper for apt
sudo apt install -y -q nala

# Install a minimal xfce desktop
sudo nala install -y --no-install-recommends xubuntu-core
