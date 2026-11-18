#!/bin/bash

# System-wide Chrome managed policy + extension. Gated behind an XFCE install by
# the wrapper script; the base chrome install stays desktop-agnostic.

set -eu

# Policy that turns off AI and telemetry.
policy=~/.local/share/chrome/policies/managed/managed_policies.json
if [ -f "${policy}" ]; then
    sudo mkdir -p /etc/opt/chrome/policies/managed
    sudo cp -p "${policy}" /etc/opt/chrome/policies/managed/
fi

# uBlock Origin Lite extension.
sudo mkdir -p /opt/google/chrome/extensions
sudo cp ~/.local/share/chrome/extensions/* /opt/google/chrome/extensions/
