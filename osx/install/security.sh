#!/bin/bash

#
# Apply security and privacy enhancing settings using commandline utilities
#

set -eux

# Enable FileVault fulldisk encryption
echo "Enabling FileVault disk encryption"
fdestatus=$(sudo fdesetup status)
[[ "$fdestatus" == *"is Off"* && "$fdestatus" != *"but"* ]] && \
    sudo fdesetup enable --user ${USER}

# Evict FileVault keys from memory during hibernation
sudo pmset -a destroyfvkeyonstandby 1
sudo pmset -a hibernatemode 25

# Enable firewall, logging, and stealth mode
echo "Enabling firewall"
sudo defaults write /Library/Preferences/com.apple.alf globalstate -bool true
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on
sudo defaults write /Library/Preferences/com.apple.alf loggingenabled -bool true
/usr/libexec/ApplicationFirewall/socketfilterfw --setloggingmode on
sudo defaults write /Library/Preferences/com.apple.alf allowsignedenabled -bool false
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setallowsigned off

# Install domain root CA
#  -d Add to admin certificate store, -r result, -k keychain
# sudo security add-trusted-cert -d -r trustRoot -k "/Library/Keychains/System.keychain" dotfiles_private/rootca/spencerburdette.com.root.cert.pem

# Disable IR remote receiver
sudo defaults write /Library/Preferences/com.apple.driver.AppleIRController DeviceEnabled -int 0

echo "Enabling other security protections"

# Prevent launching of captive portal assistant (use web-browser)
sudo defaults write /Library/Preferences/SystemConfiguration/com.apple.captive.control Active -bool false

# Disable BonJour
sudo defaults write /System/Library/LaunchDaemons/com.apple.mDNSResponder ProgramArguments -array-add "-NoMulticastAdvertisements" || true

# Disable Spotlight
sudo launchctl unload -w /System/Library/LaunchDaemons/com.apple.metadata.mds.plist

# Don't save documents to iCloud
sudo defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false

# Disable the crash reporter
sudo defaults write com.apple.CrashReporter DialogType -string "none"

# Set screen lock as soon as the screensaver starts
#sudo defaults write com.apple.screensaver askForPassword -int 1
#sudo defaults write com.apple.screensaver askForPasswordDelay -int 0
