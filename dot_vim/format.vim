"
" Vim formatting configuration
"

" This file is UTF-8; see the listchars glyphs below
scriptencoding utf-8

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

" Detect jtpl files as C code
autocmd BufRead,BufNewFile *.jtpl set filetype=cpp

" Syntax highlight shell scripts for posix (bash) not the original bourne shell
let g:is_posix = 1

" Disable unbalanced bracket highlighting in C. It's broken for compound literals.
let g:c_no_bracket_error = 1
let g:c_no_curly_error = 1
