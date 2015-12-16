#
# Bash shell behavior configuration
#

# Append to the history file rather than overwrite it
shopt -s histappend

# Save history under .bash/ subdirectory
HISTFILE=~/.bash/history

# Save 100 most recent commands
HISTSIZE=100

# Save a LOT of history
HISTFILESIZE=20000

# Use timestamps in the history file
HISTTIMEFORMAT="%Y%m%d %T "

# Do not add the following commands to history
HISTIGNORE="&:ls*"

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

# Do not overwrite exiting files with redirection.
# Use pipe to override (e.g. command >|existing_file)
set -o noclobber

