#!/bin/bash

#
# Install user applications (including graphical desktop) and apply
# configuration using stow, a symlink farm manager, to manage the symlinks.
#
# Search online for "Using GNU Stow to manage dotfiles".
#

set -eux

# Install stow, customize git
sudo apt-get -y install stow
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

# Install and customize vim
sudo apt-get -y install \
    cscope \
    ctags \
    vim
(cd $HOME/dotfiles && stow --target=.. --dir=common vim)
[[ -f $HOME/.viminfo ]] && mv $HOME/.viminfo $HOME/.vim/

# Install and customize gdb
rm -f $HOME/.gdbinit
sudo apt-get -y install gdb
(cd $HOME/dotfiles && stow --target=.. --dir=common gdb)

# Fix ssh resource permisions and stow custom ssh config
[[ -d $HOME/.ssh ]] && chmod 700 ~/.ssh
[[ -f $HOME/.ssh/id_rsa ]] && chmod 600 ~/.ssh/id_rsa
[[ -f $HOME/.ssh/id_rsa.pub ]] && chmod 644 ~/.ssh/id_rsa.pub
(cd $HOME/dotfiles && stow --target=.. --dir=common ssh)

# Install and customize screen
sudo apt-get -y install screen
(cd $HOME/dotfiles && stow --target=.. --dir=ubuntu screen)

#
# Install and customize the graphical desktop: xfce
#

# Xorg and friends
sudo apt-get -y install \
    x11-xserver-utils \
    xfonts-base \
    xinit \
    xserver-xorg \
    xserver-xorg-core

# Xfce4 desktop
sudo apt-get -y install \
    gnome-icon-theme-full \
    xfce4-panel \
    xfce4-screenshooter \
    xfce4-settings \
    xfce4-session \
    xfce4-taskmanager \
    xfdesktop4 \
    xfwm4

# Xfce add-ons: PDF viewer, removable-media automounter, notepad clone,
# menu editor, utility to allow non-root users to shutdown/restart, and a
# graphical file explorer.
sudo apt-get -y install \
    evince \
    gvfs \
    leafpad \
    menulibre \
    policykit-1 \
    thunar \
    thunar-volman
rm -f $HOME/.config/xfce4 || /bin/true
(cd $HOME/dotfiles && stow --target=.. --dir=ubuntu xfce4)

# Blacklist and remove the floppy kernel module, so that xfce
# desktop does not display an unusable floppy drive icon
echo "blacklist floppy" | sudo tee /etc/modprobe.d/blacklist-floppy.conf
sudo rmmod floppy || /bin/true
sudo update-initramfs -u
sudo rm -rf /media/floppy /media/floppy0 || /bin/true
sudo sed -i "s,/dev/fd0.*,," /etc/fstab

#
# Install and customize graphical login greeter
#
sudo apt-get -y install lightdm lightdm-gtk-greeter

# Disable guest session
printf \
    "[SeatDefaults]\nallow-guest=False\n" \
    | sudo tee /usr/share/lightdm/lightdm.conf.d/50-no-guest.conf

# Copy an existing background over the non-existent
# (since a miminal install was performed) default location
sudo cp -prf \
    /usr/share/backgrounds/xfce/xfce-blue.jpg \
    /usr/share/backgrounds/warty-final-ubuntu.png

# Install and customize terminator (a 256-color terminal)
sudo apt-get -y install \
    terminator \
    ttf-liberation
(cd $HOME/dotfiles && stow --target=.. --dir=ubuntu terminator)

#
# Terminator patch to achieve RightClick paste. Use Ctrl-RightClick
# to bring up context menu.
#
# See feature request at answers.launchpad.net/terminator/+question/241771
#
sudo apt-get -y install patch
(cd /usr/share && cat <<EOF | sudo patch -p3
--- /usr/share/terminator/terminatorlib/terminal.py    2014-08-07 18:59:28.000000000 -0400
+++ /usr/share/terminator/terminatorlib/terminal.rightclick_paste.py    2015-12-16 10:56:41.896384943 -0500
@@ -868,10 +868,12 @@
             self.paste_clipboard(True)
             return(True)
         elif event.button == 3:
-            # rightclick should display a context menu if Ctrl is not pressed
-            if event.state & gtk.gdk.CONTROL_MASK == 0:
+            # rightclick pastes or, when ctrl is held, opens menu
+            if event.state & gtk.gdk.CONTROL_MASK == gtk.gdk.CONTROL_MASK:
                 self.popup_menu(widget, event)
-                return(True)
+            else:
+                self.paste_clipboard(True)
+            return(True)

         return(False)
EOF
)

