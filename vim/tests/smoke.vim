call assert_equal('c', &filetype)
call assert_equal('omni#cpp#complete#Main', &omnifunc)
call assert_equal('', mapcheck(' ', 'i'))
call assert_equal(':IHS<CR>', maparg(' ih', 'n'))
call assert_equal('Test Author', g:DoxygenToolkit_authorName)
call assert_equal('', maparg('<F10>', 'n'))
call assert_equal('', maparg(' ihn', 'n'))
call assert_equal(':IHN<CR>', maparg(' in', 'n'))
if executable('tmux')
    call assert_match('make clean', maparg(' vc', 'n'))
    call assert_match('VimuxPromptCommand', maparg(' va', 'n'))
endif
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
if has('python3')
    call assert_match('jedi#goto()', maparg('gd', 'n'))
    call assert_match('jedi#usages()', maparg('gr', 'n'))
    call assert_match('jedi#rename()', maparg(' lr', 'n'))
endif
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
