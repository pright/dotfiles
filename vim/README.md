# Vim 配置

[English](README.en.md) · 简体中文

面向 Linux 终端下的 Vim 8.2 及以上版本。使用 vim-plug，保留 ctags 和 cscope。C/C++ 可以按机器启用 clangd，Python 使用 Jedi 和可选的 Ruff。

## 安装和升级

在仓库根目录执行下面的命令。依赖 Bash、Vim、Git 和 curl。

```sh
./install vim
./vim/tests/smoke
```

安装脚本将 `~/.vimrc` 和 `~/.agignore` 链接到当前仓库，在缺少 vim-plug 时下载它，并同步运行 `:PlugInstall`。已有同名文件或指向其他位置的链接会让安装停止，原文件保持不变。脚本可以重复运行，无需 sudo。可在仓库根目录执行 `./install shell clangd ruff` 配置 Bash 并补装 clangd 和 Ruff。

更新前可用 `:PlugSnapshot ~/vim-plugins.vim` 保存当前插件版本，必要时用 `:source ~/vim-plugins.vim` 恢复。快照不包含本地未提交的修改和外部工具。

已有安装可在 Vim 中执行 `:PlugInstall`，重启后用 `:PlugStatus` 检查。插件默认安装到 `~/.vim/plugged/<仓库名>`，fzf 位于 `~/.fzf`。运行 `:PlugClean` 前请确认待删除目录中没有需要保留的本地修改。

`vimrc` 通过软链接的真实路径加载 `config/`，移动仓库时请一起保留 `config/` 和 `snippets/`。找不到 vim-plug 时仍加载基础编辑选项。

## 本机选项

按需新建 `~/.vimrc.local`。它在基础选项之后、插件声明之前加载。下方展示默认值和可选覆盖项。

```vim
let g:enable_lsp = 1
let g:clangd_threads = 2
let g:clangd_background_index = 1
" let $DOTFILES_FOLLOW_SYMLINKS = '0'
" let g:clangd_path = '/opt/llvm/bin/clangd'
" let g:airline_powerline_fonts = 0
```

- C/C++ 优先使用指定的可执行文件，其次自动查找 PATH 中的 clangd 和版本号最高的 clangd-N。指定了无效路径、缺少 vim-lsp 或 Vim 异步功能、找不到 clangd，或设置 `g:enable_lsp = 0` 时，启动会选择 OmniCppComplete 和 echofunc。两套插件都由 vim-plug 管理。
- 使用 clangd 时，插入模式按 `Ctrl-X Ctrl-O` 请求异步补全。退出插入模式后显示错误标记。没有自动格式化或自动修改文件的保存钩子。
- 默认开启后台索引。对于大型工程，可按下文说明关闭。
- Python 补全需要支持 Python 3 的 Vim。安装 Ruff 并使其在 PATH 中可用后，`Space ll` 会检查当前缓冲区的内容，包括未保存的修改。
- Rust 使用 Vim 随附的语法高亮和缩进。`:RustPlay` 依赖额外的 webapi-vim，默认不可用。
- 偶尔需要分享 Gist 时可在终端使用可选的 `gh gist create`。
- 中文文档使用 vimcdoc。SnipMate 先加载上游片段，再加载本仓库的个人覆盖项。C/C++ 片段展开时，函数、控制语句和类型定义的左大括号放在行尾，如 `if (ready) {` 和 `} else {`。这只影响片段，不会重排已有代码。
- 备份、交换、撤销文件分别放入 `~/.vim/backup/`、`~/.vim/swap/`、`~/.vim/undo/`。持久撤销会保留编辑历史。大于 5 MiB 的文件只对每行前 300 列做语法高亮。

## C/C++ 工程

### 准备编译数据库

在 dotfiles 根目录运行 `./install bin` 安装 `update_compdb`，随后在**源码根目录**运行它。脚本需要 Python 3。首次检查陌生项目时先用 `--check`，普通模式可能读取 Makefile、运行 CMake 配置或内核脚本。

```sh
update_compdb --check           # 只读检查数据库格式和常规查找路径
update_compdb                   # 默认 -g / --generate，复用已有数据库或生成新库
update_compdb -f                # 重新生成，校验成功后替换旧数据库
update_compdb --build-dir out   # 指定已有的构建目录，包括内核 O= 目录
update_compdb --bear            # 用 Bear 记录实际构建，执行 make -B -j2
update_compdb --bear -j4 -f     # 用 4 个并行任务重建并更新数据库
update_compdb --bear -v         # 显示 Make 执行的命令
update_compdb -- ./build.sh     # 用 Bear 记录自定义构建
```

