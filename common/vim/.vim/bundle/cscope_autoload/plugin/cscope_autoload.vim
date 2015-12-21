
"
" Automatically load the cscope database after locating it in the current
" directory or a parent directory of current
"
if !has("cscope")
        finish
endif

function! LoadCscope()
    let db = findfile("cscope.out", ".;")
    if (!empty(db))
        let path = strpart(db, 0, match(db, "/cscope.out$"))
        set nocscopeverbose
        exe "cs add " . db . " " . path
        set cscopeverbose
    endif
endfunction

au VimEnter * call LoadCscope()
