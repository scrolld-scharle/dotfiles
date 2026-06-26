#!/bin/bash

# Suppress "App was downloaded from internet" popup
xattr -dr com.apple.quarantine "/Applications/iTerm.app"

# Tell iterm to use a custom folder for preferences
defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true
defaults write com.googlecode.iterm2 PrefsCustomFolder -string "$HOME/.config/iterm2"

# Bash as the default shell
BREW_BASH="$(brew --prefix)/bin/bash"
grep -qxF "$BREW_BASH" /etc/shells || echo "$BREW_BASH" | sudo tee -a /etc/shells
sudo chsh -s "$BREW_BASH" "$SUDO_USER"
