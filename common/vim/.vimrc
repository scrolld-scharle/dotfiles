" Administrative
set nocompatible
set encoding=utf-8
scriptencoding utf-8
set history=50      " keep 50 lines of command line history

if has('win32') || has('win64')
    " Windows wants to use ~/vimfiles as the vim directory, use ~/.vim instead.
    let &runtimepath = '$HOME/.vim' . ',' . &runtimepath
endif

" Vim working areas. The '//' suffix uses full paths for filenames.
set undodir=$HOME/.vim/.undo//
set backupdir=$HOME/.vim/.backup//
set directory=$HOME/.vim/.swap//
set viminfo='20,\"1000,n$HOME/.vim/.viminfo

" Colors and editor layout
if &term=~"win32" || &term=~"cygwin"
    " Windows vim needs these values explicitly set
    set term=pcansi
    set t_Co=256

    let &t_AB="\e[48;5;%dm"     " tell vim how to clear background
    let &t_AF="\e[38;5;%dm"     " tell vim how to clear foreground
endif

"
" Pathogen is a simple runtimepath manager, which provides a lightweight method
" for sandboxing plugins under the .vim/bundle/ subdirectory.
"
" Some plugins are disabled until they are needed or can be better configured
"
let g:pathogen_disabled = []
call add(g:pathogen_disabled, 'ccvext')        "ctags/cscope helper
call add(g:pathogen_disabled, 'CSApprox')      "256 color helper
call add(g:pathogen_disabled, 'mimicpak')      "256 color helper
call add(g:pathogen_disabled, 'pyflakes-vim')  "needs pyflakes module
call add(g:pathogen_disabled, 'supertab')      "better tab completion
call add(g:pathogen_disabled, 'taglist')       "superceded by tagbar
execute pathogen#infect()
execute pathogen#helptags()

" Colors and appearance
set background=dark
colorscheme lucius
LuciusBlackLowContrast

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
set mouse=a         " omit line numbers from mouse copy

" Formatting
set expandtab
set tabstop=4
set softtabstop=4
set shiftwidth=4
set textwidth=79

" Enable file type detection
filetype plugin indent on

" Editing behavior
set backspace=indent,eol,start
" Make Y behave like other capitals
map Y y$
" Better up/down on wrapped lines
nnoremap j gj
nnoremap k gk

" Search behavior
set smartcase       " ignore case of search term when it is all lower
set incsearch       " show where pattern matches as it is typed
set hlsearch        " highlight all search matches
set scrolljump=5    " lines to scroll when cursor pages screen
set scrolloff=5     " show +/- 5 lines of context around matches
" clear higlighted matches by hitting return
nnoremap <cr> :nohlsearch<cr><cr>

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

" Detect SConscript file as python
autocmd BufRead, BufNewFile SConscript set filetype=python

" Open tagbar for current buffer using spacebar in command mode
nnoremap <space> :TagbarToggle<cr>

" There is a problem exec'ing ctags from vim under bash on Windows. Setting
" the shell to cmd.exe will use the same workaround that is needed for it --
" use of a temporary bash script.
if has('win32') || has('win64')
    set shell=cmd.exe
endif

" CtrlP tweaks for large codebase
let g:ctrlp_max_height = 25                 " large monitor can afford more real-estate
let g:ctrlp_match_window = 'results:200'    " scroll up to 200 results

" Lightline tweaks, show relative filepath and better CtrlP integration
set noshowmode      " Do not show modeline since it's shown in statusline
let g:lightline =
\{
\   'active':
\   {
\      'left': [['mode', 'paste'], ['filename'], ['ctrlpmark']],
\      'right': [[ 'lineinfo'], ['percent'], ['fileformat', 'fileencoding', 'filetype']]
\   },
\   'component_function':
\   {
\       'mode': 'LightLineMode',
\       'filename': 'LightLineFilename',
\       'ctrlpmark': 'CtrlPMark'
\   }
\}

" Custom lightline filename function to display full filepath
function! LightLineFilename()
    return expand('%:t') == 'ControlP' ? g:lightline.ctrlp_item : expand('%')
endfunction

" Modify the default CtrlP status lines to integrate with lightline
let g:ctrlp_status_func =
\{
\   'main': 'CtrlPStatusFunc_Main',
\   'prog': 'CtrlPStatusFunc_Prog'
\}

function! CtrlPMark()
  if expand('%:t') =~ 'ControlP'
      call lightline#link('iR'[g:lightline.ctrlp_regex])
      return
        \ lightline#concatenate([
            \ g:lightline.ctrlp_prev,
            \ g:lightline.ctrlp_item,
            \ g:lightline.ctrlp_next], 0)
  else
      return ''
  endif
endfunction

function! CtrlPStatusFunc_Main(focus, byfname, regex, prev, item, next, marked)
    let g:lightline.ctrlp_regex = a:regex
    let g:lightline.ctrlp_prev = a:prev
    let g:lightline.ctrlp_item = a:item
    let g:lightline.ctrlp_next = a:next
    return lightline#statusline(0)
endfunction

function! CtrlPStatusFunc_Prog(str)
    return lightline#statusline(0
endfunction

