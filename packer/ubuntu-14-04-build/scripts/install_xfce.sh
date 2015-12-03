#!/bin/sh

#
# Install xfce4 desktop and dependencies
#

set eux

# Install Xorg and friends
apt-get -y install \
    x11-xserver-utils \
    xfonts-base \
    xinit \
    xserver-xorg \
    xserver-xorg-core

# Install Xfce4 desktop
apt-get -y install \
    gnome-icon-theme-full \
    xfce4-panel \
    xfce4-settings \
    xfce4-session \
    xfce4-taskmanager \
    xfdesktop4 \
    xfwm4

# Install terminal
apt-get -y install terminator

# Install graphical login greeter
apt-get -y install lightdm lightdm-gtk-greeter

