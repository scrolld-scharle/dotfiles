#!/bin/bash
# Purpose: Apply macOS UI/UX defaults (Finder, Dock, Spaces, input, apps).

set -euo pipefail

#
# Finder
#
echo "Configuring Finder"

# Show all filename extensions and hidden files; unhide ~/Library and /Volumes.
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder AppleShowAllFiles -bool true
chflags nohidden ~/Library
sudo chflags nohidden /Volumes

# List view by default, with the path bar, full POSIX path in title, status bar.
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder _FXShowPosixPathInTitle -bool true
defaults write com.apple.finder ShowStatusBar -bool true

# New windows open at ~; searches scope to the current folder.
defaults write com.apple.finder NewWindowTarget -string "PfLo"
defaults write com.apple.finder NewWindowTargetPath -string "file://${HOME}"
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"

# Add a Quit menu item and stop nagging on file-extension changes.
defaults write com.apple.finder QuitMenuItem -bool true
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false

# Remove the Tags section from the sidebar entirely.
defaults write com.apple.finder FavoriteTagNames -array ""
defaults write com.apple.finder ShowRecentTags -bool false

#
# Dock
#
echo "Configuring Dock"

# 36px icons.
defaults write com.apple.dock tilesize -int 36

# Scale minimize effect; minimize windows into their app icon.
defaults write com.apple.dock mineffect -string "scale"
defaults write com.apple.dock minimize-to-application -bool true

# Instant autohide (no delay/animation) and no app-launch bounce.
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0
defaults write com.apple.dock launchanim -bool false

# Spring-loading on all Dock items; show hidden apps' icons dimmed.
defaults write com.apple.dock enable-spring-load-actions-on-all-items -bool true
defaults write com.apple.dock showhidden -bool true

defaults write com.apple.dock no-bouncing -bool true

# Curate the Dock: wipe it and pin our apps (Dock is restarted at the end).
dockutil --no-restart --remove all
dockutil --no-restart --add /Applications/iTerm.app
dockutil --no-restart --add "/Applications/Google Chrome.app"
dockutil --no-restart --add /Applications/VLC.app
dockutil --no-restart --add "/System/Applications/System Settings.app"

#
# Mission Control / Spaces
#
echo "Configuring Mission Control"

# Don't auto-rearrange Spaces by most recent use.
defaults write com.apple.dock mru-spaces -bool false

# Classic Exposé (don't group by app) and a faster animation.
defaults write com.apple.dock expose-group-by-app -bool false
defaults write com.apple.dock expose-animation-duration -float 0.1

#
# Typing & input
#
echo "Configuring input"

# Disable smart dashes and quotes (annoying when writing code).
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false

# Tap-to-click.
defaults -currentHost write -globalDomain com.apple.mouse.tapBehavior -int 1

# Disable "natural" scrolling; enable full keyboard access for all controls.
defaults write NSGlobalDomain com.apple.swipescrolldirection -bool false
defaults write NSGlobalDomain AppleKeyboardUIMode -int 3

# Disable the input-source switcher shortcuts (⌃Space, ⌃⌥Space).
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 60 \
  '{ enabled = 0; value = { parameters = (32, 49, 262144); type = standard; }; }'
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 61 \
  '{ enabled = 0; value = { parameters = (32, 49, 786432); type = standard; }; }'

# Disable the emoji picker shortcut (⌃⌘Space).
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 222 \
  '{ enabled = 0; value = { parameters = (32, 49, 1310720); type = standard; }; }'

#
# Desktop & general UI
#
echo "Configuring desktop and general UI"

# Always show scrollbars.
defaults write NSGlobalDomain AppleShowScrollBars -string "Always"

# Expand the save and print panels by default.
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true

# Show external drives, servers, and removable media on the desktop.
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
defaults write com.apple.finder ShowMountedServersOnDesktop -bool true
defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool true

# Fewer "are you sure?" prompts: app-quarantine open dialog and empty-Trash.
defaults write com.apple.LaunchServices LSQuarantine -bool false
defaults write com.apple.finder WarnOnEmptyTrash -bool false

# Never save the session at logout, so the logout dialog's "reopen windows"
# box stays off. SkipRestartTALWarning kills the post-crash "reopen the apps
# that were open?" prompt; it's undocumented, read only by loginwindow.
defaults write com.apple.loginwindow TALLogoutSavesState -bool false
defaults write com.apple.loginwindow SkipRestartTALWarning -bool true

# Don't write .DS_Store files on network shares or USB drives.
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

#
# App-level defaults
#
echo "Configuring individual apps"

# TextEdit: plain text with UTF-8 encoding by default.
defaults write com.apple.TextEdit RichText -int 0
defaults write com.apple.TextEdit PlainTextEncoding -int 4
defaults write com.apple.TextEdit PlainTextEncodingForWrite -int 4

# Chrome (+ Canary): disable the two-finger back-swipe navigation.
defaults write com.google.Chrome AppleEnableSwipeNavigateWithScrolls -bool false
defaults write com.google.Chrome.canary AppleEnableSwipeNavigateWithScrolls -bool false

# Chrome (+ Canary): use the native print dialog, expanded by default.
defaults write com.google.Chrome DisablePrintPreview -bool true
defaults write com.google.Chrome.canary DisablePrintPreview -bool true
defaults write com.google.Chrome PMPrintingExpandedStateForPrint2 -bool true
defaults write com.google.Chrome.canary PMPrintingExpandedStateForPrint2 -bool true

# Photos: don't auto-open when a device or camera is plugged in.
defaults -currentHost write com.apple.ImageCapture disableHotPlug -bool true

#
# Spotlight
#
echo "Reindexing /Applications for Spotlight"
mdimport /Applications

#
# Apply
#
echo "Restarting Finder and Dock to apply changes"
killall Finder Dock SystemUIServer 2>/dev/null || true
