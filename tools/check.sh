# Sourced by ./install --check. Keep optional features distinct from failures.
missing=0 warnings=0
ok() { printf '[OK]   %-16s %s\n' "$1" "${2-}"; }
warn() { printf '[WARN] %-16s %s\n' "$1" "$2"; (( ++warnings )); }
bad() { printf '[FAIL] %-16s %s\n' "$1" "$2" >&2; missing=1; }
need() {
    local cmd
    for cmd in "$@"; do
        command -v "$cmd" >/dev/null || bad "$cmd" 'command not found'
    done
}
optional() {
    if command -v "$1" >/dev/null; then ok "$1" "$(command -v "$1")"
    else warn "$1" "$2"; fi
}

if selected git || selected bin || selected tmux || selected vim; then
    if command -v git >/dev/null; then ok Git "$(command -v git) ($(git --version))"
    else bad Git 'command not found'; fi
fi
if selected vim; then
    if command -v vim >/dev/null; then
        features=$(LC_ALL=C vim --version)
        if [[ $features =~ IMproved\ ([0-9]+)\.([0-9]+) ]] &&
            (( BASH_REMATCH[1] > 8 || BASH_REMATCH[1] == 8 && BASH_REMATCH[2] >= 2 )); then
            ok Vim "$(command -v vim) (${BASH_REMATCH[1]}.${BASH_REMATCH[2]})"
        else
            bad Vim 'requires Vim 8.2 or newer'
        fi
        for name in python3 job channel timers cscope; do
            if [[ $features != *"+$name"* ]]; then warn Vim "missing +$name"; fi
        done
    else
        bad Vim 'command not found'
    fi
    if $plugins; then need curl tar gzip; fi
fi
if selected tmux; then
    need sed awk
    if ! selected tmux-bin; then need tmux; fi
    optional infocmp 'tmux-256color detection disabled'
    optional xsel 'X11 clipboard disabled; OSC 52 still works with compatible terminals'
fi
if selected tmux || selected shell; then
    if info=$(fzf --version 2>/dev/null) && [[ -n $info ]]; then
        ok 'fzf (PATH)' "$(command -v fzf) ($info)"
    else
        warn 'fzf (PATH)' 'missing or unusable, check PATH after installing the Vim module'
    fi
fi
if selected shell && ! selected zoxide; then
    optional zoxide 'install with ./install zoxide'
fi
if selected bin; then
    if command -v python3 >/dev/null; then ok Python "$(python3 --version | cut -d' ' -f2)"
    else bad Python 'python3 not found'; fi
    if info=$(ctags --version 2>/dev/null) && [[ $info == *"Universal Ctags"* ]]; then
        ok ctags "$(command -v ctags) (${info%%,*})"
    else bad ctags 'install Universal Ctags'; fi
    optional cscope 'cross-references disabled'
fi
if selected vim || selected bin || selected shell; then
    if command -v rg >/dev/null; then ok ripgrep "$(command -v rg)"
    elif command -v ag >/dev/null; then ok 'Search (ag)' "$(command -v ag)"
    else warn Search 'using fallback search; install with ./install rg'; fi
fi
if $with_tools; then
    need curl sha256sum
    if selected rg || selected delta || selected zoxide || selected tmux-bin; then need tar gzip; fi
    if selected clangd || selected ruff; then need unzip; fi
fi
(( missing == 0 )) || fail 'Install missing dependencies for these modules first.'

check_tmux_server() {
    local client version server
    client=$(command -v tmux || :)
    if selected tmux-bin; then
        if [[ ! $client -ef $HOME/.local/bin/tmux ]]; then
            warn 'tmux PATH' 'Put ~/.local/bin first on PATH to use the installed tmux.'
        fi
        client="$HOME/.local/bin/tmux"
    fi
    version=$("$client" -V)
    if ! selected tmux-bin; then ok tmux "$client ($version)"; fi

    # -N prevents startup. A stale socket and a missing socket are both normal.
    if server=$(LC_ALL=C timeout 3 "$client" -N display-message -p '#{version}' 2>&1); then
        if [[ $server == "${version#tmux }" ]]; then
            ok 'tmux server' "$server"
        else
            warn 'tmux server' "$server differs from client ${version#tmux }. Use a matching client to attach."
        fi
    else
        case "$server" in
            'no server running on '*|'error connecting to '*' (No such file or directory)') return 0 ;;
        esac
        warn 'tmux server' "Cannot query with $version (${server:-no response}). Check the client version."
    fi
}

check_installed() {
    local name report level detail
    if (( link_count )); then
        if (( ${#targets[@]} )); then bad Symlinks "${#targets[@]} missing of $link_count"
        else ok Symlinks "$link_count verified"; fi
    fi
    if (( ${#retired[@]} )); then bad Symlinks 'rerun the installer for the selected modules to retire old links'; fi
    if $search; then
        if [[ -f $rc ]]; then ok 'Search config' "$rc"; else bad 'Search config' "missing $rc"; fi
    fi
    if selected shell; then
        if $activate; then bad 'Bash hook' 'missing from ~/.bashrc'; else ok 'Bash hook' '~/.bashrc'; fi
    fi
    if selected vim && $plugins; then
        if [[ ! -s "$HOME/.vim/autoload/plug.vim" ]]; then
            bad 'Vim plugins' 'missing vim-plug'
        elif report=$(vim -Nu "$root/vim/vimrc" -i NONE -n -es --cmd 'let g:prosession_on_startup=0' \
                -S "$root/tools/check.vim" +qa); then
            ok 'Vim plugins' 'directories, :BLines and :AsyncRun verified'
            while IFS=$'\t' read -r level name detail; do
                case $level in
                    ok) ok "$name" "$detail" ;;
                    warn) warn "$name" "$detail" ;;
                esac
            done <<< "$report"
        else bad 'Vim plugins' 'check :PlugStatus'; fi
    fi
    if selected tmux || selected tmux-bin; then check_tmux_server; fi
    if selected tmux && $plugins; then
        local absent=()
        while read -r name; do
            [[ -d "$HOME/.tmux/plugins/$name" ]] || absent+=("$name")
        done < <(sed -n "s|^set -g @plugin '.*/\([^']*\)'|\1|p" "$root/tmux/tmux.conf")
        if (( ${#absent[@]} )); then bad 'tmux plugins' "missing ${absent[*]}"
        else ok 'tmux plugins' 'plugin directories found'; fi
    fi
    (( missing == 0 )) || fail 'Run ./install for the missing modules.'
}
