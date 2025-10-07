#!/bin/bash

#
# Install user applications (including graphical desktop) and apply
# configuration using stow, a symlink farm manager, to manage the symlinks.
#
# Search online for "Using GNU Stow to manage dotfiles".
#

set -eux

sudo apt -y update
sudo apt -y upgrade

sudo apt -y install localepurge

sudo apt -y install         \
    adb                     \
    apt-transport-https     \
    autofs                  \
    binutils-multiarch      \
    build-essential         \
    cscope                  \
    curl                    \
    deborphan               \
    diffutils               \
    dos2unix                \
    expect                  \
    fd-find                 \
    gdb                     \
    git                     \
    glibc-doc               \
    gpg                     \
    gparted                 \
    grc                     \
    gvfs                    \
    iperf                   \
    ipython3                \
    kleopatra               \
    libbz2-dev              \
    libffi-dev              \
    liblz1                  \
    liblz-dev               \
    liblzma5                \
    liblzma-dev             \
    libnss3-tools           \
    libreadline-dev         \
    libssl-dev              \
    libsqlite3-dev          \
    manpages-posix-dev      \
    ncdu                    \
    nmap                    \
    pv                      \
    python3-autopep8        \
    python3-pip             \
    python3-venv            \
    rsync                   \
    scdaemon                \
    silversearcher-ag       \
    ssh                     \
    socat                   \
    sqlite3                 \
    stow                    \
    strace                  \
    tree                    \
    terminator              \
    tmux                    \
    unzip                   \
    wget                    \
    vim                     \
    zlib1g-dev

sudo apt remove -y nano || true

version=$(lsb_release -sr)
scriptdir=$(dirname "$0")
versiondir="${scriptdir}/${version}"

# Install any version-specific applications
if [ -d ${versiondir} ]; then
    . ${versiondir}/applications.sh
fi

# Dell XPS 15 7590 and Macbook are special snowflakes
if (sudo dmidecode --string system-product-name | grep -q 'XPS 15 7590'); then
    . xps_15_7590/install.sh
elif (sudo dmidecode --string system-product-name | grep -q 'MacBookPro11'); then
    . macbook_pro_11/install.sh
fi

# Customize apt, cannot use stow to point root symlinks into user dir :(
sudo rm -f /etc/apt/apt.conf.d/98timeout
(cd $HOME/dotfiles && sudo cp -prf ubuntu/apt/etc/apt/apt.conf.d/* /etc/apt/apt.conf.d/)

#
# Enable Magic SysRq
# Alt + SysRq + r = take keyboard out of raw mode
# Alt + SysRq + k = kills programs on current virtual console
# Alt + SysRq + reisub = [delay between each letter] cleanly reboot system
#
sudo sed -i 's/kernel.sysrq = .*/kernel.sysrq = 1/g' /etc/sysctl.d/10-magic-sysrq.conf

# Customize bash, anything referred to by user bash scripts should be installed here.
rm -f $HOME/.bashrc
rm -f $HOME/.bash_profile
rm -f $HOME/.bash_logout
rm -f $HOME/.profile
(cd $HOME/dotfiles && stow --target=.. --dir=common bash)
[[ -f $HOME/.bash_history ]] && mv $HOME/.bash_history $HOME/.bash/history

# Customize readline behavior
rm -f $HOME/.inputrc
(cd $HOME/dotfiles && stow --target=.. --dir=common readline)

# Customize vim
(cd $HOME/dotfiles && stow --target=.. --dir=common vim)
[[ -f $HOME/.viminfo ]] && mv $HOME/.viminfo $HOME/.vim/

# Customize git
(cd $HOME/dotfiles && stow --target=.. --dir=common git)

# Customize gdb
rm -f $HOME/.gdbinit
(cd $HOME/dotfiles && stow --target=.. --dir=common gdb)

# Customize tmux
(cd $HOME/dotfiles && stow --target=.. --dir=ubuntu tmux)

# Show system logs during boot
sudo sed -E -i 's/(GRUB_CMDLINE_LINUX_DEFAULT)=\"(.*)\"/\1=\"\"/g' /etc/default/grub
sudo update-grub

# Perform version-specific customization
if [ -d ${versiondir} ]; then
    . ${versiondir}/config.sh
fi

# snowflake command for macbook
xinput set-prop bcm5974 "libinput Natural Scrolling Enabled" 0

#sudo deborphan | xargs sudo apt -y remove --purge
sudo apt -y autoremove
sudo apt -y purge
sudo apt -y clean

echo "+ SUCCESSFUL INSTALL"
echo "+ YOU MAY NEED TO LOGOUT AND/OR REBOOT FOR ALL CHANGES TO TAKE EFFECT"
