#!/bin/bash
# Purpose: Ensure Homebrew is installed (no-op if it already is).

set -euo pipefail

if ! command -v brew >/dev/null 2>&1; then
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
