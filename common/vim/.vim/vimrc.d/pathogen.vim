"
" Pathogen runtime path manager configuration
"

"
" Disable the following plugins until they are needed and/or can be 
" better tweaked.
"
let g:pathogen_disabled = []
call add(g:pathogen_disabled, 'ccvext')        "ctags/cscope helper
call add(g:pathogen_disabled, 'CSApprox')      "256 color helper
call add(g:pathogen_disabled, 'mimicpak')      "256 color helper
call add(g:pathogen_disabled, 'pyflakes-vim')  "needs pyflakes module
call add(g:pathogen_disabled, 'supertab')      "better tab completion
call add(g:pathogen_disabled, 'taglist')       "superceded by tagbar

" Initiate the management of the runtimepath by pathogen
execute pathogen#infect()

" Generate help for each of the plugins
execute pathogen#helptags()

