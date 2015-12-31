"
" Vim customization for the lightline plugin
"

" Do not show modeline since it's shown in statusline
set noshowmode

" Customize lightline statusbar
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

" Custom lightline mode function to integrate with plugins
function! LightLineMode()
    let filename = expand('%:t')
    return
\       filename == '__Tagbar__' ? 'Tagbar' :
\       filename == 'ControlP' ? 'CtrlP' :
\       lightline#mode()
endfunction

" Modify the default CtrlP status lines to integrate with lightline
let g:ctrlp_status_func =
\{
\   'main': 'CtrlPStatusFunc_Main',
\   'prog': 'CtrlPStatusFunc_Prog'
\}

" Function to integrate CtrlP invocation with lightline statusbar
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
    return lightline#statusline(0)
endfunction

" Function to integrate Tagbar with lightline
let g:tagbar_status_func = 'TagbarStatusFunc'
function! TagbarStatusFunc(current, source, fname, ...) abort
    let g:lightline.fname = a:fname
    return lightline#statusline(0)
endfunction

