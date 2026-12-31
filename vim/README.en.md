# Vim configuration

English · [简体中文](README.md)

This configuration targets Vim 8.2 or later in a Linux terminal. It uses vim-plug, ctags and cscope. You can enable clangd for C/C++ on each machine. Python uses Jedi with optional linting from Ruff.

## Install and update

Run these commands from the dotfiles repository root. You need Bash, Vim, Git and curl.

```sh
./install vim
./vim/tests/smoke
```

The installer links `~/.vimrc` and `~/.agignore` to this checkout, downloads vim-plug if needed and waits for `:PlugInstall` to finish. It stops if a destination contains a regular file or a link to another location, leaving that file or link intact. You can run the installer repeatedly without sudo. To set up Bash and install missing copies of clangd and Ruff, run `./install shell clangd ruff` from the repository root.

Before updating, save the current plugin versions with `:PlugSnapshot ~/vim-plugins.vim`. To restore them, run `:source ~/vim-plugins.vim`. The snapshot excludes uncommitted changes and external tools.

On an existing installation, you can also run `:PlugInstall` in Vim. Restart Vim and check `:PlugStatus`. Plugins live in `~/.vim/plugged/<repository-name>` by default, with fzf in `~/.fzf`. Before confirming `:PlugClean`, check the listed directories for local changes you want to keep.

`vimrc` resolves its symlink to find `config/`. Keep `config/` and `snippets/` alongside it when moving the checkout. Basic editing options still load if vim-plug is missing.

## Local settings

Create `~/.vimrc.local` for machine-specific settings. Vim loads it after the basic options and before plugin declarations. The first three lines show the defaults. Uncomment the other lines as needed.

```vim
let g:enable_lsp = 1
let g:clangd_threads = 2
let g:clangd_background_index = 1
" let $DOTFILES_FOLLOW_SYMLINKS = '0'
" let g:clangd_path = '/opt/llvm/bin/clangd'
" let g:airline_powerline_fonts = 0
```

- For C/C++, Vim uses the configured executable first. If you leave the path unset, it looks for clangd on PATH, then the highest available version of clangd-N. At startup, Vim selects OmniCppComplete and echofunc if the configured path is invalid, vim-lsp or asynchronous Vim features are missing, clangd is unavailable, or you set `g:enable_lsp = 0`. vim-plug manages both sets of plugins.
- With clangd, press `Ctrl-X Ctrl-O` in insert mode for asynchronous completion. Error markers appear after you leave insert mode. Saving a file runs no automatic formatting or editing hooks.
- Background indexing is enabled by default. See the large project settings below to turn it off.
- Python completion requires Vim with Python 3 support. With Ruff on PATH, `Space ll` checks the current buffer, including unsaved edits.
- Rust uses Vim's built-in syntax highlighting and indentation. `:RustPlay` requires the additional webapi-vim plugin and is unavailable by default.
- To share a Gist occasionally, you can run `gh gist create` in a terminal.
- vimcdoc provides Chinese help. SnipMate loads upstream snippets first, followed by this repository's overrides. C/C++ snippets put opening braces at the end of the line for functions, control statements and type definitions, as in `if (ready) {` and `} else {`. Existing code keeps its formatting.
- Vim stores backups, swap files and undo history in `~/.vim/backup/`, `~/.vim/swap/` and `~/.vim/undo/`, respectively. Persistent undo retains your editing history. For files larger than 5 MiB, syntax highlighting covers the first 300 columns of each line.

## C/C++ projects

### Prepare a compilation database

Install `update_compdb` with `./install bin` from the dotfiles repository root. Then run it from the **root of your source tree**. It requires Python 3. Start with `--check` when inspecting an unfamiliar project. Normal operation may read Makefiles, run CMake configuration or execute kernel scripts.

```sh
update_compdb --check           # Check format and standard locations without writing
update_compdb                   # Default -g / --generate, reuse or create a database
update_compdb -f                # Regenerate and replace the database after validation
update_compdb --build-dir out   # Use an existing build directory, including kernel O= builds
update_compdb --bear            # Capture a real make -B -j2 build with Bear
update_compdb --bear -j4 -f     # Rebuild with four jobs and update the database
update_compdb --bear -v         # Show commands run by Make
update_compdb -- ./build.sh     # Capture a custom build with Bear
```

