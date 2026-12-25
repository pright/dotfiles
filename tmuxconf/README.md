# tmuxconf

## Install

Requires tmux 3.2+, Git and Bash. Optional: `fzf` for the menu, `xsel` for X11.

```sh
git clone https://github.com/pright/tmuxconf.git
cd tmuxconf
./install
```

## Keys

Prefix: `Ctrl-b`

| Key | Action |
| --- | --- |
| `h j k l` / `H J K L` | Select / resize pane |
| `b` / `Tab` | Previous window / session |
| `.` / `q` | Move window to a free index / show pane numbers |
| `-` / `\|` | Split below / right |
| `c` | New window |
| `g` | Floating shell in the current directory (`Ctrl-d` to close) |
| `F` | Open tmux-fzf |
| `/` | Search backwards (plain text) |
| `[` | Enter copy mode |
| `]` / `=` | Paste / choose buffer |
| `Ctrl-y` / `Ctrl-p` | Copy latest buffer to X11 / paste from X11 |
| `Ctrl-s` / `Ctrl-r` | Save / restore sessions |
| `R` | Reload config |

Copy mode: `/` / `?` search forward / backward (plain text), `n` / `N` next / previous match.
`v` select, `Ctrl-v` rectangle, `y` or Enter copy.
