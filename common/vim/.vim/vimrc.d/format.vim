"
" Vim formatting configuration
"

" Enable file type detection and syntax highlighting
filetype plugin on
filetype indent on
syntax on

set expandtab       " always use spaces instead of tabs
set tabstop=4       " 4-space tabs, can be override per filetype
set softtabstop=4   " 4-space tabs while editing
set shiftwidth=4    " 4-space tabs during reindent
set textwidth=149   " linebreak after 149 characters

"
" Substitute conspicuous non-printable characters for viewable identifiers
"
"   ▸  Ctrl-V U5B8
"   »  Ctrl-V U00BB
"   «  Ctrl-V U00AB
"   ·  Ctrl-V U00B7
"   ∟  Ctrl-V U221F
"
"
set list lcs=tab:▸-,precedes:»,extends:«,trail:·
let &showbreak='∟ '

" Detect SConscript file as python
autocmd BufRead,BufNewFile SConscript set filetype=python

" Detect jtpl files as jinja2
autocmd BufRead,BufNewFile *.jtpl set filetype=jinja

" Syntax highlight shell scripts for posix (bash) not the original bourne shell
let g:is_posix = 1
