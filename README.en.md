# dotfiles

English · [简体中文](README.md)

Linux configuration for [Vim](vim/README.md) (in Chinese), [tmux](tmux/README.md), Git and Bash. The recommended checkout location is `~/dotfiles`.

```sh
git clone https://github.com/pright/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

Before installing the Git module, set your own name and email in the `[user]` section of [gitconfig](git/gitconfig).

```sh
./install --list                 # List destinations for all or selected modules
./install --dry-run              # Preview changes
./install                        # Install git, vim, tmux, bin and shell
./install git bin shell          # Install selected modules
./install --migrate --no-plugins # Migrate an old layout and keep installed plugins
./install --check                # Check links, dependencies and plugins
```

The Bash installer creates symlinks and stops if a file or an unrelated link occupies a destination. The shell module backs up an existing `~/.bashrc` before changing it and loads the prompt, zoxide and PATH settings. It preserves startup commands added by other installers. Open a new terminal to pick up the changes.

## Git and Gerrit

Both `./install git` and `./install bin` install `~/.local/bin/git-pub`. The Git module alone makes `git pub` work without a PATH change. Use `git clsm` to clone a repository with its submodules.

With `fetch.prune` enabled, Git removes stale references according to the remote's fetch refspec. For a repository with custom mappings, use `git config --local fetch.prune false` to opt out. If you rebase often, try `git config --local rerere.enabled true` to reuse recorded conflict resolutions.

The `[user]` section in [gitconfig](git/gitconfig) sets your personal identity. On a work machine, set `[user]` in `~/.gitconfig-local` to make your work identity the default. This file can also hold private URL mappings.

Repositories under `~/dotfiles/` and `~/personal/` always use the personal identity. The same applies to the legacy paths under `~/config/{gitconfig,tmuxconf,utils,vimrc}/`. After changing your personal identity, run `./install git` and verify it inside a repository with `git var GIT_AUTHOR_IDENT`.

If the installer finds delta, it enables side-by-side diffs and navigation with `n` and `N`. After removing delta, run `./install git` to restore the default pager.

```sh
git pub --show         # Preview the Gerrit destination offline
git pub                # Push to refs/for/<upstream-branch> on origin
git pub review         # Use the review remote with the same target branch
```

## Dependencies on a new machine

| Feature | Requirements |
| --- | --- |
| Basic installation | Bash, GNU command-line utilities, Git, curl, tar and gzip |
| Editor and terminal | Vim 8.2+ and tmux 3.2+. Jedi requires Vim with +python3 |
| Source indexing | Python 3, Universal Ctags and cscope for cross-references. On Ubuntu run `sudo apt install universal-ctags cscope` |
| Terminal clipboard | A local terminal with OSC 52 support or xsel for the X11 fallback |
| C/C++ development | Project-specific compilers, standard library headers and build tools. To capture a real build on Ubuntu, install Bear with `sudo apt install bear` |

The Vim module installs vim-plug, plugins and the fzf binary. Run `~/.fzf/install` for Bash key bindings and completion. The tmux module installs TPM and plugins. If you install tmux alone, install fzf separately for the menu.

`./install --check` checks the fzf on PATH and the one selected by Vim separately. It reads the minimum version required by the installed fzf.vim and checks that Vim's clangd reports its version without starting an index. `[WARN]` indicates an unavailable optional feature. `[FAIL]` indicates a failed check.

## Optional tools

```sh
./install rg              # Install ripgrep
./install delta           # Install the Git diff viewer
./install tmux-bin        # Install a user-local tmux alongside the system version
./install zoxide          # Install directory navigation
./install tools           # Install rg, delta, zoxide, clangd and Ruff
./install tools --check
./install tools --upgrade # Upgrade to the versions pinned in this repository
```

The installer reuses existing commands unless you explicitly request `tmux-bin`. Downloads go under `~/.local/opt` with symlinks in `~/.local/bin`. Upgrades switch only links managed by this repository and keep earlier versions. Downloads require curl, sha256sum and tar or unzip. The [pinned builds](tools/install) support Linux x86_64. rg, delta, zoxide and tmux also support ARM64. Search prefers rg and falls back to ag with the same [ignore rules](shell/agignore).

In Bash, use `z keyword` to jump to a directory or `zi` to choose one with fzf. History stays on each machine. When switching from autojump, zoxide 0.11 can import paths with `zoxide import autojump`.

## Project tools

- Run `update_compdb` at the source root. The default action (`-g`, `--generate`) reuses an existing compilation database or creates one from Linux kernel builds, configured CMake projects or Makefile dry runs. Use `--build-dir` for a separate build directory. The read-only `--check` verifies format and location only. It cannot tell whether all sources are covered.
- `update_compdb --bear` captures a real `make -B -j2` rebuild with Bear. Use `update_compdb -- ./build.sh` to capture a custom build. To refresh an existing database, run `update_compdb -f` or `update_compdb --bear -j4 -f`. The tool validates the new database before replacing the old file. See the [Vim guide](vim/README.md#准备编译数据库) (in Chinese).
- Run `update_tags` at the project root. The default action (`-i`, `--index`) builds indexes with Python 3, Universal Ctags and optionally cscope. Add one relative directory per line to `.skipdirs`. Only ctags indexes paths containing spaces.
- `update_tags`, Vim project search and fzf follow symlinks by default, including links outside the project. Indexing deduplicates files by real path. Use `update_tags --no-follow` for one run or set `export DOTFILES_FOLLOW_SYMLINKS=0` before loading the configuration.
- Use `update_tags -n` to preview indexing, `update_tags -cn` to list files that would be removed, and `update_tags -c` to clean up. Cleanup considers only the six index files in the current directory and always skips symlinks and Git-tracked files.

```sh
./tests/tmux-bin    # Offline tmux installation and upgrade tests
./tests/smoke       # Requires tmux 3.2+, rg, Universal Ctags and cscope
./vim/tests/smoke
```
