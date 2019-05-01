#!/bin/bash

#
# Apply configuration using stow, a symlink farm manager, to manage the symlinks.
#
# Search online for "Using GNU Stow to manage dotfiles".
#

set -eux

rm -f $HOME/.config/xfce4 || /bin/true
(cd $HOME/dotfiles && stow --target=.. --dir=16.04/ubuntu xfce4)

# Blacklist and remove the floppy kernel module, so that xfce
# desktop does not display an unusable floppy drive icon
echo "blacklist floppy" | sudo tee /etc/modprobe.d/blacklist-floppy.conf
sudo rmmod floppy || /bin/true
sudo update-initramfs -u
sudo rm -rf /media/floppy /media/floppy0 || /bin/true
sudo sed -i "s,/dev/fd0.*,," /etc/fstab

# Disable guest session
printf \
    "[SeatDefaults]\nallow-guest=False\n" \
    | sudo tee /usr/share/lightdm/lightdm.conf.d/50-no-guest.conf

# Copy an existing background over the non-existent
# (since a miminal install was performed) default location
sudo cp -prf \
    /usr/share/backgrounds/xfce/xfce-blue.jpg \
    /usr/share/backgrounds/warty-final-ubuntu.png

(cd $HOME/dotfiles && stow --target=.. --dir=ubuntu/16.04 terminator)

#
# Terminator patch to achieve RightClick paste. Use Ctrl-RightClick
# to bring up context menu.
#
# See feature request at answers.launchpad.net/terminator/+question/241771
#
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
