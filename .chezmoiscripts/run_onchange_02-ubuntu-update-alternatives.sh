#!/bin/bash

set -eu

# Use terminator as the default term emulator
sudo update-alternatives --remove-all x-terminal-emulator
sudo update-alternatives --install /usr/bin/x-terminal-emulator x-terminal-emulator /usr/bin/terminator 1000
