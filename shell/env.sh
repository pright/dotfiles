# Also works when sourced directly by a non-interactive shell.
for _dotfiles_dir in "$HOME/.fzf/bin" "$HOME/.local/bin"; do
    case ":${PATH-}:" in
        *:"$_dotfiles_dir":*) ;;
        *) if [ -d "$_dotfiles_dir" ]; then PATH="$_dotfiles_dir${PATH:+:$PATH}"; fi ;;
    esac
done
unset _dotfiles_dir
export PATH

_dotfiles_follow=' --follow'
if [ "${DOTFILES_FOLLOW_SYMLINKS-}" = 0 ]; then _dotfiles_follow=; fi
if command -v rg >/dev/null 2>&1; then
    export RIPGREP_CONFIG_PATH="${RIPGREP_CONFIG_PATH-$HOME/.config/dotfiles/rg.conf}"
    export FZF_DEFAULT_COMMAND="${FZF_DEFAULT_COMMAND-rg$_dotfiles_follow --files}"
elif command -v ag >/dev/null 2>&1; then
    export FZF_DEFAULT_COMMAND="${FZF_DEFAULT_COMMAND-ag$_dotfiles_follow -g .}"
fi
unset _dotfiles_follow
if [ -n "${FZF_DEFAULT_COMMAND-}" ]; then
    export FZF_CTRL_T_COMMAND="${FZF_CTRL_T_COMMAND-$FZF_DEFAULT_COMMAND}"
fi