默认查找根目录和 `build/` 下的 `compile_commands.json`。若数据库在构建目录，普通模式会在源码根目录创建相对软链接。`--check` 只验证格式和位置，编译参数是否最新、是否覆盖目标文件仍需核对。若项目用 `.clangd` 指定了其他路径，以实际的 `clangd --check` 日志为准。

编译参数或构建范围变化后，用 `-f`（`--force`）重新生成。Make 预演、内核脚本和 Bear 的结果先写入临时目录，校验通过后原子替换旧文件，不生成备份。构建失败、结果为空或格式无效时保留原文件。`-f` 与 `--check` 不能同时使用。

若根目录是软链接，或已有数据库位于独立构建目录，请显式指定目标，例如 `update_compdb --build-dir out -f`。工具会保留指向该数据库的根目录链接，拒绝替换软链接本身、硬链接或 CMake 管理的已有数据库。CMake 工程请通过原构建系统更新。

- **CMake** 复用已有 `CMakeCache.txt`，缺少数据库时重新配置并开启导出，不调用构建目标。新工程先按实际工具链配置，例如 `cmake -S . -B build -DCMAKE_EXPORT_COMPILE_COMMANDS=ON`。
- **Linux 内核** 读取已有的 `.o.cmd`，调用项目的 `scripts/clang-tools/gen_compile_commands.py`。在单独的输出目录构建时请传入相同的 `--build-dir`。只编译过部分模块时，数据库也只覆盖相应部分。
- **普通 Makefile** 在工程根目录或 `--build-dir` 指定的目录运行 `make -Bn`，从默认目标的编译命令生成数据库，包含已是最新的目标。支持直接调用 GCC、Clang 及常见的交叉编译器，一条命令中的多个源文件会分别记录。汇编文件 `.s` 和 `.S` 也会收录，预处理、链接、`size` 和 `objcopy` 步骤会跳过。不需要 Bear。只在可信工程使用，GNU Make 预演时仍可能执行 `$(shell ...)`、递归 make 或以 `+` 开头的命令。
- **Bear 全量构建** 预演无法处理递归构建或响应文件时，可用 `--bear` 强制 GNU Make 重建默认目标。默认用 `make -s` 隐藏命令回显，保留编译器的警告和错误。加 `-v` 或 `--verbose` 可查看命令。指定 `--build-dir out` 时在 `out` 中运行 Make。若已有数据库，必须加 `-f` 才会启动构建。
- **Bear 自定义构建** 脚本的 `-j` 和 `-v` 只适用于 `--bear`。`--` 后的命令始终在当前目录原样执行。例如 `update_compdb -- make -j4` 的 `-j4` 由 Make 处理，只记录这次实际编译的文件，目标均已是最新时可能没有任何记录。构建失败或捕获结果为空时不会发布数据库。
- **只有源码** 可在工程根目录手写 `compile_flags.txt`，每行一个参数，例如 `-Iinclude` 和 `-DMY_FEATURE=1`。工具会识别已有的非空参数文件，避免猜测编译选项。它无法列出整个工程的编译单元，跨文件定义和引用仍可能不全。

对于只读工程，也可在项目配置中用 `CompileFlags.CompilationDatabase` 指向实际位置。clangd 默认只允许查询 `/usr/bin/` 下的 cc、c++、gcc 和 g++。交叉编译需要核对工具链和可信的编译器路径。

### Linux 内核和大型工程

默认开启 clangd 后台索引，使用两个工作线程。首次索引可能增加 CPU、内存和磁盘占用。打开实现文件前就想用 `gd` 跳转到跨文件定义，需要数据库包含对应实现，并等待首次索引完成。索引尚未完成时可能先跳到头文件声明，稍后再试。

共享服务器资源紧张时，可在 `~/.vimrc.local` 写入 `let g:clangd_background_index = 0` 并重启 Vim。此时依赖未打开文件的查询可能不完整，可用 `Ctrl-]` 查定义，或通过 cscope 查询引用和调用关系。

### 排查问题

1. 在 Vim 中执行 `:echo &filetype` 和 `:verbose setlocal omnifunc?`。clangd 已连接时 C/C++ 的值为 `lsp#complete`。若显示 `omni#cpp#complete#Main`，当前使用传统补全。
2. 检查 `:PlugStatus`、`:echo exepath('clangd')` 和版本化命令，例如 `:echo exepath('clangd-14')`。LSP 启用时执行 `:LspStatus`。若程序存在但启动失败，检查动态库和版本，或在本机配置中手动关闭 LSP 后重启。
3. 找不到标准头文件时，使用实际的 clangd 命令测试编译参数。以下路径按工程调整。

