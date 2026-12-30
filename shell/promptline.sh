# Bash prompt. Expand data through variables only after Bash decodes PS1 escapes.
__promptline() {
    local status=$? cwd=$PWD prefix=/ tail='' depth=0
    if [[ $cwd == "$HOME" || $cwd == "$HOME/"* ]]; then
        prefix='~'
        cwd=${cwd#"$HOME"}
    fi
    while [[ $cwd == */* && $cwd != / ]]; do
        tail="  ${cwd##*/}$tail"
        cwd=${cwd%/*}
        if (( ++depth == 3 )); then
            prefix='⋯'
            break
        fi
    done
    __promptline_dir=$prefix$tail

    PS1='\[\e[38;5;255;48;5;238m\] '
    if [[ -n ${VIRTUAL_ENV-} ]]; then
        PS1+='${VIRTUAL_ENV##*/}  '
    fi
    PS1+='\u \[\e[38;5;238m\]'
    if command -v git >/dev/null && __promptline_branch=$(
        { git symbolic-ref --quiet --short HEAD || git rev-parse --short HEAD; } 2>/dev/null
    ); then
        PS1+='\[\e[48;5;190m\]\[\e[38;5;17m\]  ${__promptline_branch} \[\e[38;5;190m\]'
    fi
    PS1+='\[\e[48;5;234m\]\[\e[38;5;85m\] ${__promptline_dir} \[\e[38;5;234;49m\]\[\e[0m\] '
    return "$status"
}

# Assignment updates only element zero if PROMPT_COMMAND is an array.
if [[ ${PROMPT_COMMAND-} != *__promptline* ]]; then
    PROMPT_COMMAND=$'__promptline\n'"${PROMPT_COMMAND-}"
fi
