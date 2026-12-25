set nocompatible
let mapleader = " "
let s:config = fnamemodify(resolve(expand('<sfile>:p')), ':h') . '/config/'

execute 'source' fnameescape(s:config . 'options.vim')
if filereadable(expand('~/.vimrc.local'))
    source ~/.vimrc.local
endif

if !empty(globpath(&runtimepath, 'autoload/plug.vim'))
    for s:module in ['plugins', 'appearance', 'mappings', 'programming', 'search', 'tmux']
        execute 'source' fnameescape(s:config . s:module . '.vim')
    endfor
endif
