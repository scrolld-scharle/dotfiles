#
# Custom bash configuration for interactive shells
#

# Prevent freezing the terminal with Ctrl-s
stty -ixon 2>/dev/null || true

[[ -f ~/.bash/bash_options ]] && . ~/.bash/bash_options

[[ -f ~/.bash/bash_path ]] && . ~/.bash/bash_path

[[ -f ~/.bash/bash_addons ]] && . ~/.bash/bash_addons

[[ -f ~/.bash/bash_aliases ]] && . ~/.bash/bash_aliases

[[ -f ~/.bash/bash_exports ]] && . ~/.bash/bash_exports

[[ -f ~/.bash/bash_completion ]] && . ~/.bash/bash_completion

[[ -f ~/.bash/bash_prompt ]] && . ~/.bash/bash_prompt

eval `ssh-agent` >/dev/null
