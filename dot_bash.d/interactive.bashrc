#
# Custom bash configuration for interactive shells
#

# Prevent freezing the terminal with Ctrl-s
stty -ixon 2>/dev/null || true

[[ -f ~/.bash.d/bash_options ]] && . ~/.bash.d/bash_options

[[ -f ~/.bash.d/bash_path ]] && . ~/.bash.d/bash_path

[[ -f ~/.bash.d/bash_addons ]] && . ~/.bash.d/bash_addons

[[ -f ~/.bash.d/bash_aliases ]] && . ~/.bash.d/bash_aliases

[[ -f ~/.bash.d/bash_exports ]] && . ~/.bash.d/bash_exports

[[ -f ~/.bash.d/bash_completion ]] && . ~/.bash.d/bash_completion

[[ -f ~/.bash.d/bash_prompt ]] && . ~/.bash.d/bash_prompt

eval `ssh-agent` >/dev/null
