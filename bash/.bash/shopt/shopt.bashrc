#
# Bash shell behavior configuration
#

# Save history under .bash/ subdirectory
HISTFILE=~/.bash/history

# Make all commands available in the history scrollback
HISTSIZE=-1

# Save a LOT of history
HISTFILESIZE=20000

# Use timestamps in the history file
HISTTIMEFORMAT="%Y%m%d %T "

# Do not add some commands to history
HISTIGNORE="&:ls*"

# Append to the history file rather than overwrite it
shopt -s histappend

# Check the window size after each command, and update if necessary
shopt -s checkwinsize

# Use extra globbing features
shopt -s extglob

# Include '.' prefixed entries when globbing
shopt -s dotglob

# Enhanced completion
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

