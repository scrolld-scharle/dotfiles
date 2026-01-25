"
" Vim behavior configuration
"
"
" Break compatibility with legacy 'vi', thus enabling advanced vim features
set nocompatible

" Set encoding used in script files and content files to UTF-8
scriptencoding utf-8
set encoding=utf-8

" Vim working areas. The '//' suffix uses full paths for filenames.
set undodir=$HOME/.local/share/vim/.undo//
set backupdir=$HOME/.local/share/vim/.backup//
set directory=$HOME/.local/share/vim/.swap//
set viminfo='20,\"1000,n$HOME/.local/share/vim/.viminfo

" Keep 50 lines of command line history
set history=50

" Save/restore undo history per file
set undofile

" Allow buffers in background that have not been saved
set hidden

" Unrestricted backspace
set backspace=indent,eol,start

" Indent/dedent across tab
set smarttab

" Match many types of opening/closing characters and statements
runtime macros/matchit.vim

" Make Y behave like other capitals
map Y y$

" No sounds or visual cues for beeps
set noerrorbells
set visualbell t_vb=

" Better up/down on wrapped lines
nnoremap j gj
nnoremap k gk

" Cycle buffers using <leader> Tab
nnoremap <leader><Tab> :bnext<CR>

" Show buffer list and allow selection using <leader> b
nnoremap <leader>b :buffers<CR>:buffer<Space>

" Search behavior
set smartcase       " ignore case of search term when it is all lower
set ignorecase      " needed for smartcase to work
set incsearch       " show where pattern matches as it is typed
set hlsearch        " highlight all search matches
set scrolljump=5    " lines to scroll when cursor pages screen
set scrolloff=5     " show +/- 5 lines of context around matches

" Always ignore binary files
set wildignore+=*.so,*.o,*.pyc

" Remap leader to spacebar
nnoremap <space> <nop>
let mapleader= "\<space>"

" clear higlighted matches by hitting return
nnoremap <cr> :nohlsearch<cr><cr>

" Do not jump between matching brackets
set noshowmatch
let loaded_matchparen=1

" Automatically prune trailing whitespace
nnoremap <leader>W :%s/\s\+$//<cr>:let @/=''<cr>

" From vimrc_example, jump to the last known cursor position when possible
autocmd BufReadPost *
\ if line("'\"") >= 1 && line("'\"") <= line("$") |
\   exe "normal! g`\"" |
\ endif

" Jump to start of git commit message, rather than remembered position
autocmd FileType gitcommit
\ autocmd! BufEnter COMMIT_EDITMSG call setpos('.', [0, 1, 1, 0])

