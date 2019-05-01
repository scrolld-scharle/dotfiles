#!/bin/bash

set -eux

sudo apt -y update
sudo apt -y upgrade

sudo apt-get -y install     \
    cscope                  \
    ctags                   \
    evince                  \
    gdb                     \
    gnome-icon-theme-full   \
    gvfs                    \
    leafpad                 \
    lightdm                 \
    lightdm-gtk-greeter     \
    menulibre               \
    nc                      \
    nmap                    \
    policykit-1             \
    screen                  \
    socat                   \
    stow                    \
    strace                  \
    terminator              \
    ttf-liberation          \
    thunar                  \
    thunar-volman           \
    vim                     \
    x11-xserver-utils       \
    xfce4-panel             \
    xfce4-screenshooter     \
    xfce4-settings          \
    xfce4-session           \
    xfce4-taskmanager       \
    xfdesktop4              \
    xfonts-base             \
    xfwm4                   \
    xinit                   \
    xserver-xorg            \
    xserver-xorg-core
