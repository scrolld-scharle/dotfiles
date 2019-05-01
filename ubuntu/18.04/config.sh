#!/bin/bash

#
# Ubuntu 18.04 specific configuration
#

set -eux

# Xfce4
rm -rf $HOME/.config/xfce4 || /bin/true
(cd $HOME/dotfiles && stow --target=.. --dir=ubuntu/18.04 xfce4)

# Terminator
(cd $HOME/dotfiles && stow --target=.. --dir=ubuntu/18.04 terminator)

# Sign the virtualbox driver for EFI Secure Boot. The Ubuntu-provided
# package would do this automatically, bug this was obtained from
# oracle's PPA. It will require a reboot.
sudo openssl req -new -x509 -newkey rsa:2048 -keyout /root/vboxdrv_signing.priv -outform DER -out /root/vboxdrv_signing.der -nodes -days 36500 -subj "/CN=JigsawDriverSign/"
sudo  /usr/src/linux-headers-$(uname -r)/scripts/sign-file sha256 /root/vboxdrv_signing.priv /root/vboxdrv_signing.der $(modinfo -n vboxdrv)
sudo mokutil --import /root/vboxdrv_signing.der


echo "***"
echo "REBOOT REQUIRED TO ENROLL MOK"
echo "***"