By default the tool looks for `compile_commands.json` in the source root and `build/`. If the database lives in the build directory, normal operation creates a relative symlink in the source root. `--check` verifies format and location. Check separately that the flags are current and the database covers the files you need. If `.clangd` specifies a different location, use the `clangd --check` log to see which database clangd reads.

After changing compiler flags or build targets, use `-f` (`--force`) to regenerate the database. For Make previews, kernel scripts and Bear, the tool writes to a temporary directory, validates the result and atomically replaces the old file without creating a backup. A failed build, empty result or invalid format leaves the old database intact. You cannot combine `-f` with `--check`.

If the database in the source root is a symlink or the existing database lives in a separate build directory, specify the destination explicitly with a command such as `update_compdb --build-dir out -f`. The tool preserves the root symlink to that database. It refuses to replace symlinks themselves, hard-linked files or existing databases managed by CMake. Use the project's build system to update a CMake database.

- **CMake** uses the existing `CMakeCache.txt`. If the database is missing, the tool reconfigures with export enabled without building any targets. For a new project, configure the appropriate toolchain first, for example with `cmake -S . -B build -DCMAKE_EXPORT_COMPILE_COMMANDS=ON`.
- **Linux kernel** builds use the project's `scripts/clang-tools/gen_compile_commands.py` to read existing `.o.cmd` files. For a separate output directory, pass the same path to `--build-dir`. The database covers only the modules you have built.
- **Plain Makefiles** use `make -Bn` in the project root or the directory specified by `--build-dir`. The tool extracts compile commands for the default target, including up-to-date targets. It handles direct calls to GCC, Clang and common cross-compilers, recording each source file separately even when a command lists several. It includes `.s` and `.S` assembly files and skips preprocessing, linking, `size` and `objcopy`. Bear is optional. Use this method only in trusted projects. GNU Make can still execute `$(shell ...)`, recursive make calls and commands beginning with `+` during a preview.
- **Full builds with Bear** help when a preview misses recursive builds or response files. Use `--bear` to force GNU Make to rebuild the default target. By default, `make -s` hides command echoes and keeps compiler warnings and errors visible. Add `-v` or `--verbose` to see the commands. With `--build-dir out`, Make runs in `out`. If a database already exists, add `-f` to start the build.
- **Custom builds with Bear** run the command after `--` unchanged in the current directory. The script's own `-j` and `-v` options apply only to `--bear`. In `update_compdb -- make -j4`, Make handles `-j4`. Bear records only files compiled during that run, so an up-to-date build may produce no entries. A failed build or empty capture leaves the database untouched.
- **Source-only projects** can use a hand-written `compile_flags.txt` in the project root with one flag per line, such as `-Iinclude` and `-DMY_FEATURE=1`. The tool recognizes an existing nonempty flags file and avoids guessing compiler options. A flags file cannot list all translation units, so cross-file definitions and references may be incomplete.

For read-only projects, you can point `CompileFlags.CompilationDatabase` to the actual location in the project configuration. By default, this setup lets clangd query only cc, c++, gcc and g++ under `/usr/bin/`. For cross-compilation, verify the toolchain and trusted compiler paths.

### Linux kernel and large projects

clangd indexes in the background with two worker threads by default. The first pass can increase CPU, memory and disk usage. For `gd` to find a definition in a file you have never opened, the database must include the implementation file and the first indexing pass must finish. If you land on a header declaration, try again after indexing.

On a shared server with limited resources, add `let g:clangd_background_index = 0` to `~/.vimrc.local` and restart Vim. Queries involving unopened files may then return incomplete results. Use `Ctrl-]` for definitions or cscope for references and call relationships.

### Troubleshooting

1. Run `:echo &filetype` and `:verbose setlocal omnifunc?` in Vim. For C/C++, `lsp#complete` indicates that clangd is connected. `omni#cpp#complete#Main` indicates traditional completion.
2. Check `:PlugStatus`, `:echo exepath('clangd')` and versioned commands such as `:echo exepath('clangd-14')`. Run `:LspStatus` when LSP is enabled. If the executable exists but fails to start, check its shared libraries and version, or disable LSP in your local settings and restart Vim.
3. If standard headers are missing, test the compile flags with the actual clangd executable. Adjust the paths for your project.

