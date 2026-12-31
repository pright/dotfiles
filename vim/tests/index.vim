" Test the current Vim process, including the first connection after AsyncRun.
call assert_false(cscope_connection())
call feedkeys(' u', 'xt')
let s:start = reltime()
while !cscope_connection() && reltimefloat(reltime(s:start)) < 5
    sleep 25m
endwhile
call assert_equal('success', g:asyncrun_status)
call assert_true(cscope_connection(2, getcwd() . '/cscope.out'))
call assert_match('sdk.c', join(readfile('ctags.files')))
ProjectSearch external_marker
call assert_equal(2, len(getqflist()))
cclose

call writefile(['int added_after_indexing;'], 'added.c')
call feedkeys(' U', 'xt')
call assert_match('added.c', join(readfile('ctags.files')))
call assert_true(cscope_connection(2, getcwd() . '/cscope.out'))
call assert_match('Skipped 2 symlink', execute('messages'))
call setqflist([])
call search('external_marker', 'w')
call feedkeys('gr', 'xt')
call assert_equal(2, len(getqflist()))
call search('external_marker', 'w')
call feedkeys('gd', 'xt')
call assert_equal('sdk.c', expand('%:t'))
call feedkeys("\<C-T>", 'xt')
call assert_equal('main.c', expand('%:t'))
call setqflist([])
call search('external_marker', 'w')
call feedkeys(' lc', 'xt')
call assert_match('main', get(get(getqflist(), 0, {}), 'text', ''))
call setqflist([])
call search('main', 'w')
call feedkeys(' lC', 'xt')
call assert_match('external_marker', get(get(getqflist(), 0, {}), 'text', ''))
if !empty(v:errors)
    call writefile(v:errors, '/dev/stderr', 'a')
    cquit
endif
qa!
