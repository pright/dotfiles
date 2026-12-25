set laststatus=2 ruler showcmd number relativenumber
set backspace=indent,eol,start hidden history=1000
set scrolloff=5 sidescrolloff=8 splitbelow splitright signcolumn=yes
set wildmenu wildmode=longest:full,full
set timeout timeoutlen=500 ttimeout ttimeoutlen=50 updatetime=400
set smarttab expandtab tabstop=4 shiftwidth=4 softtabstop=4
set cinoptions+=:0
set encoding=utf-8
set fileencodings=ucs-bom,utf-8,cp936,gb18030,big5,euc-jp,euc-kr,latin1
set completeopt=longest,menu
set incsearch hlsearch ignorecase smartcase
set foldmethod=manual foldlevel=99

" Double slashes encode the original path to avoid name collisions.
for s:name in ['backup', 'swap', 'undo']
    let s:dir = expand('~/.vim/' . s:name)
    if !isdirectory(s:dir)
        call mkdir(s:dir, 'p', 0700)
    endif
endfor
set backup backupdir=~/.vim/backup// directory=~/.vim/swap//
if has('persistent_undo')
    set undofile undodir=~/.vim/undo//
endif

filetype plugin indent on
syntax enable
augroup vimrcEx
    autocmd!
    autocmd FileType qf wincmd J
    autocmd FileType text setlocal textwidth=78
    autocmd BufReadPre * if getfsize(expand('<afile>')) > 5 * 1024 * 1024 |
                \ setlocal synmaxcol=300 | endif
    autocmd BufReadPost *
                \ if line("'\"") > 1 && line("'\"") <= line("$") |
                \   exe "normal! g`\"" |
                \ endif

augroup END

if !exists(":DiffOrig")
    command DiffOrig vert new | set bt=nofile | r # | 0d_ | diffthis
                \ | wincmd p | diffthis
endif

set helplang=cn

set tags=./tags;,tags;
