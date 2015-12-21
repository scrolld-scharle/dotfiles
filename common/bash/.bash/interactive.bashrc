#
# Custom bash configuration for interactive shells
#

# Prevent freezing the terminal with Ctrl-s
stty -ixon || /bin/true

[[ -f ~/.bash/aliases/aliases.bashrc ]] && . ~/.bash/aliases/aliases.bashrc

[[ -f ~/.bash/colors/colors.bashrc ]] && . ~/.bash/colors/colors.bashrc

[[ -f ~/.bash/env/env.bashrc ]] && . ~/.bash/env/env.bashrc

[[ -f ~/.bash/shopt/shopt.bashrc ]] && . ~/.bash/shopt/shopt.bashrc

