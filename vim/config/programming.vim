" cscope
if has('cscope') && executable('cscope')
    set csprg=cscope
    set csto=0
    set cst
    set nocsverb
    " add any database in current directory
    if filereadable("cscope.out")
        cs add cscope.out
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

" ctags
if executable('update_tags')
    if has('cscope') && executable('cscope')
        nnoremap <silent> <leader>u :AsyncRun -silent -post=:cs\ reset update_tags<CR>
        nnoremap <silent> <leader><leader>u :!update_tags<CR>:cs reset<CR><CR>
    else
        nnoremap <silent> <leader>u :AsyncRun -silent update_tags<CR>
        nnoremap <silent> <leader><leader>u :!update_tags<CR>
    endif
endif

" a.vim
nnoremap <silent> <leader>a :A<CR>
" Remove a.vim's insert mappings after lazy loading so Space is immediate.
augroup vimrc_alternate
    autocmd!
    autocmd User a.vim silent! iunmap <leader>ih
    autocmd User a.vim silent! iunmap <leader>is
    autocmd User a.vim silent! iunmap <leader>ihn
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
let g:DoxygenToolkit_authorName="pright"
let g:DoxygenToolkit_briefTag_funcName="yes"
nnoremap <silent> <leader>da :DoxAuthor<CR>
nnoremap <silent> <leader>df :Dox<CR>
nnoremap <silent> <leader>db :DoxBlock<CR>
nnoremap <silent> <leader>dc O/** */<Left><Left>

" CCTree
" using my own command to generate cctree.out because cctree cannot parse the
" one which ccglue generates.
nnoremap <silent> <F10> :MyCCTreeLoadXRefDB<CR>
nnoremap <silent> <F10>r :MyCCTreeLoadDB<CR>

command! -nargs=0 MyCCTreeLoadXRefDB call MyCCTreeLoadDBFunc(0)
command! -nargs=0 MyCCTreeLoadDB call MyCCTreeLoadDBFunc(1)

function! MyCCTreeLoadDBFunc(rebuild) abort
    if a:rebuild || !filereadable("cctree.out")
        CCTreeLoadDB cscope.out
        CCTreeSaveXRefDB cctree.out
    else
        CCTreeLoadXRefDBFromDisk cctree.out
    endif
endfunction

" Jedi
let g:jedi#goto_assignments_command = '<leader>jg'
let g:jedi#usages_command = '<leader>jn'
let g:jedi#rename_command = '<leader>jr'
let g:jedi#goto_command = '<leader>jd'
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
        autocmd FileType python nnoremap <buffer> <silent> <leader>8 :call <SID>RuffCheck()<CR>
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
