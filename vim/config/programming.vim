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

function! s:CppMappings() abort
    nmap <buffer> <silent> <expr> gd <SID>CppNavigation('definition', 'tag')
    nmap <buffer> <silent> <expr> gr <SID>CppNavigation('references', 's')
    nmap <buffer> <silent> <expr> <leader>lc <SID>CppNavigation('call-hierarchy-incoming', 'c')
    nmap <buffer> <silent> <expr> <leader>lC <SID>CppNavigation('call-hierarchy-outgoing', 'd')

    nnoremap <buffer> <silent> <leader>a :A<CR>
    nnoremap <buffer> <silent> <leader>ih :IHS<CR>
    nnoremap <buffer> <silent> <leader>is :IHS<CR>:A<CR>
    nnoremap <buffer> <silent> <leader>in :IHN<CR>
    nnoremap <buffer> <silent> <leader>da :DoxAuthor<CR>
    nnoremap <buffer> <silent> <leader>df :Dox<CR>
    nnoremap <buffer> <silent> <leader>db :DoxBlock<CR>
    nnoremap <buffer> <silent> <leader>dc O/** */<Left><Left>
endfunction

augroup vimrc_cpp
    autocmd!
    " a.vim installs global mappings when the first C/C++ buffer opens.
    autocmd User a.vim silent! iunmap <leader>ih
    autocmd User a.vim silent! iunmap <leader>is
    autocmd User a.vim silent! iunmap <leader>ihn
    autocmd User a.vim silent! nunmap <leader>ih
    autocmd User a.vim silent! nunmap <leader>is
    autocmd User a.vim silent! nunmap <leader>ihn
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

" DoxygenToolkit
let g:DoxygenToolkit_authorName = get(g:, 'DoxygenToolkit_authorName', 'pright')
let g:DoxygenToolkit_briefTag_funcName="yes"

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

" gist-vim
if !exists('g:github_user') && empty($GITHUB_USER)
    let g:github_user = 'pright'
endif
let g:gist_detect_filetype = 1

" vim-snipmate
let g:snipMate = { 'snippet_version': 1,
            \ 'snippet_dirs': split(&runtimepath, ',') + [fnamemodify(resolve(expand('<sfile>:p')), ':h:h')] }
