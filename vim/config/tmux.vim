if !executable('tmux')
    finish
endif

let g:VimuxHeight = '40%'
let g:VimuxOrientation = 'h'

function! s:SendRegister(reg) abort
    call VimuxSendText(getreg(a:reg))
    call VimuxSendKeys('Enter')
endfunction

command! -register VimuxSendRegister call <SID>SendRegister(<q-reg>)