```sh
clangd --check=src/main.cpp \
  --query-driver=/usr/bin/c++,/usr/bin/cc,/usr/bin/g++,/usr/bin/gcc
```

You can use ctags and cscope alongside clangd. Start Vim in the project root so cscope can read `cscope.out` from the current directory or use `$CSCOPE_DB`. Vim looks for tags files up the directory tree from both the current file and the working directory. To use `update_tags`, run `./install bin shell` from the dotfiles repository root and open a new terminal.

### Index updates and symlinks

`Space u` (`:UpdateTags`) builds indexes asynchronously. `Space U` (`:UpdateTagsSync`) waits for the build to finish. On success, Vim connects to the cscope database or refreshes the existing connection.

```sh
update_tags      # Default -i / --index, build indexes
update_tags -n   # Preview file counts for ctags and cscope
update_tags -cn  # Preview cleanup, equivalent to --clean --dry-run
update_tags -c   # Remove indexes from the current directory
```

`--follow` and `--no-follow` apply only to indexing and index previews. Cleanup stays in the current directory and always skips symlinks and Git-tracked files.

By default, indexing and search follow file and directory symlinks, including SDKs outside the project. Indexing deduplicates files by real path. Search results may show several paths to the same file. Broken links and loops trigger warnings and `update_tags` skips them. If scanning fails, the old indexes remain intact. Consider disabling symlink traversal for large projects or unfamiliar directories.

```sh
update_tags --no-follow                # Only this indexing run
DOTFILES_FOLLOW_SYMLINKS=0 vim main.c  # Indexing, project search and file lists in this Vim session
```

To disable traversal in all Vim sessions, set `let $DOTFILES_FOLLOW_SYMLINKS = '0'` in `~/.vimrc.local`. To extend this to `update_tags` and the default fzf commands in the terminal, set `export DOTFILES_FOLLOW_SYMLINKS=0` before loading the shell configuration. Use `update_tags --follow` to enable traversal for a single run. Direct calls to `rg` and `ag` behave as usual.

## Key reference

The leader key is Space. Use these mappings in normal mode unless indicated otherwise. Press `Space Tab` to inspect active mappings. Paired bracket shortcuts use `[` to go backward and `]` to go forward.

Edit global shortcuts in [mappings.vim](config/mappings.vim). See [programming.vim](config/programming.vim) for language-specific mappings and [lsp.vim](config/lsp.vim) for mappings enabled by clangd.

### Files and search

| Keys | Action |
| --- | --- |
| `Space f` / `Space b` / `Space r` | Find files, buffers or recent files |
| `Space :` | Search command history |
| `Space /` | Search lines in the current buffer with fzf, including unsaved edits |
| `Space g` / `Space G` | Search the project or search live, depending on the search tool |
| `Space w` or `F5` | Search the project for the word under the cursor and highlight it in quickfix and source files. Continue with `n` / `N` or temporarily clear highlighting with `:noh` |
| `Space lt` | Find TODO, FIXME and XXX in the project |
| `Space t` / `Space T` | Find symbols in the current file or project |
| `Space u` / `Space U` | Update tags and cscope indexes asynchronously or synchronously |
| `F3` / `F4` / `F6` | Open the file tree, symbol list or paste history |
| `Ctrl-T` / `Ctrl-X` / `Ctrl-V` | Open an fzf result in a new tab, horizontal split or vertical split |

### Results and editing

| Keys | Action |
| --- | --- |
| `[q` / `]q` | Previous or next quickfix entry. `Space p` / `Space n` also work |
| `Space q` | Toggle the quickfix window |
| `[d` / `]d` | Previous or next clangd diagnostic |
| `[c` / `]c` | Previous or next change tracked by version control |
| `[y` / `]y` | After pasting with `p` or `P`, replace the paste with the previous or next YankRing entry |
| `Space k` / `Space K` | Toggle highlighting for the word under the cursor or the selection, or clear all word highlights |
| `[k` / `]k` | Jump to the previous or next occurrence of the highlighted word under the cursor |
| `n` / `N` | Repeat the last search in the same or opposite direction, independently of word highlights |
| `Ctrl-N` | Select the next match with multiple cursors |
| `Space Space` | Start an EasyMotion jump |
| `Space c Space` / `Space cc` / `Space cu` | Toggle comments, comment or uncomment |
| `Q` / `Enter` in a selection | Reflow text with `gq` or start EasyAlign |
| `Space mtm` / `Space mtt` | Toggle table mode or convert text to a table |

