let g:tmuxline_preset = 'tmux'
if !executable('tmux')
    finish
endif

let g:VimuxHeight = '40%'
let g:VimuxOrientation = 'h'

function! s:SendSelection() abort
    call VimuxSendText(@v)
    call VimuxSendKeys('Enter')
endfunction

xnoremap <silent> <leader>vs "vy:call <SID>SendSelection()<CR>
nmap <leader>vs vip<leader>vs
nnoremap <leader>vp :VimuxPromptCommand<CR>
nnoremap <leader>vm :call VimuxRunCommand('make')<CR>
nnoremap <leader>vmc :call VimuxRunCommand('make clean')<CR>
nnoremap <leader>vma :call VimuxPromptCommand('make ')<CR>
nnoremap <leader>vl :VimuxRunLastCommand<CR>
nnoremap <leader>vi :VimuxInspectRunner<CR>
nnoremap <leader>vq :VimuxCloseRunner<CR>
nnoremap <leader>vx :VimuxInterruptRunner<CR>
nnoremap <leader>vz :VimuxZoomRunner<CR>
