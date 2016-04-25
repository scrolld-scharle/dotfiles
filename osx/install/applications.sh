#!/bin/bash

#
# Use homebrew to install additional applications
#

set -eu

echo "Installing updated commandline utilities"
brew install \
    cscope \
    ctags \
    binutils \
    diffutils \
    findutils \
    git \
    gnu-indent \
    gnu-sed \
    gnu-tar \
    gnu-which \
    grep \
    gzip \
    nmap \
    rsync \
    screen \
    tree \
    wget

echo "Installing favorite GUI apps"
brew install \
    Caskroom/cask/evernote \
    Caskroom/cask/flux \
    Caskroom/cask/google-chrome \
    Caskroom/cask/iterm2 \
    Caskroom/cask/karabiner \
    Caskroom/cask/mac-linux-usb-loader \
    Caskroom/cask/thunderbird \
    Caskroom/cask/tunnelblick \
    Caskroom/cask/vlc

# Check for software updates daily, not just once per week
sudo defaults write com.apple.SoftwareUpdate ScheduleFrequency -int 1

# Restore Karibiner key remappings
rm -f ~/Library/Preferences/org.pqrs.Karibiner.plist
(cd $HOME/dotfiles && stow --target=.. --dir=osx Karibiner)

# Restore iterm2 settings
rm -f ~/Library/Preferences/com.googlecode.iterm2.plist
(cd $HOME/dotfiles && stow --target=.. --dir=osx iTerm2)

# Prevent Photos from opening automatically when devices are plugged in
sudo defaults -currentHost write com.apple.ImageCapture disableHotPlug -bool true

# Disable radio stations in iTunes
defaults write com.apple.iTunes disableRadio -bool true

# Plain text mode by default in TextEdit
defaults write com.apple.TextEdit RichText -int 0
defaults write com.apple.TextEdit PlainTextEncoding -int 4
defaults write com.apple.TextEdit PlainTextEncodingForWrite -int 4

# Disable the all too sensitive backswipe on trackpads
defaults write com.google.Chrome AppleEnableSwipeNavigateWithScrolls -bool false
defaults write com.google.Chrome.canary AppleEnableSwipeNavigateWithScrolls -bool false

# Use the system-native print preview dialog
defaults write com.google.Chrome DisablePrintPreview -bool true
defaults write com.google.Chrome.canary DisablePrintPreview -bool true

# Expand the print dialog by default
defaults write com.google.Chrome PMPrintingExpandedStateForPrint2 -bool true
defaults write com.google.Chrome.canary PMPrintingExpandedStateForPrint2 -bool true

# Open chrome to the favorite extension and app installation pages
camelizer="https://chrome.google.com/webstore/detail/the-camelizer/ghnomdcacenbmilgjigehppbamfndblo?hl=en-US"
evernote="https://chrome.google.com/webstore/detail/evernote-web/lbfehkoinhhcknnbdgnnmjhiladcgbol?hl=en-US"
lastpass="https://chrome.google.com/webstore/detail/lastpass-free-password-ma/hdokiejnpimakedhajhdlcegeplioahd?hl=en-US"
piaprofile="https://www.privateinternetaccess.com/openvpn/openvpn.zip"
snapapp="https://itunes.apple.com/us/app/snap/id418073146?mt=12#"
ublockorigin="https://chrome.google.com/webstore/detail/ublock-origin/cjpalhdlnbpafiamejdnhcphjbkeiagm?hl=en-US"
open ~/Applications/Google\ Chrome.app --args $camelizer $evernote $lastpass $piaprofile $snapapp $ublockorigin

# Restore Snap app settings
rm -f ~/Library/Preferences/com.iktm.snap.plist
(cd $HOME/dotfiles && stow --target=.. --dir=osx snap)

# Restore keyboard shortcuts and start Karabiner and Snap at login
rm -f ~/Library/Preferences/com.apple.symbolichotkeys.plist
rm -f ~/Library/Preferences/com.apple.loginitems.plist
(cd $HOME/dotfiles && stow --target=.. --dir=osx apple)

# Setup the dock
read -p "Hit RETURN when finished installing apps via Chrome and the App Store..."

defaults write com.apple.dock persistent-apps -array
dockutil --add '/Applications/Launchpad.app' --position 2
dockutil --add '~/Applications/iTerm.app' --position 3
dockutil --add '~/Applications/Google Chrome.app' --position 4
dockutil --add '~/Applications/Thunderbird.app' --position 5
dockutil --add '~/Applications/Evernote.app' --position 6
dockutil --add '/Applications/System Preferences.app' --position 7
dockutil --add '~/Documents/' --replacing 'Documents' --view fan

brew cleanup

