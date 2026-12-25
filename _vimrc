set nocompatible
let mapleader = " "
if filereadable(expand('~/.vimrc.local'))
    source ~/.vimrc.local
endif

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

nnoremap Q gq
xnoremap Q gq
inoremap <C-U> <C-G>u<C-U>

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

" vim-plug
if empty(globpath(&runtimepath, 'autoload/plug.vim'))
    finish
endif
call plug#begin('~/.vim/plugged')

" My plugins
" color scheme
Plug 'vim-scripts/peaksea'
Plug 'vim-scripts/blackboard.vim'

" documents
Plug 'yianwillis/vimcdoc', { 'as': 'yianwillis-vimcdoc' }

" general utils
Plug 'vim-scripts/YankRing.vim'
Plug 'easymotion/vim-easymotion'
Plug 'vim-airline/vim-airline'
Plug 'junegunn/fzf', { 'dir': '~/.fzf', 'do': './install --bin' }
Plug 'junegunn/fzf.vim'
Plug 'vim-scripts/visSum.vim'
Plug 'junegunn/vim-easy-align'
Plug 'mg979/vim-visual-multi', { 'branch': 'master' }
Plug 'kshenoy/vim-signature'
Plug 'tpope/vim-surround'
Plug 'tpope/vim-repeat'
Plug 'tpope/vim-obsession' | Plug 'dhruvasagar/vim-prosession'
Plug 'mattn/webapi-vim' | Plug 'mattn/gist-vim', { 'on': 'Gist' }
Plug 'preservim/vimux'
Plug 'dhruvasagar/vim-table-mode'
Plug 'edkolev/promptline.vim'
Plug 'edkolev/tmuxline.vim'
Plug 'lfv89/vim-interestingwords'
Plug 'justinmk/vim-dirvish'
Plug 'skywind3000/asyncrun.vim'
Plug 'glts/vim-magnum' | Plug 'glts/vim-radical'

" programming
Plug 'vim-scripts/a.vim', { 'for': ['c', 'cpp'] }
" Prefer an explicit binary, then clangd, then the newest versioned command.
function! s:FindClangd() abort
    if !get(g:, 'enable_lsp', 1) || !has('job') || !has('channel') || !has('timers')
        return ''
    endif
    if !empty(get(g:, 'clangd_path', ''))
        return exepath(g:clangd_path)
    endif
    if executable('clangd')
        return exepath('clangd')
    endif
    let l:versions = []
    for l:name in globpath(substitute($PATH, ':', ',', 'g'), 'clangd-[0-9]*', 0, 1)
        if l:name =~# 'clangd-\d\+$' && executable(l:name)
            call add(l:versions, str2nr(matchstr(l:name, '\d\+$')))
        endif
    endfor
    return empty(l:versions) ? '' : exepath('clangd-' . max(l:versions))
endfunction

let s:clangd = s:FindClangd()
let s:use_lsp = !empty(s:clangd) && filereadable(g:plug_home . '/vim-lsp/plugin/lsp.vim')
" Install both paths so changing machines or disabling clangd needs no reinstall.
call plug#('prabirshrestha/vim-lsp', s:use_lsp ? {} : {'on': []})
call plug#('mbbill/echofunc', s:use_lsp ? {'on': []} : {})
call plug#('vim-scripts/OmniCppComplete', {'for': s:use_lsp ? [] : ['c', 'cpp']})

Plug 'vim-scripts/DoxygenToolkit.vim', { 'for': ['c', 'cpp'] }
Plug 'preservim/nerdcommenter', { 'as': 'preservim-nerdcommenter' }
Plug 'hari-rangarajan/CCTree', { 'as': 'hari-rangarajan-CCTree' }
Plug 'davidhalter/jedi-vim', { 'do': 'git submodule update --init', 'for': 'python' }
Plug 'MarcWeber/vim-addon-mw-utils' | Plug 'tomtom/tlib_vim' | Plug 'garbas/vim-snipmate'
Plug 'honza/vim-snippets', { 'as': 'honza-vim-snippets' }
Plug 'tpope/vim-fugitive'
if has('nvim') || has('patch-8.0.902')
    Plug 'mhinz/vim-signify'
else
    Plug 'mhinz/vim-signify', { 'tag': 'legacy' }
