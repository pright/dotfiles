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

    " A newer C-only GCC can hide the installed C++ headers. Only adjust
    " standalone files with our bundled clangd, never a project's build flags.
    function! s:FallbackFlags() abort
        if s:clangd ==# expand('~/.local/bin/clangd')
                    \ && resolve(s:clangd) =~# '/opt/clangd-[^/]*/bin/clangd$'
                    \ && executable('/usr/bin/g++')
            let l:lib = trim(system('/usr/bin/g++ -print-libgcc-file-name'))
            if !v:shell_error && filereadable(l:lib)
                return ['--gcc-install-dir=' . fnamemodify(l:lib, ':h')]
            endif
        endif
        return []
    endfunction

    function! s:ConfigureCpp() abort
        if index(['c', 'cpp'], &filetype) < 0
            return
        endif
        setlocal omnifunc=lsp#complete
        nmap <buffer> gd <Plug>(lsp-definition)
        nmap <buffer> gD <Plug>(lsp-declaration)
        nmap <buffer> gr <Plug>(lsp-references)
        nmap <buffer> K <Plug>(lsp-hover)
        nmap <buffer> <leader>lc <Plug>(lsp-call-hierarchy-incoming)
        nmap <buffer> <leader>lC <Plug>(lsp-call-hierarchy-outgoing)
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
                    \ 'workspace_config': {},
                    \ 'initialization_options': {'fallbackFlags': s:FallbackFlags()},
                    \ 'allowlist': ['c', 'cpp']})
        autocmd User lsp_buffer_enabled call s:ConfigureCpp()
    augroup END
endif
