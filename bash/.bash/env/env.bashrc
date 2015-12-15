
# Add a colorful pager for man
if [[ -f /usr/bin/most ]]; then
    export MANPAGER="/usr/bin/most -s"
fi

# Machine-specific environment variables
NAME=$(hostname)
[[ -d ~/.bash/env/${NAME} && -f ~/.bash/env/${NAME}/env.bashrc ]] \
    && . ~/.bash/env/${NAME}/env.bashrc