endif
Plug 'preservim/nerdtree', { 'as': 'preservim-nerdtree', 'on': 'NERDTreeToggle' }
Plug 'preservim/tagbar', { 'as': 'preservim-tagbar', 'on': 'TagbarToggle' }
Plug 'godlygeek/tabular' | Plug 'preservim/vim-markdown', { 'as': 'preservim-vim-markdown', 'for': 'markdown' }
Plug 'mattn/emmet-vim', { 'for': ['html', 'css', 'javascript', 'typescript', 'vue', 'xml'] }
Plug 'michaeljsmith/vim-indent-object'
Plug 'tpope/vim-sleuth'
Plug 'rust-lang/rust.vim', { 'for': ['rust'] }
Plug 'will133/vim-dirdiff'

call plug#end()

if s:use_lsp
    let g:lsp_async_completion = 1
    let g:lsp_diagnostics_signs_insert_mode_enabled = 0
    let g:lsp_diagnostics_highlights_insert_mode_enabled = 0
    let g:lsp_diagnostics_float_insert_mode_enabled = 0
    let s:clangd_cmd = [s:clangd, '-j=' . max([1, get(g:, 'clangd_threads', 2)]),
                \ '--query-driver=/usr/bin/c++,/usr/bin/cc,/usr/bin/g++,/usr/bin/gcc']
    if !get(g:, 'clangd_background_index', 0)
        call add(s:clangd_cmd, '--background-index=false')
    endif

    function! s:ConfigureCpp() abort
        if index(['c', 'cpp'], &filetype) < 0
            return
        endif
        setlocal omnifunc=lsp#complete
        nmap <buffer> gd <Plug>(lsp-definition)
        nmap <buffer> gD <Plug>(lsp-declaration)
        nmap <buffer> gr <Plug>(lsp-references)
        nmap <buffer> K <Plug>(lsp-hover)
        nmap <buffer> <leader>li <Plug>(lsp-implementation)
        nmap <buffer> <leader>ld <Plug>(lsp-peek-definition)
        nmap <buffer> <leader>lr <Plug>(lsp-rename)
        nmap <buffer> <leader>la <Plug>(lsp-code-action)
        nmap <buffer> <leader>lf <Plug>(lsp-document-format)
        nnoremap <buffer> <leader>ls :LspStatus<CR>
        nmap <buffer> [d <Plug>(lsp-previous-diagnostic)
        nmap <buffer> ]d <Plug>(lsp-next-diagnostic)
    endfunction

    augroup vimrc_lsp
        autocmd!
        autocmd User lsp_setup call lsp#register_server({
                    \ 'name': 'clangd',
                    \ 'cmd': {info -> copy(s:clangd_cmd)},
                    \ 'allowlist': ['c', 'cpp']})
        autocmd User lsp_buffer_enabled call s:ConfigureCpp()
    augroup END
endif

" Color
if $TERM!="linux"
    if !has("gui_running")
        "set term=xterm
        set t_Co=256
    else
        set guioptions-=T
        set guifont=Monaco
    endif

    set background=dark
    if !empty(globpath(&runtimepath, 'colors/peaksea.vim'))
        colorscheme peaksea
    endif
elseif !empty(globpath(&runtimepath, 'colors/blackboard.vim'))
    colorscheme blackboard
endif

" QuickFix
nnoremap <silent> <leader>n :cn<CR>
nnoremap <silent> <leader>p :cp<CR>

" vimcdoc
" Set the language in help files
set helplang=cn

" NerdTree
let NERDTreeWinPos="left"
nnoremap <silent> <F3> :NERDTreeToggle<CR>

"" cscope
if has('cscope') && executable('cscope')
    set csprg=cscope
    set csto=0
    set cst
    set nocsverb
    " add any database in current directory
    if filereadable("cscope.out")
        cs add cscope.out
        " else add database pointed to by environment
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
set tags=./tags;,tags;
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

" Project search from Vim's current working directory.
if executable('rg')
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
    let &grepprg = 'grep -rInHE --exclude-dir=.git --exclude=tags --exclude=cscope.* --'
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

"" YankRing
let g:yankring_history_file = '.yankring_history'
nnoremap <silent> <F6> :YRShow<CR>

