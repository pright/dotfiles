call assert_equal('c', &filetype)
call assert_equal('omni#cpp#complete#Main', &omnifunc)
call assert_equal('', mapcheck(' ', 'i'))
let s:cpp_keys = [' a', ' lc', ' lC']
for s:key in [' ih', ' is', ' in', ' da', ' df', ' db', ' dc']
    call assert_equal('', maparg(s:key, 'n'), s:key)
endfor
for s:key in s:cpp_keys + ['gd', 'gr']
    call assert_equal(1, get(maparg(s:key, 'n', 0, 1), 'buffer', 0), s:key)
endfor
" With no database, gr should not interpret the following motion as gr{char}.
call feedkeys('grl', 'xt')
call assert_equal('int marker; // FIXME', getline(1))
call assert_equal(2, col('.'))
call assert_equal('', maparg('<F10>', 'n'))
call assert_equal('', maparg(' ihn', 'n'))
if executable('tmux')
    call assert_match('make clean', maparg(' vc', 'n'))
    call assert_match('VimuxPromptCommand', maparg(' va', 'n'))
    " Capture the selection without sending anything to an actual tmux pane.
    let s:sent = []
    function! VimuxSendText(text) abort
        call add(s:sent, a:text)
    endfunction
    function! VimuxSendKeys(keys) abort
        call add(s:sent, a:keys)
    endfunction
    call feedkeys('gg0ve vs', 'xt')
    call assert_equal(['int', 'Enter'], s:sent)
    let s:sent = []
    call feedkeys(' vs', 'xt')
    call assert_equal([getline(1) . "\n", 'Enter'], s:sent)
else
    call assert_equal('', maparg(' vs', 'x'))
