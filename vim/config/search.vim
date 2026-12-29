" Project search from Vim's current working directory.
let s:rg_config = expand('~/.config/dotfiles/rg.conf')
let s:follow = $DOTFILES_FOLLOW_SYMLINKS ==# '0' ? '' : ' --follow'
if executable('rg')
    if !exists('$RIPGREP_CONFIG_PATH') && filereadable(s:rg_config)
        let $RIPGREP_CONFIG_PATH = s:rg_config
    endif
    let &grepprg = 'rg' . s:follow . ' --vimgrep --smart-case --'
    let &grepformat = '%f:%l:%c:%m'
    let $FZF_DEFAULT_COMMAND = 'rg' . s:follow . ' --files'
    " fzf.vim keeps pre-defined commands. Use the same options from :Rg and Space g.
    let s:rg = 'rg' . s:follow . ' --column --line-number --no-heading --color=always --smart-case -- '
    command! -bang -nargs=* Rg call fzf#vim#grep(s:rg . fzf#shellescape(<q-args>), fzf#vim#with_preview(), <bang>0)
    command! -bang -nargs=* RG call fzf#vim#grep2(s:rg, <q-args>, fzf#vim#with_preview(), <bang>0)
    nnoremap <silent> <leader>g :Rg<CR>
    nnoremap <silent> <leader>G :RG<CR>
    inoremap <expr> <C-X><C-J> fzf#vim#complete#path($FZF_DEFAULT_COMMAND)
elseif executable('ag')
    let &grepprg = 'ag' . s:follow . ' --vimgrep --smart-case --'
    let &grepformat = '%f:%l:%c:%m'
    let $FZF_DEFAULT_COMMAND = 'ag' . s:follow . ' -g .'
    command! -bang -nargs=* Ag call fzf#vim#ag(<q-args>, s:follow, fzf#vim#with_preview(), <bang>0)
    nnoremap <silent> <leader>g :Ag<CR>
    nnoremap <silent> <leader>G :Ag!<CR>
    inoremap <expr> <C-X><C-J> fzf#vim#complete#path($FZF_DEFAULT_COMMAND)
else
    let &grepprg = 'grep ' . (empty(s:follow) ? '-r' : '-R') . ' -InHE --devices=skip --exclude-dir=.git'
    if filereadable(expand('~/.agignore'))
        let &grepprg .= ' --exclude-from=' . shellescape(expand('~/.agignore'))
    else
        let &grepprg .= ' --exclude=tags --exclude=cscope.*'
    endif
    let &grepprg .= ' --'
    let &grepformat = '%f:%l:%m'
    nnoremap <leader>g :ProjectSearch<Space>
    nnoremap <leader>G :ProjectSearch<Space>
endif

" Keep link warnings out of quickfix without hiding unrelated scan errors.
function! s:LinkWarning(line) abort
    let l:msg = substitute(a:line, '^\%(rg\|grep\): ', '', '')
    for l:pattern in [
                \ '^File system loop found: \zs.\+\ze points to an ancestor ',
                \ '^.\+\ze: .* (os error \%(2\|20\|40\))$',
                \ '^.\+\ze: \%(warning: recursive directory loop\|No such file or directory\|Not a directory\|Too many levels of symbolic links\)$',
                \ '^ERR: Recursive directory loop: \zs.\+$',
                \ '^ERR: Skipping \zs.\+\ze: Error fstat()ing file\.$']
        if getftype(matchstr(l:msg, l:pattern)) ==# 'link'
            return 1
        endif
    endfor
    return 0
endfunction

