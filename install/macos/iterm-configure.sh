#!/bin/bash
# Purpose: Point iTerm2 at its chezmoi-tracked prefs folder and make Homebrew
#          bash the login shell.

set -euo pipefail

# Suppress the "App was downloaded from the internet" popup, when iTerm exists.
if [[ -d "/Applications/iTerm.app" ]]; then
    xattr -dr com.apple.quarantine "/Applications/iTerm.app"
fi

# Tell iTerm2 to load preferences from the chezmoi-managed folder.
defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true
defaults write com.googlecode.iterm2 PrefsCustomFolder -string "${HOME}/.config/iterm2"

# Make Homebrew bash the login shell. chezmoi runs this script as the target
# user (not under sudo), so ${SUDO_USER} is empty here -- use the current user.
BREW_BASH="$(brew --prefix)/bin/bash"
TARGET_USER="$(id -un)"

grep -qxF "${BREW_BASH}" /etc/shells || echo "${BREW_BASH}" | sudo tee -a /etc/shells >/dev/null

CURRENT_SHELL="$(dscl . -read "/Users/${TARGET_USER}" UserShell 2>/dev/null | awk '{print $2}')"
if [[ "${CURRENT_SHELL}" != "${BREW_BASH}" ]]; then
    sudo chsh -s "${BREW_BASH}" "${TARGET_USER}"
fi
