# Sourced by ./install. Validate both files before prompting or changing any links.
declare -A missing_identity=()

valid_name() { [[ $1 =~ [^[:space:]] && $1 != *[[:cntrl:]\<\>]* ]]; }
valid_email() { [[ $1 =~ ^[^[:space:][:cntrl:]@\<\>]+@[^[:space:][:cntrl:]@\<\>]+$ ]]; }

check_identity() {
    local label=$1 file=$2 name email
    if [[ $mode == list ]]; then
        echo "[optional] $file ($label Git identity)"
        return
    fi
    command -v git >/dev/null || fail 'Git is required.'
    # Leave independently managed host settings alone.
    if [[ $label == Default && -L $file ]]; then return; fi
    if [[ -L $file || ( -e $file && ! -f $file ) ]]; then fail "Unmanaged path: $file"; fi
    if [[ -f $file ]]; then
        git config --file "$file" --list >/dev/null || fail "Cannot read $file"
        if git config --file "$file" --get-regexp '^user\.(name|email)$' >/dev/null; then
            name=$(git config --file "$file" user.name || :)
            email=$(git config --file "$file" user.email || :)
            if ! valid_name "$name" || ! valid_email "$email"; then
                fail "Set both user.name and user.email in $file or remove both to skip."
            fi
            return
        fi
    fi
    if $prompt_git; then
        missing_identity[$label]=$file
        if [[ $mode == preview ]]; then echo "Offer to set $label Git identity in $file"; fi
    fi
}

prompt_identity() (
    local label=$1 file=$2 name email tmp
    if [[ -t 0 ]]; then
        if [[ $label == Default ]]; then
            echo 'Default Git identity (Enter to skip)' >&2
        else
            echo "Personal Git identity for ~/dotfiles and ~/personal (Enter to skip)" >&2
        fi
    fi
    while :; do
        read -r -p '  Name: ' name || return 0
        [[ -n $name ]] || return 0
        valid_name "$name" && break
        echo 'Enter a name without angle brackets.' >&2
    done
    while :; do
        read -r -p '  Email: ' email ||
            fail "Missing $label Git email. Run ./install git to try again."
        [[ -n $email ]] || return 0
        valid_email "$email" && break
        echo 'Enter an email address such as name@example.org.' >&2
    done
    mkdir -p "$(dirname -- "$file")"
    tmp=$(mktemp "$file.XXXXXX")
    trap 'unlink "$tmp"' EXIT
    git config --file "$tmp" user.name "$name"
    git config --file "$tmp" user.email "$email"
    if [[ -f $file && ! -L $file ]]; then
        # Preserve host-specific mappings, comments and permissions.
        if git config --file "$file" --get-regexp '^user\.(name|email)$' >/dev/null; then
            fail "Identity changed during installation: $file"
        fi
        { printf '\n'; cat "$tmp"; } >> "$file"
    else
        ln -T -- "$tmp" "$file"
    fi
)