```sh
clangd --check=src/main.cpp \
  --query-driver=/usr/bin/c++,/usr/bin/cc,/usr/bin/g++,/usr/bin/gcc
```

ctags 和 cscope 可以与 clangd 一起使用。建议在工程根目录启动 Vim，cscope 会读取当前目录的 `cscope.out` 或 `$CSCOPE_DB`。标签文件从当前文件所在目录及工作目录向上查找。在仓库根目录执行 `./install bin shell`，新开终端即可使用 `update_tags`。

### 索引更新和软链接

`Space u`（`:UpdateTags`）异步生成索引，`Space U`（`:UpdateTagsSync`）同步生成。成功后自动连接或刷新 cscope 数据库。

```sh
update_tags      # 默认 -i / --index，生成索引
update_tags -n   # 预览 ctags 和 cscope 各自会收录多少个文件
update_tags -cn  # 预览清理列表，等同于 --clean --dry-run
update_tags -c   # 清理当前目录的索引
```

`--follow` 和 `--no-follow` 只用于索引和索引预览。清理始终跳过软链接和 Git 跟踪的文件，不递归进入子目录。

默认跟随源码文件和目录软链接，包括工程外的 SDK。索引按真实路径去重，搜索可能显示同一文件的不同路径。断链和循环链接会触发警告，`update_tags` 会跳过它们。扫描失败时保留原索引。大型工程和来源不明的目录可按需关闭跟随。

```sh
update_tags --no-follow                # 只影响本次索引
DOTFILES_FOLLOW_SYMLINKS=0 vim main.c  # 本次 Vim 的索引、项目搜索和文件列表
```

要在所有 Vim 会话中关闭，可在 `~/.vimrc.local` 设置 `let $DOTFILES_FOLLOW_SYMLINKS = '0'`。要同时影响终端里的 `update_tags` 和 fzf 默认命令，在加载 shell 配置前设置 `export DOTFILES_FOLLOW_SYMLINKS=0`。仍可用 `update_tags --follow` 单次开启。直接运行 `rg` 和 `ag` 的行为不变。

## 快捷键速查

Leader 是空格。默认在普通模式下按，`Space Tab` 可查当前映射。方括号成对使用，`[` 往前，`]` 往后。

在 [mappings.vim](config/mappings.vim) 修改全局快捷键。语言专用映射见 [programming.vim](config/programming.vim)，clangd 启用后的映射见 [lsp.vim](config/lsp.vim)。

### 文件和搜索

| 按键 | 功能 |
| --- | --- |
| `Space f` / `Space b` / `Space r` | 查找文件、缓冲区、最近文件 |
| `Space :` | 搜索命令历史 |
| `Space /` | 用 fzf 在当前缓冲区内按行搜索，包含未保存的修改 |
| `Space g` / `Space G` | 搜索项目、实时搜索项目，具体行为取决于搜索工具 |
| `Space w` 或 `F5` | 在项目中搜索光标下的单词，在 quickfix 和源码中高亮。用 `n` / `N` 继续查找，`:noh` 暂时清除高亮 |
| `Space lt` | 在项目里查找 TODO、FIXME、XXX |
| `Space t` / `Space T` | 查找当前文件、整个项目的符号 |
| `Space u` / `Space U` | 异步、同步更新 tags 和 cscope 索引 |
| `F3` / `F4` / `F6` | 文件树、符号列表、粘贴历史 |
| `Ctrl-T` / `Ctrl-X` / `Ctrl-V` | 在 fzf 列表中用新标签页、水平分屏、垂直分屏打开文件 |

### 结果跳转和编辑

| 按键 | 功能 |
| --- | --- |
| `[q` / `]q` | quickfix 上一项、下一项，也可用 `Space p` / `Space n` |
| `Space q` | 切换 quickfix 窗口 |
| `[d` / `]d` | clangd 上一条、下一条诊断 |
| `[c` / `]c` | 上一处、下一处版本库改动 |
| `[y` / `]y` | 用 `p` 或 `P` 粘贴后，换成上一条、下一条 YankRing 记录 |
| `Space k` / `Space K` | 切换光标下单词或选区的高亮、清除全部单词高亮 |
| `[k` / `]k` | 光标在高亮词上时，跳到该词的上一处、下一处 |
| `n` / `N` | 沿上次搜索方向、反方向继续搜索，不受单词高亮影响 |
| `Ctrl-N` | 多光标选中下一个匹配项 |
| `Space Space` | EasyMotion 跳转前缀 |
| `Space c Space` / `Space cc` / `Space cu` | 切换注释、添加注释、取消注释 |
| `Q` / 选区内 `Enter` | 按 `gq` 重排文本、启动 EasyAlign 对齐 |
| `Space mtm` / `Space mtt` | 切换表格模式、转换为表格 |

