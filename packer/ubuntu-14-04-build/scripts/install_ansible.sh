#!/bin/sh

#
# Install ansible dependencies using apt, followed by
# manual installation of a prebuilt ansible release
#

set eux

# Install ansible dependencies
sudo apt-get -y install \
    python-crypto \
    python-jinja2 \
    python-paramiko \
    python-setuptools \
    python-six \
    python-yaml

# Expand and install ansible
tar -xvpf $ANSIBLE_FILEPATH
(cd ansible* && python setup.py install)
rm -rf ansible*
