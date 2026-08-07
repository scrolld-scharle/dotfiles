"
" Vim appearance configuration
"

set background=dark
colorscheme lucius
LuciusBlackLowContrast

" Use terminal background (must be after colorscheme)
autocmd VimEnter * highlight Normal ctermbg=NONE guibg=NONE
autocmd VimEnter * highlight NonText ctermbg=NONE guibg=NONE

set t_ut=             " disable Background Color Erase (fixes tmux background)

set laststatus=2    " display path to current file in status line
set ruler           " display cursor coordinates in status line
set number          " show line number in left margin
set showmode        " show command mode (eg. INSERT/VISUAL)
set showcmd         " show extended information about current command in statusline
set cursorline      " highlight the current line that the cursor is on
set ttyfast         " smoother redrawing
set lazyredraw      " only redraw screen on keyboard input

