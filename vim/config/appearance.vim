" Color
if $TERM !=# 'linux'
    if !has("gui_running")
        if &t_Co < 256 && $TERM =~# '256color'
            set t_Co=256
        endif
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

" Keep the matching word visible on the selected quickfix row.
if synIDtrans(hlID('QuickFixLine')) == synIDtrans(hlID('Search'))
    highlight! link QuickFixLine CursorLine
endif

" vim-airline
let g:airline#extensions#whitespace#enabled = 0
" Keep tmux-continuum’s save command in status-right.
let g:airline#extensions#tmuxline#enabled = 0
let g:airline_theme = 'dark'
let g:airline_powerline_fonts = get(g:, 'airline_powerline_fonts', 1)

let g:asyncrun_open = 6
let g:asyncrun_status = 'stopped'
if !empty(globpath(&runtimepath, 'autoload/airline/section.vim'))
    let g:airline_section_error = airline#section#create_right(['%{g:asyncrun_status}'])
endif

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
