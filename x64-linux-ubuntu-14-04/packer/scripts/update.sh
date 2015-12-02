#!/bin/sh

#
# Update os using apt package manager
#

set eux

# Update package index
apt-get update

# Upgrade all packages
apt-get -y upgrade

# Explicitly upgrade linux kernel
apt-get -y upgrade linux-generic


