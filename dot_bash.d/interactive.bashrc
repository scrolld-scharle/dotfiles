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

# Start an ssh-agent only if no usable one is already reachable. Without this
# guard every interactive shell spawns another agent, and they accumulate for
# the life of the login session. `ssh-add -l` exits 2 when it cannot talk to an
# agent at all; 0 (keys) and 1 (no keys) both mean one is answering.
ssh-add -l >/dev/null 2>&1
if (( $? == 2 )); then
    eval "$(ssh-agent -s)" >/dev/null
fi
