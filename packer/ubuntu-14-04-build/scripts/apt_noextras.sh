#!/bin/sh

#
# Prevent apt-get from installing suggested or recommended packages
#

echo "APT::Install-Recommends \"0\";" > /etc/apt/apt.conf.d/30noextras
echo "APT::Install-Suggests \"0\";" >> /etc/apt/apt.conf.d/30noextras
