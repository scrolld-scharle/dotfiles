#
# Bash color configuration
#

#
# The method of detecting and declaring color capabilities in a terminal is somewhat contested.
# Search the internet for '256 colors in vim' and the ncurses FAQ for "Making Color Work"
# The terminal needs to be set explicitly in order for 256 color capability to be available.
# The risk is that 256 color is incorrectly set on a terminal that lacks support for it.
#
if [[ "$COLORTERM" = "gnome-terminal" ]]; then
    export TERM="xterm-256color"
elif [[ "$TERM" = "cygwin" ]]; then
    export TERM="xterm-256color"
fi

#
# Set colorful user prompt:
#   user@host /path/to/cwd$ command
#
PS1_USER="\u"
PS1_HOST="\h"
PS1_CWD="\w"
DARKGREEN="\[\033[32m\]"
LIGHTGREEN="\[\033[1;32m\]"
DEFAULT="\[\033[0m\]"

export PS1="${DARKGREEN}${PS1_USER}@${PS1_HOST} ${LIGHTGREEN}${PS1_CWD}${DEFAULT}$ "