" CCTree
" using my own command to generate cctree.out because cctree cannot parse the
" one which ccglue generates.
nnoremap <silent> <F10> :MyCCTreeLoadXRefDB<CR>
nnoremap <silent> <F10>r :MyCCTreeLoadDB<CR>

command! -nargs=0 MyCCTreeLoadXRefDB call MyCCTreeLoadDBFunc(0)
command! -nargs=0 MyCCTreeLoadDB call MyCCTreeLoadDBFunc(1)

function! MyCCTreeLoadDBFunc(rebuild)
    if a:rebuild==1 || !filereadable("cctree.out")
        :CCTreeLoadDB cscope.out
        :CCTreeSaveXRefDB cctree.out
    else
        :CCTreeLoadXRefDBFromDisk cctree.out
    endif
endfunction

" tagbar
let g:tagbar_sort = 0
let g:tagbar_left = 0
nnoremap <silent> <F4> :TagbarToggle<CR>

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
let g:gist_detect_filetype = 1

" vim-easy-align
" Start interactive EasyAlign in visual mode (e.g. vip<Enter>)
vmap <Enter> <Plug>(EasyAlign)

" Start interactive EasyAlign for a motion/text object (e.g. gaip)
"

" vim-airline
let g:airline#extensions#whitespace#enabled = 0
" Keep tmux-continuum’s save command in status-right.
let g:airline#extensions#tmuxline#enabled = 0
let g:airline_theme = 'dark'
let g:airline_powerline_fonts = 1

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

" vimux
let g:VimuxHeight = "40%"
let g:VimuxOrientation = "h"

function! VimuxSlime()
    call VimuxSendText(@v)
    call VimuxSendKeys("Enter")
endfunction

" If text is selected, save it in the v buffer and send that buffer it to tmux
vmap <Leader>vs "vy :call VimuxSlime()<CR>

" Select current paragraph and send it to tmux
nmap <Leader>vs vip<Leader>vs<CR>

" Prompt for a command to run
map <Leader>vp :VimuxPromptCommand<CR>
map <Leader>vm :VimuxPromptCommand("make")<CR><CR>
map <Leader>vmc :VimuxPromptCommand("make clean")<CR><CR>
map <Leader>vma :VimuxPromptCommand("make ")<CR>

" Run last command executed by VimuxRunCommand
map <Leader>vl :VimuxRunLastCommand<CR>

" Inspect runner pane
map <Leader>vi :VimuxInspectRunner<CR>

" Close vim tmux runner opened by VimuxRunCommand
map <Leader>vq :VimuxCloseRunner<CR>

" Interrupt any command running in the runner pane
map <Leader>vx :VimuxInterruptRunner<CR>

" Zoom the runner pane (use <bind-key> z to restore runner pane)
map <Leader>vz :call VimuxZoomRunner()<CR>

" vim-table-mode
let g:table_mode_map_prefix = '<leader>mt'
let g:table_mode_corner_corner = '+'

" nerdcommenter
let g:NERDCustomDelimiters = {
            \ 'asm': { 'left': '/*', 'right': '*/' }
            \ }
let g:NERDSpaceDelims = 1

" promptline.vim
if !empty(globpath(&runtimepath, 'autoload/promptline/slices.vim'))
    let g:promptline_preset = {
            \'b' : [ promptline#slices#python_virtualenv(), '$USER' ],
            \'a' : [ promptline#slices#vcs_branch() ],
            \'c' : [ promptline#slices#cwd() ],
            \'options': {
            \'left_sections' : [ 'b', 'a', 'c' ],
            \'left_only_sections' : [ 'b', 'a', 'c' ]}}
endif

" tmuxline.vim
let g:tmuxline_preset = 'tmux'

" vim-snipmate
let g:snipMate = { 'snippet_version': 1,
            \ 'snippet_dirs': split(&runtimepath, ',') + [fnamemodify(resolve(expand('<sfile>:p')), ':h')] }

" asyncrun.vim
" automatically open quickfix window when AsyncRun command is executed
" set the quickfix window 6 lines height.
let g:asyncrun_open = 6
let g:asyncrun_status = 'stopped'
if !empty(globpath(&runtimepath, 'autoload/airline/section.vim'))
    let g:airline_section_error = airline#section#create_right(['%{g:asyncrun_status}'])
endif
noremap <leader>q :call asyncrun#quickfix_toggle(6)<cr>
