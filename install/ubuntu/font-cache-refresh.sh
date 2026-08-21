#!/bin/bash
set -eu

# The JetBrainsMono Nerd Font is fetched by chezmoi (.chezmoiexternal.toml).
# Refresh the fontconfig cache so it is immediately available.
fc-cache -f "${HOME}/.local/share/fonts"
