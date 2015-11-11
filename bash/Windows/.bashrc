# Redefine prompt, adapted from C:\Program Files\Git\profile.d\git-prompt.sh

PS1='\[\033]0;$MSYSTEM:${PWD//[^[:ascii:]]/?}\007\]' # set window title
PS1="$PS1"'\n'                 # new line
PS1="$PS1"'\[\033[32m\]'       # change to dark green
PS1="$PS1"'\u@\h '             # user@host<space>
PS1="$PS1"'\[\033[1;32;40m\]'  # change to light green
PS1="$PS1"'\w'                 # current working directory
PS1="$PS1"'\[\033[0m\]'        # change color
PS1="$PS1"'$ '                 # prompt: always $
