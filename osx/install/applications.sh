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
    cscope \
    ctags \
    binutils \
    diffutils \
    docker-completion \
    dos2unix \
    findutils \
    gdb \
    git \
    gnu-indent \
    gnu-sed \
    gnu-tar \
    gnu-which \
    grep \
    gzip \
    icdiff \
    iperf \
    ipython \
    lnav \
    ncdu \
    nmap \
    pidof \
    pstree \
    p7zip \
    rsync \
    screen \
    socat \
    ssh-copy-id \
    the_silver_searcher \
    tree \
    wget

echo "Installing sshfs"
brew cask install osxfuse
brew install sshfs

echo "Installing favorite GUI apps"
brew cask install \
    beyond-compare \
    docker \
    flux \
    iterm2 \
    little-snitch \
    powershell \
    pycharm \
    thunderbird \
    virtualbox \
    virtualbox-extension-pack \
    vlc

# Check for software updates daily, not just once per week
sudo defaults write com.apple.SoftwareUpdate ScheduleFrequency -int 1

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

defaults write com.apple.dock persistent-apps -array
dockutil --add '/Applications/Launchpad.app' --position 2
dockutil --add '/Applications/iTerm.app' --position 3
dockutil --add '/Applications/Thunderbird.app' --position 4
dockutil --add '/Applications/System Preferences.app' --position 5
dockutil --add '~/Documents/' --replacing 'Documents' --view fan
