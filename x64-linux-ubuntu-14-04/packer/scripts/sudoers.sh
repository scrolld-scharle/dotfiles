#!/bin/sh

#
# Modify sudoers file for password less sudo
#

set -eux

# Exempt users in the sudo group from requiring a password to sudo
sed -i -e '/Defaults\s\+env_reset/a Defaults\texempt_group=sudo' /etc/sudoers;

# Allow no passwd sudo for all users
sed -i -e 's/%sudo\s*ALL=(ALL:ALL) ALL/%sudo\tALL=(ALL) NOPASSWD:ALL/g' /etc/sudoers;
