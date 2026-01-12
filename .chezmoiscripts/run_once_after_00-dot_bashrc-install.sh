#!/bin/bash
set -eu

if [ -z ${CHEZMOI_EXECUTABLE} ]; then
    echo "Cannot find chezmoi executable" >&2
    exit 1
fi

dest=~/".bash.d/bash_completion.d/chezmoi"

# Install the autocompletions for chezmoi, make them immediately available
${CHEZMOI_EXECUTABLE} completion bash >| ${dest}
. ${dest}

