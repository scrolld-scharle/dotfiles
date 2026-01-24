#!/bin/bash

# Remove the sudoers file that allowed NOPASSWD
sudo rm -f /etc/sudoers.d/99-"${USER}"-chezmoi-tmp
