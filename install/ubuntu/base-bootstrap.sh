#!/bin/bash

set -eu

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
# Written whole rather than sed-edited: cloud images don't ship the file.
echo "kernel.sysrq = 1" | sudo tee /etc/sysctl.d/10-magic-sysrq.conf >/dev/null

# First boots have been seen persisting 0-byte index files while apt reports
# success; force a full refetch and prove universe resolves before continuing.
sudo rm -rf /var/lib/apt/lists/*
sudo apt update -q
apt-cache policy nala | grep -q Candidate || {
    echo "apt indexes incomplete after update" >&2
    exit 1
}

# Install nala, a pretty wrapper for apt
sudo apt install -y -q nala
