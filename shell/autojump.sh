# Prefer the initialization script shipped with the selected executable.
autojump_init_file() {
    local cmd dir file
    cmd=$(type -P autojump) || return 1
    dir=$(dirname -- "$(readlink -f -- "$cmd")")
    for file in "$dir/autojump.bash" "$dir/../share/autojump/autojump.bash" \
                /usr/share/autojump/autojump.bash /etc/profile.d/autojump.bash; do
        if [[ -r $file ]]; then
            readlink -f -- "$file"
            return 0
        fi
    done
    return 1
}
