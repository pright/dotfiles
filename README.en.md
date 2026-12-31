# dotfiles

English · [简体中文](README.md)

Linux configuration for [Vim](vim/README.en.md), [tmux](tmux/README.md), Git and Bash. Clone into any directory. The example uses `~/dotfiles`.

```sh
git clone https://github.com/pright/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

The first Git install prompts for a default identity, then a personal override. If you use one identity, fill in only the first. Press Enter to skip either or both. A normal reinstall skips these prompts. Run `./install git` to add missing identities later.

```sh
./install --help                 # Show usage and examples
./install --list-modules         # Describe each module
./install --list-paths           # List all destinations (also --list)
./install --list-paths vim tmux  # Show destinations for selected modules
./install --dry-run              # Preview changes
./install -i                     # Select modules interactively, same as --menu
./install                        # Install git, vim, tmux, bin and shell
./install git bin shell          # Install selected modules
./install --migrate --no-plugins # Migrate an old layout and keep installed plugins
./install --check                # Check links, dependencies and plugins
```

The menu preselects the first five items. Move with ↑/↓ or `j` / `k`, toggle with Space, select all or clear with `a` and restore defaults with `d`. Press Enter to confirm or `q` / `Esc` to cancel. Use `./install -i --dry-run` to preview your selection.

The Bash installer creates symlinks and stops if a file or an unrelated link occupies a destination. The shell module backs up an existing `~/.bashrc` before changing it and loads the prompt, zoxide and PATH settings. It preserves startup commands added by other installers. Open a new terminal to pick up the changes.

## Routine updates

Run `git pull --ff-only` from the repository root. Existing scripts and settings update through symlinks, so you can usually skip reinstallation. Restart Vim, open a new Bash session or press `Ctrl-b R` in tmux to reload the relevant settings.

For new scripts, plugins or links, rerun the affected modules, for example `./install bin` or `./install vim tmux`. Run `./install --check` to check the installation. After a tmux upgrade, `./install tmux --check` compares the client version with the running server.

## Git and Gerrit

Both `./install git` and `./install bin` install `~/.local/bin/git-pub`. The Git module alone makes `git pub` work without a PATH change. Use `git clsm` to clone a repository with its submodules.

With `fetch.prune` enabled, Git removes stale references according to the remote's fetch refspec. For a repository with custom mappings, use `git config --local fetch.prune false` to opt out.

With `rerere.enabled` on by default, Git records conflict resolutions in each repository and tries to reuse them during merges and rebases. Review the result with `git diff` before staging it with `git add`. To opt out in the current repository, run `git config --local rerere.enabled false`.

- `~/.gitconfig-local` holds the default identity for this machine and can also hold private URL mappings.
- `~/.config/dotfiles/git-personal` optionally overrides the default for the installed dotfiles checkout, its linked worktrees and repositories under `~/personal/`.
- `./install git` generates `~/.config/dotfiles/git-paths` from the location of the checkout containing the installer. This file holds only path matching rules. Run `./install git` once when upgrading an older installation. Use `./install git --check` to detect stale rules.

Edit either file directly to change an identity. Run `git var GIT_AUTHOR_IDENT` inside a repository to verify the active identity. Git will not guess your identity. If you skip the default, you can set `user.name` and `user.email` with `git config --local` in repositories outside the personal scope.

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
- `update_compdb --bear` captures a real `make -B -j2` rebuild with Bear. Use `update_compdb -- ./build.sh` to capture a custom build. To refresh an existing database, run `update_compdb -f` or `update_compdb --bear -j4 -f`. The tool validates the new database before replacing the old file. See the [Vim guide](vim/README.en.md#prepare-a-compilation-database).
- Run `update_tags` at the project root. The default action (`-i`, `--index`) builds indexes with Python 3, Universal Ctags and optionally cscope. Add one relative directory per line to `.skipdirs`. Only ctags indexes paths containing spaces.
- `update_tags`, Vim project search and fzf follow symlinks by default, including links outside the project. Indexing deduplicates files by real path. Use `update_tags --no-follow` for one run or set `export DOTFILES_FOLLOW_SYMLINKS=0` before loading the configuration.
- Use `update_tags -n` to preview indexing, `update_tags -cn` to list files that would be removed, and `update_tags -c` to clean up. Cleanup considers only the six index files in the current directory and always skips symlinks and Git-tracked files.

```sh
./tests/tmux-bin    # Offline tmux installation and upgrade tests
./tests/smoke       # Requires tmux 3.2+, rg, Universal Ctags and cscope
./vim/tests/smoke
```
