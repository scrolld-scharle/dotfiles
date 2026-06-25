#!/bin/bash

# Cirruslabs (creator of tart) installs an untrusted bundle
# that spams homebrew's warning output
if command brew -v >/dev/null 2>&1; then
    if brew list --formula buildkite-agent@3 >/dev/null 2>&1; then
        brew uninstall buildkite-agent@3 2>/dev/null
        rm -rf /opt/homebrew/etc/buildkite-agent
        brew untap buildkite/buildkite
    fi
fi

NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

