"
" Default user vim configuration
"
" User-specific configuration is broken out into components under ~/.vim/vimrc.d/
" This file should only bootstrap the sourcing of the component files.
"

" Break compatibility with legacy 'vi', thus enabling advanced vim features
set nocompatible

" Set encoding used in script files and content files to UTF-8
scriptencoding utf-8
set encoding=utf-8

" Windows defaults to using ~/vimfiles as the vim directory, use ~/.vim instead.
if has('win32') || has('win64')
    let &runtimepath = '$HOME/.vim' . ',' . &runtimepath
endif

" Remap leader to spacebar
nnoremap <space> <nop>
let mapleader= "\<space>"

"
" Pathogen is a simple runtimepath manager, which provides a lightweight method
" for sandboxing plugins under the .vim/bundle/ subdirectory.
"
" Source it first, as other vim configuration may depend on plugins, then source
" remaining files.
"
runtime vimrc.d/pathogen.vim
runtime! vimrc.d/*.vim

