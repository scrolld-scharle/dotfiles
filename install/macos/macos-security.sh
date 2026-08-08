#!/bin/bash
# Purpose: Apply security/privacy settings for a dev machine that needs inbound
#          access. Uses sudo and enables SSH remote login, so this is intended
#          to be run deliberately rather than silently on every apply.

set -euo pipefail

#
# Application firewall
#
echo "Configuring the application firewall"

FW="/usr/libexec/ApplicationFirewall/socketfilterfw"

# Firewall on with stealth mode (don't respond to probes), allowing signed
# software automatically to avoid a flood of approval prompts. Note: the
# --setloggingmode setter was removed in macOS 26, so firewall logging is no
# longer toggleable from the CLI and is left at the system default.
sudo "${FW}" --setglobalstate on
sudo "${FW}" --setstealthmode on
sudo "${FW}" --setallowsigned on
sudo "${FW}" --setallowsignedapp on

#
# SSH remote login (inbound access wanted on this machine)
#
echo "Enabling SSH remote login"
sudo systemsetup -f -setremotelogin on

#
# AirDrop
#
echo "Disabling AirDrop"
defaults write com.apple.NetworkBrowser DisableAirDrop -bool true

#
# Apple Remote Desktop / remote management
#
echo "Deactivating Remote Desktop and remote management"

ARD_KICKSTART="/System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart"
if [[ -x "${ARD_KICKSTART}" ]]; then
    sudo "${ARD_KICKSTART}" -deactivate -stop
    sudo "${ARD_KICKSTART}" -deactivate -configure -access -off
fi

# Clean up remote-management state and preferences (quoted paths; the original
# had a "Preferenences" typo and a stray space that could rm the wrong target).
sudo rm -rf /var/db/RemoteManagement
sudo rm -f "/Library/Preferences/com.apple.RemoteDesktop.plist"
# SIP protects this directory itself: root can delete its *contents* but cannot
# unlink the directory, which returns EPERM ("Operation not permitted") on any
# stock macOS install. Emptying it is the goal, so tolerate the leftover husk
# rather than letting `set -e` abort everything below.
sudo rm -rf "/Library/Application Support/Apple/Remote Desktop" 2>/dev/null ||
    echo "  (contents removed; the directory itself is SIP-protected and remains)"
rm -rf "${HOME}/Library/Application Support/Remote Desktop"
rm -rf "${HOME}/Library/Containers/com.apple.RemoteDesktop"

#
# iCloud
#
echo "Saving new documents locally by default"
defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false

echo "Restarting Finder to apply changes"
killall Finder 2>/dev/null || true
