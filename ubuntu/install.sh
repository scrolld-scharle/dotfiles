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

sudo apt-get -y install     \
    adb                     \
    autofs                  \
    binutils-multiarch      \
    build-essential         \
    cscope                  \
    ctags                   \
    curl                    \
    diffutils               \
    dos2unix                \
    flameshot               \
    gdb                     \
    git                     \
    gparted                 \
    gvfs                    \
    iperf                   \
    ipython3                \
    kleopatra               \
    netcat                  \
    ncdu                    \
    nmap                    \
    rsync                   \
    screen                  \
    sshfs                   \
    screen                  \
    socat                   \
    stow                    \
    strace                  \
    tree                    \
    terminator              \
    wget                    \
    vim

# Download and install packer
wget https://releases.hashicorp.com/packer/1.4.0/packer_1.4.0_linux_amd64.zip -O /tmp/packer_latest.zip
sudo unzip -f /tmp/packer_latest.zip -d/usr/local/bin

version=$(lsb_release -sr)
scriptdir=$(dirname "$0")
versiondir="${scriptdir}/${version}"

# Install any version-specific applications
if [ -d ${versiondir} ]; then
    . ${versiondir}/applications.sh
fi

# Customize git
(cd $HOME/dotfiles && stow --target=.. --dir=common git)

# Customize bash, anything referred to by user bash
# customization scripts should be installed here.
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

# Fix ssh resource permisions and stow custom ssh config
[[ -d $HOME/.ssh ]] && chmod 700 ~/.ssh
[[ -f $HOME/.ssh/id_rsa ]] && chmod 600 ~/.ssh/id_rsa
[[ -f $HOME/.ssh/id_rsa.pub ]] && chmod 644 ~/.ssh/id_rsa.pub
(cd $HOME/dotfiles && stow --target=.. --dir=common ssh)

# Customize screen
(cd $HOME/dotfiles && stow --target=.. --dir=ubuntu screen)

# Perform version-specific customization
if [ -d ${versiondir} ]; then
    . ${versiondir}/config.sh
fi

# Configure automounts
sudo mkdir -p /import
sudo bash -c "echo '/import /etc/auto.import uid=1000,gid=1000,--timeout=30,--ghost >> /etc/auto.master'"

sudo bash -c "cat >| /etc/auto.import" << EOF
cylon -fstype=fuse,rw,nodev,nonempty,noatime,allow_other,IdentityFile=/root/.ssh/jigsaw.red.id_rsa :sshfs#jigsaw@cylon.lpl.ca:/home/

noble -fstype=fuse,rw,nodev,nonempty,noatime,allow_other,IdentityFile=/root/.ssh/nobleuser.red.id_rsa :sshfs#nobleuser@cylon.lpl.ca:/home/_NobleMountedDirectoryForTesting/

static -fstype=fuse,rw,nodev,nonempty,noatime,allow_other,IdentityFile=/root/.ssh/jigsaw.red.id_rsa :sshfs#lpl@static.lpl.ca:/srv/www/static.lpl.ca
EOF

sudo mkdir -p /root/.ssh
sudo touch /root/.ssh/jigsaw.red.id_rsa
sudo touch /root/.ssh/nobleuser.red.id_rsa

echo "***"
echo "For /import automounts to work, you must provide real private keys for /root/.ssh/jigsaw.red.id_rsa and /root/.ssh/nobleuser.red.id_rsa"
echo "***"
