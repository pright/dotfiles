call assert_equal('c', &filetype)
call assert_equal('omni#cpp#complete#Main', &omnifunc)
call assert_equal('', mapcheck(' ', 'i'))
call assert_equal(':IHS<CR>', maparg(' ih', 'n'))
call assert_equal('', maparg('<F10>', 'n'))
call assert_equal('yes', g:DoxygenToolkit_briefTag_funcName)
call assert_equal(0, g:airline#extensions#tmuxline#enabled)
call assert_equal(1, &undofile)
call assert_equal('manual', &foldmethod)
call assert_equal(1, len(snipMate#GetSnippets(['c'], 'oncec').oncec))

call cursor(1, 6)
call feedkeys("\<F5>", 'xt')
call assert_equal(1, len(getqflist()))
call assert_equal('file one.c', fnamemodify(bufname(getqflist()[0].bufnr), ':t'))
cclose
call feedkeys(' lt', 'xt')
call assert_equal(1, len(getqflist()))
ProjectSearch MissingNoResults
call assert_equal([], getqflist())

edit sample.py
call assert_equal(':cn<CR>', maparg(' n', 'n'))
call assert_equal(':History<CR>', maparg(' r', 'n'))
call assert_notmatch('jedi', maparg(' g', 'n'))
call assert_equal('', mapcheck(' ', 'i'))
if executable('ruff')
    call setline(1, 'import os')
    call feedkeys(' 8', 'xt')
    call assert_match('F401', get(get(getqflist(), 0, {}), 'text', ''))
endif
if !empty(v:errors)
    call writefile(v:errors, '/dev/stderr', 'a')
    cquit
endif
qa!
