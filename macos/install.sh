#!/bin/bash

#
# Install user applications using homebrew and apply configuration using stow
# (Search online for "Using GNU Stow to manage dotfiles").
#
# Apply security and privacy settings using OSX commandline utilities.
#
# The security, privacy, and convenience enhancing settings adapted from:
#  https://github.com/drduh/OS-X-Security-and-Privacy-Guide
#  https://github.com/herrbischoff/awesome-osx-command-line
#  https://github.com/donnemartin/dev-setup/blob/master/osx.sh
#  https://github.com/mathiasbynens/dotfiles/blob/master/.osx
#

set -eu

echo "Installing applications, security enhancements, and UI customizations"

# Keep-alive: update existing `sudo` time stamp until finished
while true; do sudo -n true; sleep 600s; kill -0 "$$" || exit; done 2>/dev/null &

# Kill any open system prefs windows
osascript -e 'tell application "System Preferences" to quit'

# Set the timezone; see `sudo systemsetup -listtimezones` for other values
sudo systemsetup -settimezone "America/New_York" > /dev/null

HOSTNAME="macos-10-14"
echo "Setting computer name to ${HOSTNAME}"
sudo scutil --set ComputerName ${HOSTNAME}
sudo scutil --set HostName ${HOSTNAME}
sudo scutil --set LocalHostName ${HOSTNAME}
sudo defaults write /Library/Preferences/SystemConfiguration/com.apple.smb.server NetBIOSName -string ${HOSTNAME}

echo "Updating installed software"
sudo softwareupdate -ia --restart

echo "Installing xcode commandline tools"
[[ -z $(xcode-select -p) ]] && xcode-select --install

echo "Installing the homebrew kickass package manager for MacOS"
[[ -z $(which brew) ]] && \
    echo -e "\n" | \
    /usr/bin/ruby -e \
    "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/master/install)"
brew update

echo "Installing needed utilities for bootstrap"
brew install bash coreutils dockutil stow wget

# Use the updated bash
newshell="$(brew --prefix)/bin/bash"
if [[ $(grep -q "$newshell" /etc/shells) == 1 ]]; then
    echo $newshell | sudo tee -a /etc/shells >/dev/null
    chsh -s $newshell
fi

echo "Installing user configuration for commandline utilities"
(cd $HOME/dotfiles && stow --target=.. --dir=common git)

# Customize bash
rm -rf \
    $HOME/.bashrc \
    $HOME/.bash_profile \
    $HOME/.bash_logout \
    $HOME/.profile \
    $HOME/.bash_sessions
(cd $HOME/dotfiles && stow --target=.. --dir=common bash)
(cd $HOME/dotfiles && stow --target=.. --dir=macos bash)
[[ -f $HOME/.bash_history ]] && mv $HOME/.bash_history $HOME/.bash/history

# Install and customize vim
brew install vim
(cd $HOME/dotfiles && stow --target=.. --dir=common vim)
[[ -f $HOME/.viminfo ]] && mv $HOME/.viminfo $HOME/.vim/

# .ssh/ssh_config
[[ ! -e $HOME/.ssh ]] && mkdir $HOME/.ssh && chmod 700 $HOME/.ssh
(cd $HOME/dotfiles && stow --target=.. --dir=common ssh)

# Install and customize screen
brew install screen
(cd $HOME/dotfiles && stow --target=.. --dir=ubuntu screen)

# Customize readline behavior
(cd $HOME/dotfiles && stow --target=.. --dir=common readline)

# Install todotxt
(cd $HOME/dotfiles && stow --target=.. --dir=common todotxt)

# Install pyenv and a handful of python versions
if [[ -n "$MACOS_INSTALL_PYENV" ]]; then
    [[ ! -d ~/.pyenv ]] && curl https://pyenv.run | bash

    # github.com/pyenv/pyenv/issues/1746 (Build failed on macos Big Sur)
    export CFLAGS="-I$(brew --prefix openssl)/include -I$(brew --prefix bzip2)/include -I$(brew --prefix readline)/include -I$(xcrun
    --show-sdk-path)/usr/include"
    export LDFLAGS="-L$(brew --prefix openssl)/lib -L$(brew --prefix readline)/lib -L$(brew --prefix zlib)/lib -L$(brew --prefix bzip2)/lib -L$(xcrun
    --show-sdk-path)/usr/lib"

    PATCH_URL=https://github.com/python/cpython/commit/8ea6353.patch\?full_index\=1

    (pyenv update)
    (pyenv install --patch 3.6.5 < <(curl -sSL ${PATCH_URL}))   # Ubuntu 18.04
    (pyenv install 3.8.5)                                       # Ubuntu 20.04
    (pyenv install --patch 3.6.7 < <(curl -sSL ${PATCH_URL}))   # Macos Mojave
    (pyenv install --patch 3.7.3 < <(curl -sSL ${PATCH_URL}))   # Macos Catalina
    (pyenv install 3.9.1)                                       # Macos Big Sur
else
    "Skipping pyenv install, use MACOS_INSTALL_PYENV=1 to enable"
fi

# Install and customize additional applications
. install/applications.sh

# Apply security and privacy setings
. install/security.sh

# Apply additional preferences
. install/preferences.sh

# Cleanup homebrew cache
brew prune || true
brew cleanup -s
rm -rf $(brew --cache)
brew doctor || true

echo "***"
echo "*** INSTALLATION COMPLETE."
echo "*** YOU SHOULD REBOOT FOR CHANGES TO TAKE EFFECT."
echo "***"