endif
call assert_equal(0, g:airline#extensions#tmuxline#enabled)
call assert_equal(1, &undofile)
call assert_equal('manual', &foldmethod)
call assert_equal(1, len(snipMate#GetSnippets(['c'], 'oncec').oncec))
call assert_equal(1, len(snipMate#GetSnippets(['c'], 'dfun1').dfun1))

" A missing or ambiguous alternate must not create a buffer or switch files.
let s:source = bufnr()
call feedkeys(' a', 'xt')
call assert_equal(s:source, bufnr())
call assert_equal(0, bufexists('file one.h'))
call writefile([], 'file one.h')
call writefile([], 'file one.hpp')
call feedkeys(' a', 'xt')
call assert_equal(s:source, bufnr())
call delete('file one.hpp')
call feedkeys(' a', 'xt')
call assert_equal('file one.h', expand('%:t'))
call feedkeys(' a', 'xt')
call assert_equal(s:source, bufnr())
call delete('file one.h')

call assert_match('VM-Find-Under', maparg('<C-N>', 'n'))
call assert_equal('', maparg('<C-P>', 'n'))
call assert_match('YRReplace', maparg('[y', 'n'))
call assert_match('YRReplace', maparg(']y', 'n'))
call assert_equal(':BLines<CR>', maparg(' /', 'n'))
if executable('rg')
    call assert_equal(':Rg<CR>', maparg(' g', 'n'))
    call assert_equal(':RG<CR>', maparg(' G', 'n'))
elseif executable('ag')
    call assert_equal(':Ag<CR>', maparg(' g', 'n'))
    call assert_equal(':Ag!<CR>', maparg(' G', 'n'))
else
    call assert_equal(':ProjectSearch<Space>', maparg(' g', 'n'))
    call assert_equal(':ProjectSearch<Space>', maparg(' G', 'n'))
endif
for s:key in ['F', 'P', 'L', 'K']
    call assert_equal('', maparg('<C-X><C-' . s:key . '>', 'i'))
endfor
if executable('rg') || executable('ag')
    call assert_match('fzf#vim#complete#path', maparg('<C-X><C-J>', 'i'))
endif
call cursor(1, 6)
let @/ = 'previous'
nohlsearch
call feedkeys(' w', 'xt')
call assert_equal('qf', &filetype)
call assert_equal(1, v:hlsearch)
call assert_match(@/, getline(1))
call assert_notequal(synIDtrans(hlID('Search')), synIDtrans(hlID('QuickFixLine')))
call assert_equal(1, len(getqflist()))
cclose
call assert_match(@/, getline(1))
nohlsearch
call feedkeys("\<F5>", 'xt')
call assert_equal(1, len(getqflist()))
call assert_equal('file one.c', fnamemodify(bufname(getqflist()[0].bufnr), ':t'))
cclose
let s:previous = @/
call feedkeys(' lt', 'xt')
call assert_equal(1, len(getqflist()))
ProjectSearch MissingNoResults
call assert_equal(s:previous, @/)
call assert_equal([], getqflist())

edit sample.txt
for s:key in s:cpp_keys + ['gd', 'gr']
    call assert_equal('', maparg(s:key, 'n'), s:key)
endfor
call setline(1, ['alpha', 'bravo', 'xx'])
call feedkeys('ggyyjyyjp', 'xt')
call assert_equal('bravo', getline(4))
call feedkeys('[y', 'xt')
call assert_equal('alpha', getline(4))
call feedkeys(']y', 'xt')
call assert_equal('bravo', getline(4))

call setline(1, ['apple', 'orange', 'apple', 'orange'])
call cursor(1, 1)
call feedkeys(' k', 'xt')
let @/ = 'orange'
call feedkeys('n', 'xt')
call assert_equal(2, line('.'))
call cursor(1, 1)
call feedkeys(']k', 'xt')
call assert_equal(3, line('.'))
call feedkeys('[k', 'xt')
call assert_equal(1, line('.'))
call feedkeys(' K', 'xt')
call setqflist([{'bufnr': bufnr(), 'lnum': 1}, {'bufnr': bufnr(), 'lnum': 3}])
call feedkeys(']q', 'xt')
call assert_equal(3, line('.'))
call feedkeys('[q', 'xt')
call assert_equal(1, line('.'))

edit sample.c
call feedkeys("iife\<Tab>ready\<Tab>run();\<Tab>stop();\<Esc>", 'xt')
call assert_equal(['if (ready) {', '    run();', '} else {', '    stop();', '}'], getline(1, '$'))
edit loop.c
call feedkeys("ifor\<Tab>size\<Tab>j\<Tab>++\<Tab>run();\<Esc>", 'xt')
call assert_equal(['for (j = 0; j < size; j++) {', '    run();', '}'], getline(1, '$'))
edit function.c
call feedkeys("ifun\<Tab>int\<Tab>read_value\<Tab>void\<Tab>return 0;\<Esc>", 'xt')
call assert_equal(['int read_value(void) {', '    return 0;', '}'], getline(1, '$'))
edit widget.h
call feedkeys("ioncec\<Tab>\<Esc>", 'xt')
call assert_equal('#ifndef _WIDGET_H_', getline(1))
call assert_equal('#define _WIDGET_H_', getline(2))
call assert_equal('extern "C" {', getline(5))
edit widget.cpp
call feedkeys("imfun\<Tab>\<Esc>", 'xt')
call assert_equal('void widget::memberFunction() {', getline(1))
edit handler.cpp
call feedkeys("itry\<Tab>...\<Esc>", 'xt')
call assert_equal('try {', getline(1))
call assert_equal('} catch (...) {', getline(3))

edit sample.rs
call assert_equal('rust', &filetype)
call assert_equal('rust', get(b:, 'current_syntax', ''))
call assert_true(exists('b:did_indent'))
edit sample.cpp
call assert_match('SwitchSourceHeader', maparg(' a', 'n'))
call feedkeys("idox\<Tab>\<Esc>", 'xt')
call assert_match('@brief', getline(2))
call assert_match('@param', getline(3))
call assert_match('@return', getline(4))
call assert_equal('', mapcheck(' ', 'i'))
edit sample.py
for s:key in s:cpp_keys
    call assert_equal('', maparg(s:key, 'n'), s:key)
endfor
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
    call feedkeys(' ll', 'xt')
    call assert_match('F401', get(get(getqflist(), 0, {}), 'text', ''))
endif
if !empty(v:errors)
    call writefile(v:errors, '/dev/stderr', 'a')
    cquit
endif
qa!
