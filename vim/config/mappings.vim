" Global mappings. Filetype and LSP mappings stay with their buffer setup.

" Editing
nnoremap Q gq
xnoremap Q gq
inoremap <C-U> <C-G>u<C-U>

vmap <Enter> <Plug>(EasyAlign)
let g:table_mode_map_prefix = '<leader>mt'
let g:yankring_replace_n_pkey = '[y'
let g:yankring_replace_n_nkey = ']y'

" Panels and project search
nnoremap <silent> <F3> :NERDTreeToggle<CR>
nnoremap <silent> <F4> :TagbarToggle<CR>
nnoremap <silent> <F5> :SearchWord<CR>
nnoremap <silent> <F6> :YRShow<CR>
nnoremap <silent> <leader>w :SearchWord<CR>
nnoremap <silent> <leader>lt :ProjectSearch TODO<Bar>FIXME<Bar>XXX<CR>
if executable('rg')
    nnoremap <silent> <leader>g :Rg<CR>
    nnoremap <silent> <leader>G :RG<CR>
elseif executable('ag')
    nnoremap <silent> <leader>g :Ag<CR>
    nnoremap <silent> <leader>G :Ag!<CR>
else
    nnoremap <leader>g :ProjectSearch<Space>
    nnoremap <leader>G :ProjectSearch<Space>
endif

" fzf result actions
let g:fzf_action = {
            \ 'ctrl-t': 'tab split',
            \ 'ctrl-x': 'split',
            \ 'ctrl-v': 'vsplit' }
let g:fzf_commands_expect = 'alt-enter,ctrl-x'
if executable('rg') || executable('ag')
    inoremap <expr> <C-X><C-J> fzf#vim#complete#path($FZF_DEFAULT_COMMAND)
endif
nmap <leader><tab> <Plug>(fzf-maps-n)
xmap <leader><tab> <Plug>(fzf-maps-x)
omap <leader><tab> <Plug>(fzf-maps-o)

nnoremap <silent> <leader>f :Files<CR>
nnoremap <silent> <leader>t :BTags<CR>
nnoremap <silent> <leader>T :Tags<CR>
nnoremap <silent> <leader>r :History<CR>
nnoremap <silent> <leader>: :History:<CR>
nnoremap <silent> <leader>b :Buffers<CR>
nnoremap <silent> <leader>/ :BLines<CR>

" Quickfix
nnoremap <silent> <leader>n :cn<CR>
nnoremap <silent> <leader>p :cp<CR>
nnoremap <silent> [q :cprevious<CR>
nnoremap <silent> ]q :cnext<CR>
nnoremap <silent> <leader>q :call asyncrun#quickfix_toggle(6)<CR>

" Keep n/N on the last search even when the cursor is on a highlighted word.
let g:interestingWordsDefaultMappings = 0
nnoremap <silent> <leader>k :call InterestingWords('n')<CR>
xnoremap <silent> <leader>k :call InterestingWords('v')<CR>
nnoremap <silent> <leader>K :call UncolorAllWords()<CR>
nnoremap <silent> [k :call WordNavigation(0)<CR>
nnoremap <silent> ]k :call WordNavigation(1)<CR>

" Source indexes and cscope
if exists(':UpdateTags') == 2
    nnoremap <silent> <leader>u :UpdateTags<CR>
    nnoremap <silent> <leader>U :UpdateTagsSync<CR>
endif
if has('cscope') && executable('cscope')
    nnoremap <C-_>s :cs find s <C-R>=expand("<cword>")<CR><CR>
    nnoremap <C-_>g :cs find g <C-R>=expand("<cword>")<CR><CR>
    nnoremap <C-_>c :cs find c <C-R>=expand("<cword>")<CR><CR>
    nnoremap <C-_>t :cs find t <C-R>=expand("<cword>")<CR><CR>
    nnoremap <C-_>e :cs find e <C-R>=expand("<cword>")<CR><CR>
    nnoremap <C-_>f :cs find f <C-R>=expand("<cfile>")<CR><CR>
    nnoremap <C-_>i :cs find i ^<C-R>=expand("<cfile>")<CR>$<CR>
    nnoremap <C-_>d :cs find d <C-R>=expand("<cword>")<CR><CR>
endif

" Vimux
if exists(':VimuxSendRegister') == 2
    xnoremap <silent> <leader>vs "vy:VimuxSendRegister v<CR>
    nmap <leader>vs vip<leader>vs
    nnoremap <leader>vp :VimuxPromptCommand<CR>
    nnoremap <leader>vm :call VimuxRunCommand('make')<CR>
    nnoremap <leader>vc :call VimuxRunCommand('make clean')<CR>
    nnoremap <leader>va :call VimuxPromptCommand('make ')<CR>
    nnoremap <leader>vl :VimuxRunLastCommand<CR>
    nnoremap <leader>vi :VimuxInspectRunner<CR>
    nnoremap <leader>vq :VimuxCloseRunner<CR>
    nnoremap <leader>vx :VimuxInterruptRunner<CR>
    nnoremap <leader>vz :VimuxZoomRunner<CR>
endif
