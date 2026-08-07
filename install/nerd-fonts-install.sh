#!/bin/bash
set -eu

FONT_DIR="${HOME}/.local/share/fonts"
FONT_NAME="JetBrainsMono"

# Skip if already installed
if [ -d "${FONT_DIR}/${FONT_NAME}" ]; then
    echo "Nerd Font ${FONT_NAME} already installed"
    exit 0
fi

mkdir -p "${FONT_DIR}"
cd "${FONT_DIR}"

echo "Downloading ${FONT_NAME} Nerd Font..."
curl -fLO "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/${FONT_NAME}.zip"

echo "Extracting..."
unzip -o "${FONT_NAME}.zip" -d "${FONT_NAME}"
rm "${FONT_NAME}.zip"

echo "Updating font cache..."
fc-cache -fv

echo "Nerd Font ${FONT_NAME} installed successfully"
