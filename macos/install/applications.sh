#!/bin/bash

#
# Use homebrew to install additional applications
#

set -eu

echo "Installing updated commandline utilities"
brew install \
    bash-completion@2 \
    brew-cask-completion \
    binutils \
    bzip2 \
    cscope \
    ctags \
    binutils \
    diffutils \
    dos2unix \
    findutils \
    gdb \
    git \
    git-crypt \
    gnu-indent \
    gnu-sed \
    gnu-tar \
    gnu-which \
    gpg2 \
    grep \
    gzip \
    icdiff \
    iperf \
    ipython \
    lnav \
    ncdu \
    netcat \
    nmap \
    openssl \
    p7zip \
    pidof \
    pstree \
    pyenv \
    readline \
    rsync \
    screen \
    socat \
    sqlite3 \
    ssh-copy-id \
    the_silver_searcher \
    tree \
    xz \
    zlib

echo "Installing sshfs"
brew cask install osxfuse
brew install sshfs

echo "Installing favorite GUI apps"
brew cask install \
    balenaetcher \
    beyond-compare \
    flux \
    google-chrome \
    iterm2 \
    lastpass \
    powershell \
    pycharm \
    virtualbox \
    virtualbox-extension-pack \
    vlc

# Check for software updates daily, not just once per week
sudo defaults write com.apple.SoftwareUpdate ScheduleFrequency -int 1

# Restore iterm2 settings
rm -f ~/Library/Preferences/com.googlecode.iterm2.plist
(cd $HOME/dotfiles && stow --target=.. --dir=macos iTerm2)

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

defaults write com.apple.dock persistent-apps -array
dockutil --add '/Applications/Launchpad.app' --position 2
dockutil --add '/Applications/iTerm.app' --position 3
dockutil --add '/Applications/Google Chrome.app' --position 4
dockutil --add '/Applications/PyCharm.app' --position 5
dockutil --add '/Applications/VirtualBox.app' --position 6
dockutil --add '/Applications/System Preferences.app' --position 7
dockutil --add '~/Documents/' --replacing 'Documents' --view fan

# Rebuild the Launchpad Icon cache
sudo find /private/var/folders/ -name com.apple.dock.iconcache -exec rm {} \; || true
sudo find /private/var/folders/ -name com.apple.iconservices -exec rm -rf {} \; || true
sudo rm -rf /Library/Caches/com.apple.iconservices.store || true

find "${HOME}/Library/Application Support/Dock" -name "*-*.db" -maxdepth 1 -delete
defaults write com.apple.dock ResetLaunchPad -bool true
sudo defaults write com.apple.dock ResetLaunchPad -bool true
sudo killall Dock || true