### Code navigation

| Keys | Action |
| --- | --- |
| `gd` / `gr` | Go to a definition or find references. C/C++ prefers clangd and Python uses Jedi |
| `K` / `Space lr` | Show documentation or rename a symbol with clangd or Jedi |
| `Ctrl-O` / `Ctrl-I` | Go backward or forward in the jump list |
| `Ctrl-]` / `Ctrl-T` | Jump with cscope or tags, or return through the tag stack |
| `Space jg` / `Space js` | Jump to a Python assignment or type stub |
| `Space ll` | Lint the current Python buffer with Ruff, formerly `Space 8` |

The following mappings apply to C/C++ files.

| Keys | Action |
| --- | --- |
| `Space lc` / `Space lC` | Find callers of the current function or functions it calls |
| `gD` / `Space ld` / `Space li` | Go to a declaration, preview a definition or find implementations with clangd |
| `Space la` / `Space lf` / `Space ls` | Show code actions, format code or check server status with LSP |
| `Space a` | Switch between a header and source file with the same base name in the same directory. Stay in the current file if there are zero or multiple matches |
| `gf` / `Ctrl-W f` | Use Vim's `path` to open an existing file under the cursor in the current window or a split |

To add a Doxygen comment, type `dox` on a blank line above an existing function and press `Tab`. Press `Tab` again to move through placeholders. Fill in parameters and return values manually, adding or removing lines as needed. For new functions, use `dfun0` through `dfun3`. The number specifies the parameter count.

When clangd is unavailable, `gd` uses `Ctrl-]` and `gr` runs a cscope symbol query that may include definitions. `Space lc` and `Space lC` also use cscope. With only tags available, `gd` still works. Press `Space u` in the project root to build the indexes.

If clangd misses cross-file calls, press `Ctrl-_` followed by `c` or `d` to query cscope for callers or callees. Other queries use `s` for symbols, `g` for definitions, `t` for text, `e` for regular expressions, `f` for files and `i` for files that include the current file.

### Insert mode

| Keys | Action |
| --- | --- |
| `Tab` / `Shift-Tab` | Expand a SnipMate snippet or move to the next or previous placeholder |
| `Ctrl-X Ctrl-O` | Request language completion |
| `Ctrl-X Ctrl-J` | Complete project file paths with fzf and rg or ag |
| `Ctrl-X Ctrl-F` / `Ctrl-X Ctrl-P` | Use Vim's filename or current-buffer keyword completion |
| `Ctrl-X Ctrl-L` / `Ctrl-X Ctrl-K` | Complete a whole line or use Vim's dictionary completion, which requires a configured dictionary |

### Vimux

| Keys | Action |
| --- | --- |
| `Space vp` / `Space vl` / `Space vs` | Enter a command, rerun it or send a paragraph or selection |
| `Space vm` / `Space vc` / `Space va` | Run make, run make clean or enter make arguments |
| `Space vi` / `Space vz` | Inspect output or zoom the runner pane |
| `Space vx` / `Space vq` | Interrupt the command or close the runner pane |

## Project search and bulk replacement

Search starts in Vim's current directory. The mappings prefer `:Rg` and `:RG` with rg, then `:Ag` and fullscreen `:Ag!` with ag. When only GNU grep is available, both keys prefill `:ProjectSearch`. By default, `RIPGREP_CONFIG_PATH` lets rg share `~/.agignore` with ag. Add project-specific rules in `.ignore`.

`:ProjectSearch` supports regular expressions. Review the quickfix list, then use `:cfdo` to substitute matches in each file. These commands leave the changes in buffers for you to review and save.

```vim
:ProjectSearch old_name
:cfdo %s/\<old_name\>/new_name/gce
```

If a key pauses before taking effect, use `:verbose imap <Space>` or `:verbose nmap <Space>` to locate the mapping. The smoke test uses a temporary HOME to check startup, traditional completion, Space mappings, snippets and search. It leaves installed plugins unchanged.