function! s:ProjectSearch(pattern) abort
    if empty(a:pattern)
        return
    endif
    let l:errfile = tempname()
    try
        let l:cmd = 'LC_MESSAGES=C ' . &grepprg . ' ' . shellescape(a:pattern) . ' .'
        let l:lines = systemlist('(' . l:cmd . ') 2>' . shellescape(l:errfile))
        let l:status = v:shell_error
        let l:errors = readfile(l:errfile)
    finally
        call delete(l:errfile)
    endtry
    if !empty(l:errors)
        if l:status > 2 || empty(s:follow) || !empty(filter(copy(l:errors), '!s:LinkWarning(v:val)'))
            echoerr join(l:errors, "\n")
            return
        endif
        echomsg printf('Skipped %d symlink(s).', len(l:errors))
    elseif l:status > 1
        echoerr 'Search failed with status ' . l:status
        return
    endif
    call setqflist([], ' ', {'title': a:pattern, 'lines': l:lines, 'efm': &grepformat})
    cwindow
    if empty(l:lines)
        echo 'No matches'
    endif
    return !empty(l:lines)
endfunction

function! s:SearchWord() abort
    let l:word = expand('<cword>')
    if s:ProjectSearch(escape(l:word, '\.^$*+?()[]{}|'))
        " Match rg/ag smart-case and grep's case-sensitive fallback.
        let l:case = &grepprg =~# '--smart-case' && l:word !~# '\u' ? '\c' : '\C'
        let @/ = '\V' . l:case . escape(l:word, '\')
        return 1
    endif
    return v:hlsearch
endfunction

command! -nargs=+ ProjectSearch call <SID>ProjectSearch(<q-args>)
" Vim restores the highlighting state when a function returns. Set it in the mapping.
nnoremap <silent> <F5> :let v:hlsearch = <SID>SearchWord()<CR>
nmap <silent> <leader>w <F5>
nnoremap <silent> <leader>/ :BLines<CR>
nnoremap <silent> <leader>lt :call <SID>ProjectSearch('TODO<Bar>FIXME<Bar>XXX')<CR>

" fzf.vim
" This is the default extra key bindings
let g:fzf_action = {
            \ 'ctrl-t': 'tab split',
            \ 'ctrl-x': 'split',
            \ 'ctrl-v': 'vsplit' }

" Default fzf layout
" - down / up / left / right
let g:fzf_layout = { 'down': '~40%' }

" Customize fzf colors to match your color scheme
let g:fzf_colors = {
            \ 'fg':      ['fg', 'Normal'],
            \ 'bg':      ['bg', 'Normal'],
            \ 'hl':      ['fg', 'Comment'],
            \ 'fg+':     ['fg', 'CursorLine', 'CursorColumn', 'Normal'],
            \ 'bg+':     ['bg', 'CursorLine', 'CursorColumn'],
            \ 'hl+':     ['fg', 'Statement'],
            \ 'info':    ['fg', 'PreProc'],
            \ 'prompt':  ['fg', 'Conditional'],
            \ 'pointer': ['fg', 'Exception'],
            \ 'marker':  ['fg', 'Keyword'],
            \ 'spinner': ['fg', 'Label'],
            \ 'header':  ['fg', 'Comment'] }

" [Buffers] Jump to the existing window if possible
let g:fzf_buffers_jump = 1

" [[B]Commits] Customize the options used by 'git log':
let g:fzf_commits_log_options = '--graph --color=always --format="%C(auto)%h%d %s %C(black)%C(bold)%cr"'

" [Tags] Command to generate tags file
if executable('update_tags')
    let g:fzf_tags_command = 'update_tags'
endif

" [Commands] --expect expression for directly executing the command
let g:fzf_commands_expect = 'alt-enter,ctrl-x'

" Mapping selecting mappings
nmap <leader><tab> <plug>(fzf-maps-n)
xmap <leader><tab> <plug>(fzf-maps-x)
omap <leader><tab> <plug>(fzf-maps-o)

nnoremap <silent> <leader>f :Files<CR>
nnoremap <silent> <leader>t :BTags<CR>
nnoremap <silent> <leader>T :Tags<CR>
nnoremap <silent> <leader>r :History<CR>
nnoremap <silent> <leader>: :History:<CR>
nnoremap <silent> <leader>b :Buffers<CR>
