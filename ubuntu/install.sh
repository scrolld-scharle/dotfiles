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
    fd-find                 \
    gdb                     \
    git                     \
    git-crypt               \
    glibc-doc               \
    gpg                     \
    gparted                 \
    grc                     \
    gvfs                    \
    iperf                   \
    ipython3                \
    keepass2                \
    kleopatra               \
    libbz2-dev              \
    libffi-dev              \
    libllvm11               \
    liblz1                  \
    liblz-dev               \
    liblzma5                \
    liblzma-dev             \
    libreadline-dev         \
    libssl-dev              \
    libsqlite3-dev          \
    libtinfo5               \
    manpages-posix-dev      \
    netcat                  \
    ncdu                    \
    nmap                    \
    pv                      \
    python3-autopep8        \
    python3-pip             \
    python3-venv            \
    rsync                   \
    scdaemon                \
    screen                  \
    silversearcher-ag       \
    ssh                     \
    sshfs                   \
    screen                  \
    socat                   \
    sqlite3                 \
    stow                    \
    strace                  \
    tree                    \
    terminator              \
    thunderbird             \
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

# Dell XPS 15 7590 is a special snowflake
if (sudo dmidecode --string system-product-name | grep -q 'XPS 15 7590'); then
    . xps_15_7590/install.sh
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

# Customize git
(cd $HOME/dotfiles && stow --target=.. --dir=common git)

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

# Customize gdb
rm -f $HOME/.gdbinit
(cd $HOME/dotfiles && stow --target=.. --dir=common gdb)

# Customize screen and tmux
(cd $HOME/dotfiles && stow --target=.. --dir=ubuntu screen)
(cd $HOME/dotfiles && stow --target=.. --dir=ubuntu tmux)

# Install todotxt
(cd $HOME/dotfiles && stow --target=.. --dir=common todotxt)

[[ -f $HOME/dotfiles/common/gpg/pubkeys.asc ]] && gpg --import $HOME/dotfiles/common/gpg/pubkeys.asc

#
# Unlock the encrypted data, if possible
#
if ! (cd $HOME/dotfiles && git-crypt unlock); then
    echo "WARNING: Unable to decrypt sensitive key files. Add needed PGP keypair to gpg-agent."
else
    gpg --import $HOME/dotfiles/common/gpg/privkeys.asc
fi

# Fix ssh resource permisions and stow custom ssh config
[[ -d $HOME/.ssh ]] && chmod 700 ~/.ssh
[[ -f $HOME/.ssh/id_rsa ]] && chmod 600 ~/.ssh/id_rsa
[[ -f $HOME/.ssh/id_rsa.pub ]] && chmod 644 ~/.ssh/id_rsa.pub
(cd $HOME/dotfiles && stow --target=.. --dir=common ssh)

# Avoid an unbound variable error
UBUNTU_INSTALL_PYENV_IS_SET=${UBUNTU_INSTALL_PYENV:-}
if [[ -n ${UBUNTU_INSTALL_PYENV_IS_SET} ]]; then
    # Install and customize pyenv
    [[ ! -d ~/.pyenv ]] && curl https://pyenv.run | bash
    (pyenv update)
    (pyenv install 3.6.5)   # Ubuntu 18.04
    (pyenv install 3.8.5)   # Ubuntu 20.04
    (pyenv install 3.6.7)   # Macos Mojave
    (pyenv install 3.7.3)   # Macos Catalina
    (pyenv install 3.9.1)   # Macos Big Sur
    (pyenv install 3.8.9)   # Macos Monterey
else
    echo "Skipping pyenv install. Use UBUNTU_INSTALL_PYENV=1 to enable"
fi

# Perform version-specific customization
if [ -d ${versiondir} ]; then
    . ${versiondir}/config.sh
fi

# Configure automounts
if [[ -d ubuntu/autofs/etc ]]; then
    sudo mkdir -p /import
    sudo bash -c "echo '/import /etc/auto.import uid=1000,gid=1000,--timeout=30,--ghost' >> /etc/auto.master"
    (cd $HOME/dotfiles && sudo cp -prf ubuntu/autofs/etc/auto.* /etc/)

    sudo mkdir -p /root/.ssh

    if [ -f $HOME/.ssh/id_rsa ]; then
        sudo cp -prf /home/developer/.ssh/id_rsa /root/.ssh/developer.red.id_rsa
        sudo chmod 600 /root/.ssh/developer.red.id_rsa
        sudo ssh-keygen -p -f /root/.ssh/developer.red.id_rsa

        sudo bash -c "cat >| /root/.ssh/config" << EOF
# This defeats MITM detection, but makes auto sshfs mounts easier
UserKnownHostsFile=/dev/null
StrictHostKeyChecking=no
EOF

        sudo service autofs restart
    fi
fi

# Setup wallpapers if available.
# Kinda lame: just look for wallpapers.tar.xz next to parent directory of dotfiles
script_dir=$(dirname $(readlink -f $0))
wallpapers=${script_dir}/../../wallpapers.tar.xz

if [ -f ${wallpapers} ]; then
    cp ${wallpapers} ~/Pictures/
    (cd ~/Pictures && tar -xvpf $(basename ${wallpapers}))
fi

sudo deborphan | xargs sudo apt -y remove --purge
sudo apt -y autoremove
sudo apt -y purge
sudo apt -y clean

echo "+ SUCCESSFUL INSTALL"
echo "+ YOU MAY NEED TO LOGOUT AND/OR REBOOT FOR ALL CHANGES TO TAKE EFFECT"
