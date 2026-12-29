nnoremap Q gq
xnoremap Q gq
inoremap <C-U> <C-G>u<C-U>

" QuickFix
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

" NerdTree
let NERDTreeWinPos="left"
nnoremap <silent> <F3> :NERDTreeToggle<CR>

" YankRing
let g:yankring_history_file = '.yankring_history'
let g:yankring_replace_n_pkey = '[y'
let g:yankring_replace_n_nkey = ']y'
nnoremap <silent> <F6> :YRShow<CR>

" tagbar
let g:tagbar_sort = 0
let g:tagbar_left = 0
nnoremap <silent> <F4> :TagbarToggle<CR>

" vim-easy-align
" Start interactive EasyAlign in visual mode (e.g. vip<Enter>)
vmap <Enter> <Plug>(EasyAlign)

" vim-table-mode
let g:table_mode_map_prefix = '<leader>mt'
let g:table_mode_corner_corner = '+'

" nerdcommenter
let g:NERDCustomDelimiters = {
            \ 'asm': { 'left': '/*', 'right': '*/' }
            \ }
let g:NERDSpaceDelims = 1
