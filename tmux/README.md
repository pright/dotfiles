# tmux

## Install

Requires tmux 3.2+, Git and Bash. Optional: `fzf` for the menu, `xsel` for X11.

```sh
./install tmux                # configure the tmux on PATH
./install tmux-bin tmux       # install the pinned binary and configure tmux
./install tmux-bin --check
./install tmux-bin --upgrade
```

Only `tmux-bin` installs the [official Linux build](https://github.com/tmux/tmux-builds)
for x86_64 or ARM64. Put `~/.local/bin` first on PATH and run `hash -r` in Bash.
Run `./install tmux --check` to compare the client on PATH with the running
server. Existing sessions keep their server version after an upgrade. If
attach fails, try the matching client, such as `/usr/bin/tmux attach` for a
server started with the system binary. Finish your sessions before restarting.

The configuration assumes terminals reporting `xterm-256color` support RGB,
even when SSH omits `COLORTERM`. Detach and reattach after reloading to pick
up the new terminal features.

With OSC 52 enabled in the SSH terminal, copying in tmux also sets the local clipboard.
On supported tmux versions, visible panes can pass escape sequences directly to
the terminal, including OSC 52 from apps that copy on selection. To disable
passthrough in a pane, use `Ctrl-b :` followed by `set -p allow-passthrough off`.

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
| `/` | Search backwards |
| `[` | Enter copy mode |
| `]` / `=` | Paste / choose buffer |
| `Ctrl-y` / `Ctrl-p` | Copy latest buffer to X11 / paste from X11 |
| `Ctrl-s` / `Ctrl-r` | Save / restore sessions |
| `R` | Reload config |

In copy mode, `/` searches forward and `?` searches backward. Use `n` and `N` to repeat or reverse the search.
All three prompts use plain text on tmux 3.2 and 3.3, and regular expressions on 3.4 and later.
`v` select, `Ctrl-v` rectangle, `y` or Enter copy.
