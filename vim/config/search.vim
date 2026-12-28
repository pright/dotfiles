" Project search from Vim's current working directory.
let s:rg_config = expand('~/.config/dotfiles/rg.conf')
if executable('rg')
    if !exists('$RIPGREP_CONFIG_PATH') && filereadable(s:rg_config)
        let $RIPGREP_CONFIG_PATH = s:rg_config
    endif
    let &grepprg = 'rg --vimgrep --smart-case --'
    let &grepformat = '%f:%l:%c:%m'
    let $FZF_DEFAULT_COMMAND = 'rg --files'
    nnoremap <silent> <leader>g :Rg<CR>
    nnoremap <silent> <leader>G :RG<CR>
    inoremap <expr> <C-X><C-J> fzf#vim#complete#path('rg --files')
elseif executable('ag')
    let &grepprg = 'ag --vimgrep --smart-case --'
    let &grepformat = '%f:%l:%c:%m'
    let $FZF_DEFAULT_COMMAND = 'ag -g ""'
    nnoremap <silent> <leader>g :Ag<CR>
    nnoremap <silent> <leader>G :Ag!<CR>
    imap <C-X><C-J> <plug>(fzf-complete-file-ag)
else
    let &grepprg = 'grep -rInHE --exclude-dir=.git'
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

function! s:ProjectSearch(pattern) abort
    if empty(a:pattern)
        return
    endif
    let l:lines = systemlist(&grepprg . ' ' . shellescape(a:pattern) . ' .')
    if v:shell_error > 1
        echoerr join(l:lines, "\n")
        return
    endif
    call setqflist([], ' ', {'title': a:pattern, 'lines': l:lines, 'efm': &grepformat})
    cwindow
    if empty(l:lines)
        echo 'No matches'
    endif
endfunction
command! -nargs=+ ProjectSearch call <SID>ProjectSearch(<q-args>)
nnoremap <silent> <F5> :call <SID>ProjectSearch(expand('<cword>'))<CR>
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

" Insert mode completion
imap <c-x><c-p> <plug>(fzf-complete-path)
imap <c-x><c-f> <plug>(fzf-complete-file)
imap <c-x><c-l> <plug>(fzf-complete-buffer-line)

" Advanced customization using autoload functions
inoremap <expr> <c-x><c-k> fzf#vim#complete#word({'left': '15%'})

nnoremap <silent> <leader>f :Files<CR>
nnoremap <silent> <leader>t :BTags<CR>
nnoremap <silent> <leader>T :Tags<CR>
nnoremap <silent> <leader>r :History<CR>
nnoremap <silent> <leader>: :History:<CR>
nnoremap <silent> <leader>b :Buffers<CR>
