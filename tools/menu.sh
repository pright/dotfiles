# Shared by --list-modules and the interactive menu.
declare -A descriptions=(
    [git]='Git identity, aliases and ignore rules'
    [vim]='Vim settings, plugins and snippets'
    [tmux]='tmux settings, plugins and status line'
    [bin]='Project indexing and Git scripts'
    [shell]='Bash prompt, environment and PATH'
    [rg]='Fast text search with ripgrep'
    [clangd]='C and C++ language server'
    [ruff]='Python linter and formatter'
    [zoxide]='Jump to frequently used directories'
    [delta]='Side-by-side Git diffs'
    [tmux-bin]='Standalone tmux executable'
)

list_modules() {
    local i name
    echo 'Default modules'
    for i in "${!module_names[@]}"; do
        if (( i == ${#defaults[@]} )); then printf '\nOptional tools\n'; fi
        name=${module_names[i]}
        printf '  %-10s %s\n' "$name" "${descriptions[$name]}"
    done
    printf '\nUse "tools" for %s. Select tmux-bin separately.\n' "${tools[*]}"
}

menu_draw() {
    local i name mark pointer style heading width action=$mode
    local accent=$'\e[1;36m' reset=$'\e[0m' focus=$'\e[7m' green=$'\e[32m'
    local frame=$'\e[H' line
    if [[ -n ${NO_COLOR-} ]]; then accent= reset= focus= green=; fi
    if (( resize )); then
        read -r rows cols < <(stty size 2>/dev/null) || rows=0
        if (( rows == 0 || cols == 0 )); then rows=24 cols=80; fi
        resize=0
    fi
    local visible=$((rows - 8))
    (( visible > 0 )) || visible=1
    if (( first + visible > total )); then first=$((total > visible ? total - visible : 0)); fi
    (( cursor >= first )) || first=$cursor
    (( cursor < first + visible )) || first=$((cursor - visible + 1))
    width=$((cols > 19 ? cols - 19 : 0))
    printf -v line '  %sDotfiles%s   %d of %d selected\e[K\n' "$accent" "$reset" "${#modules[@]}" "$total"
    frame+=$line
    for ((i=first; i<total && i<first+visible; i++)); do
        if (( i == first || i == ${#defaults[@]} )); then
            heading='Configuration'
            if (( i >= ${#defaults[@]} )); then heading='Optional tools'; fi
            frame+=$'\e[K\n'"  $accent$heading$reset"$'\e[K\n'
        fi
        name=${module_names[i]}
        mark=' ' pointer=' ' style=
        if [[ ${modules[$name]-} ]]; then mark=x style=$green; fi
        if (( i == cursor )); then pointer='>' style=$focus; fi
        printf -v line '  %s%s [%s] %-9s %.*s%s\e[K\n' "$style" "$pointer" "$mark" "$name" \
            "$width" "${descriptions[$name]}" "$reset"
        frame+=$line
    done
    if (( ${#modules[@]} == 0 )); then action=cancel; fi
    if (( cols < 56 )); then
        frame+=$'  ↑/↓ j/k Move  Space Toggle\e[K\n  a All/none    d Defaults\e[K\n'
    else
        frame+=$'\e[K\n  ↑/↓ j/k Move   Space Toggle   a All/none   d Defaults\e[K\n'
    fi
    printf '%s  %sEnter %s%s   q/Esc Cancel\e[J' \
        "$frame" "$accent" "${action^}" "$reset"
}

menu_close() {
    printf '\e[0m\e[?25h\e[?1049l' >&2
}

choose_modules() {
    [[ -t 0 && -t 2 ]] || fail 'Interactive selection requires a terminal. Pass module names instead.'
    local total=${#module_names[@]} cursor=0 first=0 resize=1 rows cols name key next
    for name in "${defaults[@]}"; do modules[$name]=1; done
    trap menu_close EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM HUP
    trap 'resize=1' WINCH
    printf '\e[?1049h\e[?25l'
    while :; do
        menu_draw
        IFS= read -rsn1 key || exit 0
        if [[ $key == $'\e' ]]; then
            # Distinguish a single Escape from normal and application cursor keys.
            IFS= read -rsn1 -t 0.15 next || exit 0
            [[ $next == '[' || $next == O ]] || continue
            IFS= read -rsn1 -t 0.15 next || continue
            case $next in A) key=k ;; B) key=j ;; *) continue ;; esac
        fi
        case $key in
            j) cursor=$(( (cursor + 1) % total )) ;;
            k) cursor=$(( (cursor + total - 1) % total )) ;;
            ' ')
                name=${module_names[cursor]}
                if [[ ${modules[$name]-} ]]; then unset 'modules[$name]'; else modules[$name]=1; fi ;;
            a)
                if (( ${#modules[@]} == total )); then modules=()
                else for name in "${module_names[@]}"; do modules[$name]=1; done; fi ;;
            d)
                modules=()
                for name in "${defaults[@]}"; do modules[$name]=1; done ;;
            ''|$'\r') (( ${#modules[@]} )) || exit 0; break ;;
            q) exit 0 ;;
        esac
    done
    menu_close
    trap - EXIT INT TERM HUP WINCH
}
