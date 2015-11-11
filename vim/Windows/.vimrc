
" Administrative
set nocompatible
set encoding=utf-8
scriptencoding utf-8

" Colors and editor layout
set term=pcansi
set t_Co=256
colorscheme ir_black
set laststatus=2
set ruler
syntax on

" Non-editing Behavior
set nobackup        " do not keep a backup file
set viminfo='20,\"500
set history=50      " keep 50 lines of command line history
set number          " show line number in left margin
set ruler           " show the cursor position all the time
set showcmd         " display incomplete commands
set incsearch       " do incremental searching
set list lcs=tab:»-,trail:· " show unneeded leading and trailing whitespace
set showmode        " show command mode (eg. INSERT/VISUAL)
set showcmd         " show extended information about current command in statusline
set cursorline      " highlight the current line that the cursor is on
set ttyfast         " smoother redrawing

" Automatically prune trailing whitespace
nnoremap <leader>W :%s/\s\+$//<cr>:let @/=''<cr>

" Search behavior
set smartcase       " ignore case of search term when it is all lower
set incsearch       " show where pattern matches as it is typed
set hlsearch        " highlight all search matches
" clear higlighted matches by hitting return
nnoremap <leader><space> :noh<cr>

" Formatting
set expandtab
set tabstop=4
set softtabstop=4
set shiftwidth=4
set textwidth=79

" Editing behavior
set backspace=indent,eol,start
" Make Y behave like other capitals
map Y y$
" Better up/down on wrapped lines
nnoremap j gj
nnoremap k gk

" Enable file type detection.
if has("autocmd")
  filetype plugin indent on
endif
