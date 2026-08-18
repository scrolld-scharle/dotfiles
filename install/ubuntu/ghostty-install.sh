#!/bin/bash
# Install ghostty from the maintainer's PPA; it is not in the default apt repos.
# add-apt-repository registers the PPA and its signing key.
set -eu

if command -v ghostty >/dev/null; then
    exit 0
fi

sudo add-apt-repository -y ppa:mkasberg/ghostty-ubuntu
sudo nala update
sudo nala install -y ghostty