### 代码导航

| 按键 | 功能 |
| --- | --- |
| `gd` / `gr` | 定义、引用。C/C++ 优先用 clangd，Python 用 Jedi |
| `K` / `Space lr` | 查看文档、重命名。需要 clangd 或 Jedi |
| `Ctrl-O` / `Ctrl-I` | 在跳转历史中后退、前进 |
| `Ctrl-]` / `Ctrl-T` | 直接通过 cscope 或 tags 跳转、沿标签栈返回 |
| `Space jg` / `Space js` | Python 跳转到赋值处、类型存根 |
| `Space ll` | Python 用 Ruff 检查当前缓冲区，原 `Space 8` |

以下按键用于 C/C++ 文件。

| 按键 | 功能 |
| --- | --- |
| `Space lc` / `Space lC` | 谁调用当前函数、当前函数调用谁 |
| `gD` / `Space ld` / `Space li` | 声明、预览定义、实现，需要 clangd |
| `Space la` / `Space lf` / `Space ls` | 代码操作、格式化、服务状态，需要 LSP |
| `Space a` | 在同目录中切换同名头文件和源文件。找不到或有多个候选时停留在原文件 |
| `gf` / `Ctrl-W f` | 按 Vim 的 `path` 在当前窗口或分屏打开光标下的已有文件 |

在已有函数上方的空行输入 `dox` 后按 `Tab` 插入 Doxygen 注释，继续按 `Tab` 切换占位符。参数和返回值需要手动填写，可按需增删行。新建函数可用 `dfun0` 到 `dfun3`，数字表示参数个数。

clangd 尚未运行时，`gd` 使用 `Ctrl-]`，`gr` 使用 cscope 符号查询，结果可能包含定义。`Space lc` 和 `Space lC` 也会使用 cscope。只有 tags 时仍可用 `gd`。需要建立索引时在工程根目录按 `Space u`。

clangd 遗漏跨文件调用时，可直接按 `Ctrl-_` 后接 `c` 或 `d` 查询 cscope。其他查询用 `s` 查符号、`g` 查定义、`t` 查文本、`e` 查正则、`f` 查文件、`i` 查包含当前文件的位置。

### 插入模式

| 按键 | 功能 |
| --- | --- |
| `Tab` / `Shift-Tab` | SnipMate 展开片段或跳到下一个、上一个占位符 |
| `Ctrl-X Ctrl-O` | 语言补全 |
| `Ctrl-X Ctrl-J` | 用 fzf 补全项目文件路径，需要 rg 或 ag |
| `Ctrl-X Ctrl-F` / `Ctrl-X Ctrl-P` | Vim 原生文件名、当前缓冲区关键词补全 |
| `Ctrl-X Ctrl-L` / `Ctrl-X Ctrl-K` | Vim 原生整行、字典补全，后者需要配置 dictionary |

### Vimux

| 按键 | 功能 |
| --- | --- |
| `Space vp` / `Space vl` / `Space vs` | 输入命令、重跑、发送段落或选区 |
| `Space vm` / `Space vc` / `Space va` | make、make clean、输入 make 参数 |
| `Space vi` / `Space vz` | 查看输出、缩放运行窗格 |
| `Space vx` / `Space vq` | 中断命令、关闭运行窗格 |

## 项目搜索和批量替换

搜索从 Vim 当前目录开始。优先使用 rg 的 `:Rg` 和 `:RG`，其次使用 ag 的 `:Ag` 和全屏 `:Ag!`。只有 GNU grep 时，两个键都会预填 `:ProjectSearch`。默认通过 `RIPGREP_CONFIG_PATH` 让 rg 和 ag 共用 `~/.agignore`，项目可用 `.ignore` 补充规则。

`:ProjectSearch` 支持正则表达式。可先查看 quickfix 列表，再用 `:cfdo` 按文件替换。以下操作保留修改在缓冲区，确认后自行保存。

```vim
:ProjectSearch old_name
:cfdo %s/\<old_name\>/new_name/gce
```

遇到按键等待时，可用 `:verbose imap <Space>` 或 `:verbose nmap <Space>` 查看映射来源。测试脚本在临时 HOME 中检查启动、传统补全、空格映射、片段和搜索，不会安装或更新插件。
