
" Administrative
set nocompatible
set encoding=utf-8
scriptencoding utf-8
set nobackup        " do not keep a backup file
set history=50      " keep 50 lines of command line history
set viminfo='20,\"500

" Colors and editor layout
set term=pcansi     " required under ConEmu, user's TERM setting has no effect
set t_Co=256        " required under ConEmu
colorscheme lucius
syntax on
set laststatus=2    " display path to current file in status line
set ruler           " display cursor coordinates in status line
set number          " show line number in left margin
set showmode        " show command mode (eg. INSERT/VISUAL)
set showcmd         " show extended information about current command in statusline
set list lcs=tab:»-,trail:· " show unneeded leading and trailing whitespace
set cursorline      " highlight the current line that the cursor is on
set showcmd         " display incomplete commands
set ttyfast         " smoother redrawing

" Editing behavior
set backspace=indent,eol,start
" Make Y behave like other capitals
map Y y$
" Better up/down on wrapped lines
nnoremap j gj
nnoremap k gk

" Search behavior
set incsearch       " do incremental searching
set smartcase       " ignore case of search term when it is all lower
set incsearch       " show where pattern matches as it is typed
set hlsearch        " highlight all search matches
" clear higlighted matches by hitting return
nnoremap <leader><space> :noh<cr>

" Automatically prune trailing whitespace
nnoremap <leader>W :%s/\s\+$//<cr>:let @/=''<cr>

" Formatting
set expandtab
set tabstop=4
set softtabstop=4
set shiftwidth=4
set textwidth=79

" Enable file type detection
if has("autocmd")
  filetype plugin indent on
endif

" Detect SConscript file as python
autocmd BufRead, BufNewFile SConscript set filetype=python

