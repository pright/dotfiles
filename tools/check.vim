" Loaded by ./install --check after Vim has sourced its startup plugins.
if !empty(filter(values(copy(g:plugs)), '!isdirectory(v:val.dir)'))
            \ || exists(':BLines') != 2 || exists(':AsyncRun') != 2
    cquit
endif

function! s:Report(level, name, detail) abort
    call writefile([join([a:level, a:name, a:detail], "\t")], '/dev/stdout', 'a')
endfunction

function! s:Version(name, path) abort
    let l:output = systemlist(shellescape(a:path) . ' --version 2>&1')
    if v:shell_error || empty(l:output)
        call s:Report('warn', a:name, a:path . ' --version failed')
    else
        call s:Report('ok', a:name, a:path . ' (' . substitute(l:output[0], ' (.*$', '', '') . ')')
    endif
endfunction

" With no executable even fzf#exec(..., 1) may prompt for a download.
if !executable('fzf') && !executable(expand('~/.fzf/bin/fzf'))
    call s:Report('warn', 'Vim fzf', 'missing executable, run ~/.fzf/install --bin')
else
    try
        let s:file = g:plugs['fzf.vim'].dir . '/autoload/fzf/vim.vim'
        let s:lines = filter(readfile(s:file), 'v:val =~# "^\\s*let s:min_version\\s*="')
        let s:min = matchstr(get(s:lines, 0, ''), '\d\+\.\d\+\%(\.\d\+\)\?')
        if empty(s:min)
            call s:Report('warn', 'Vim fzf', 'unknown fzf.vim minimum, checking fzf core only')
        endif
        let s:bin = fzf#exec(empty(s:min) ? '0.0.0' : s:min, 1)
        call s:Version('Vim fzf', exepath(s:bin))
    catch
        call s:Report('warn', 'Vim fzf', v:exception)
    endtry
endif

" Resolve the actual command, including local overrides and clangd-N.
if exists(':LspStatus') == 2
    doautocmd <nomodeline> User lsp_setup
    let s:info = lsp#get_server_info('clangd')
    call s:Version('Vim clangd', s:info.cmd(s:info)[0])
else
    call s:Report('warn', 'Vim clangd', 'disabled or unavailable, using OmniCppComplete')
endif
