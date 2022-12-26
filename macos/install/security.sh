#!/bin/bash

#
# Apply security and privacy enhancing settings using commandline utilities
#

set -eux

## Enable FileVault fulldisk encryption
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

# Disable disk image verification
defaults write com.apple.frameworks.diskimages skip-verify -bool true
defaults write com.apple.frameworks.diskimages skip-verify-locked -bool true
defaults write com.apple.frameworks.diskimages skip-verify-remote -bool true

# Deactivate remote management service and remote desktop
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart -deactivate -stop
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart -deactivate -configure -access -off
sudo rm -rf /var/db/RemoteManagement
sudo defaults delete /Library/Preferenences/com.apple.RemoteDesktop.plist || true
defaults delete ~/Library/Application\ Support/Apple/Remote\ Desktop/ || true
sudo rm -rf /Library/Application \ Support/Apple/Remote\ Desktop/
rm -rf ~/Library/Application\ Support/Remote\ Desktop/
rm -rf ~/Library/Containers/com.apple.RemoteDesktop

# Disable IR remote receiver
sudo defaults write /Library/Preferences/com.apple.driver.AppleIRController DeviceEnabled -int 0

echo "Enabling other security protections"

# Prevent launching of captive portal assistant (use web-browser)
sudo defaults write /Library/Preferences/SystemConfiguration/com.apple.captive.control Active -bool false

# Disable AirDrop
defaults write com.apple.NetworkBrowser DisableAirDrop -bool YES

# Disable BonJour
sudo defaults write /System/Library/LaunchDaemons/com.apple.mDNSResponder ProgramArguments -array-add "-NoMulticastAdvertisements" || true

# Disable Spotlight
sudo launchctl unload -w /System/Library/LaunchDaemons/com.apple.metadata.mds.plist

# Don't save documents to iCloud
sudo defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false

# Disable the crash reporter
sudo defaults write com.apple.CrashReporter DialogType -string "none"

# Enable SSH
sudo systemsetup -setremotelogin on

# Set screen lock as soon as the screensaver starts
#sudo defaults write com.apple.screensaver askForPassword -int 1
#sudo defaults write com.apple.screensaver askForPasswordDelay -int 0
