#
# Default bash configuration file sourced
# by bash from login shells
#

# Source the custom login configuration
[[ -f ~/.bash/login.bashrc ]] && . ~/.bash/login.bashrc

# If the shell is interactive, source the custom interactive configuration
if [[ $- == *i* ]]; then
    [[ -f ~/.bash/interactive.bashrc ]] && . ~/.bash/interactive.bashrc
fi

