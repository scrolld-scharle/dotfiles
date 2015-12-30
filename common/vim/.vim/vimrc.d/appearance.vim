"
" Vim appearance configuration
"

" Windows vim needs these values explicitly set for proper color
if &term=~"win32" || &term=~"cygwin"
    set term=pcansi
    set t_Co=256

    let &t_AB="\e[48;5;%dm"     " tell vim how to clear background
    let &t_AF="\e[38;5;%dm"     " tell vim how to clear foreground
endif

set background=dark
colorscheme lucius
LuciusBlackLowContrast

set laststatus=2    " display path to current file in status line
set ruler           " display cursor coordinates in status line
set number          " show line number in left margin
set showmode        " show command mode (eg. INSERT/VISUAL)
set showcmd         " show extended information about current command in statusline
set list lcs=tab:»-,trail:· " show unneeded leading and trailing whitespace
set cursorline      " highlight the current line that the cursor is on
set ttyfast         " smoother redrawing

