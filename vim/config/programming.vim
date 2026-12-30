" cscope
if has('cscope') && executable('cscope')
    set csprg=cscope
    set csto=0
    set cst
    set nocsverb
    " add any database in current directory
    if filereadable("cscope.out")
        execute 'cs add' fnameescape(fnamemodify('cscope.out', ':p'))
    elseif filereadable($CSCOPE_DB)
        execute 'cs add' fnameescape($CSCOPE_DB)
    endif
    set csverb
    set cscopequickfix=s-,c-,d-,i-,t-,e-
    nnoremap <C-_>s :cs find s <C-R>=expand("<cword>")<CR><CR>
    nnoremap <C-_>g :cs find g <C-R>=expand("<cword>")<CR><CR>
    nnoremap <C-_>c :cs find c <C-R>=expand("<cword>")<CR><CR>
    nnoremap <C-_>t :cs find t <C-R>=expand("<cword>")<CR><CR>
    nnoremap <C-_>e :cs find e <C-R>=expand("<cword>")<CR><CR>
    nnoremap <C-_>f :cs find f <C-R>=expand("<cfile>")<CR><CR>
    nnoremap <C-_>i :cs find i ^<C-R>=expand("<cfile>")<CR>$<CR>
    nnoremap <C-_>d :cs find d <C-R>=expand("<cword>")<CR><CR>
endif

" Capture the database path before AsyncRun starts. The user can change
" directories before the command finishes.
if executable('update_tags')
    function! s:RefreshCscope(db, status) abort
        if a:status != 0 || !has('cscope') || !executable('cscope') || !filereadable(a:db)
            return
        endif
        if cscope_connection(2, a:db)
            cs reset
        else
            execute 'cs add' fnameescape(a:db)
        endif
    endfunction

    function! s:UpdateTags(async) abort
        let l:db = fnamemodify('cscope.out', ':p')
        if a:async && exists(':AsyncRun') == 2
            let l:post = printf('call %sRefreshCscope(%s, g:asyncrun_code)', expand('<SID>'), string(l:db))
            call asyncrun#run('', {'silent': 1, 'post': l:post}, 'update_tags')
        else
            !update_tags
            call s:RefreshCscope(l:db, v:shell_error)
        endif
    endfunction
    nnoremap <silent> <leader>u :call <SID>UpdateTags(1)<CR>
    nnoremap <silent> <leader>U :call <SID>UpdateTags(0)<CR>
endif

" Decide at keypress time, including while clangd is starting or after it exits.
" Never fall through to Vim's gr{char}, which would replace text.
function! s:CppNavigation(action, fallback) abort
    if exists('*lsp#get_server_status') && lsp#get_server_status('clangd') ==# 'running'
        return "\<Plug>(lsp-" . a:action . ")"
    endif
    if a:fallback ==# 'tag'
        return "\<C-]>"
    endif
    if has('cscope') && cscope_connection()
        return "\<C-_>" . a:fallback
    endif
    return ":echo 'No clangd or cscope database. Run update_tags to build an index.'\<CR>"
endfunction

" Only switch when there is a single readable counterpart beside this file.
function! s:SwitchSourceHeader() abort
    let l:headers = ['h', 'hh', 'hpp', 'hxx', 'H']
    let l:sources = ['c', 'cc', 'cpp', 'cxx', 'C']
    let l:ext = expand('%:e')
    if index(l:headers, l:ext) >= 0
        let l:suffixes = l:sources
    elseif index(l:sources, l:ext) >= 0
        let l:suffixes = l:headers
    else
        echo 'No alternate for this extension.'
        return
    endif
    let l:base = expand('%:p:r') . '.'
    let l:matches = []
    for l:suffix in l:suffixes
        if filereadable(l:base . l:suffix)
            call add(l:matches, l:base . l:suffix)
        endif
    endfor
    if len(l:matches) == 1
        execute 'edit' fnameescape(l:matches[0])
    elseif empty(l:matches)
        echo 'No matching header or source in this directory.'
    else
        echo 'Multiple matches: ' . join(map(l:matches, 'fnamemodify(v:val, ":t")'), ', ')
    endif
endfunction

function! s:CppMappings() abort
    nmap <buffer> <silent> <expr> gd <SID>CppNavigation('definition', 'tag')
    nmap <buffer> <silent> <expr> gr <SID>CppNavigation('references', 's')
    nmap <buffer> <silent> <expr> <leader>lc <SID>CppNavigation('call-hierarchy-incoming', 'c')
    nmap <buffer> <silent> <expr> <leader>lC <SID>CppNavigation('call-hierarchy-outgoing', 'd')

    nnoremap <buffer> <silent> <leader>a :call <SID>SwitchSourceHeader()<CR>
endfunction

augroup vimrc_cpp
    autocmd!
    autocmd FileType c,cpp call <SID>CppMappings()
augroup END

" OmniCppComplete
let OmniCpp_GlobalScopeSearch = 1
let OmniCpp_NamespaceSearch = 1
let OmniCpp_DisplayMode = 1
let OmniCpp_ShowScopeInAbbr = 0
let OmniCpp_ShowPrototypeInAbbr = 1
let OmniCpp_ShowAccess = 1
let OmniCpp_MayCompleteDot = 1
let OmniCpp_MayCompleteArrow = 1
let OmniCpp_MayCompleteScope = 1

" Jedi
let g:jedi#goto_assignments_command = '<leader>jg'
let g:jedi#usages_command = 'gr'
let g:jedi#rename_command = '<leader>lr'
let g:jedi#goto_command = 'gd'
let g:jedi#goto_stubs_command = '<leader>js'

" Ruff checks the unsaved buffer, using its filename for project settings.
if executable('ruff')
    function! s:RuffCheck() abort
        let l:cmd = 'ruff check --output-format=concise --stdin-filename ' . shellescape(expand('%:p')) . ' -'
        let l:lines = systemlist(l:cmd, join(getline(1, '$'), "\n") . "\n")
        if v:shell_error > 1
            echoerr join(l:lines, "\n")
            return
        endif
        call setqflist([], 'r', {'title': 'Ruff', 'lines': l:lines, 'efm': '%f:%l:%c: %m,%-G%.%#'})
        cwindow
    endfunction
    augroup vimrc_ruff
        autocmd!
        autocmd FileType python nnoremap <buffer> <silent> <leader>ll :call <SID>RuffCheck()<CR>
    augroup END
endif

" Keep C/C++ braces attached in upstream snippets without copying whole templates.
function! s:GetSnippets(scopes, trigger) abort
    let l:snippets = snipMate#GetSnippets(a:scopes, a:trigger)
    if &filetype ==# 'c' || &filetype ==# 'cpp'
        for l:variants in values(l:snippets)
            for l:item in values(l:variants)
                " SnipMate stores each variant as [body, parser version].
                if type(l:item) == v:t_list
                    let l:item[0] = substitute(l:item[0], '\n\s*{\ze\%(\n\|$\)', ' {', 'g')
                endif
            endfor
        endfor
    endif
    return l:snippets
endfunction

let g:snipMate = { 'snippet_version': 1,
            \ 'get_snippets': function('s:GetSnippets'),
            \ 'snippet_dirs': split(&runtimepath, ',') + [fnamemodify(resolve(expand('<sfile>:p')), ':h:h')] }
