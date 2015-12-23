# Machine-specific environment variables
NAME=$(hostname)
[[ -d ~/.bash/env/${NAME} && -f ~/.bash/env/${NAME}/env.bashrc ]] \
    && . ~/.bash/env/${NAME}/env.bashrc

