# Vim 配置

面向 Linux 终端下的 Vim 8.2 及以上版本。使用 vim-plug，保留 ctags、cscope 和 CCTree。C/C++ 可以按机器启用 clangd，Python 使用 Jedi 和可选的 Ruff。

## 安装和升级

在仓库根目录执行下面的命令。依赖 Bash、Vim、Git 和 curl。

```sh
./install vim
./vim/tests/smoke
```

安装脚本将 `~/.vimrc` 和 `~/.agignore` 链接到当前仓库，在缺少 vim-plug 时下载它，并同步运行 `:PlugInstall`。已有同名文件或指向其他位置的链接会让安装停止，原文件保持不变。脚本可以重复运行，无需 sudo。可在仓库根目录执行 `./install shell clangd ruff` 配置 Bash 并补装 clangd 和 Ruff。

已使用本仓库的机器也可以在 Vim 中执行 `:PlugInstall`，重启后通过 `:PlugStatus` 检查。迁移到新上游的插件使用独立目录。运行 `:PlugClean` 前请检查待删除列表，特别是旧的个人 fork。插件默认安装到 `~/.vim/plugged`，fzf 位于 `~/.fzf`。

`vimrc` 通过软链接的真实路径加载 `config/`，移动仓库时请一起保留 `config/` 和 `snippets/`。找不到 vim-plug 时仍加载基础编辑选项。

## 本机选项

按需新建 `~/.vimrc.local`。它在基础选项之后、插件声明之前加载。下方展示默认值和可选覆盖项。

```vim
let g:enable_lsp = 1
let g:clangd_threads = 2
let g:clangd_background_index = 0
" let g:clangd_path = '/opt/llvm/bin/clangd'
" let g:airline_powerline_fonts = 0
```

- C/C++ 优先使用指定的可执行文件，其次自动查找 PATH 中的 clangd 和版本号最高的 clangd-N。指定了无效路径、缺少 vim-lsp 或 Vim 异步功能、找不到 clangd，或设置 `g:enable_lsp = 0` 时，启动会选择 OmniCppComplete 和 echofunc。两套插件都由 vim-plug 管理。
- 使用 clangd 时，插入模式按 `Ctrl-X Ctrl-O` 请求异步补全。退出插入模式后显示错误标记。没有自动格式化或自动修改文件的保存钩子。
- 大工程默认关闭后台全项目索引，跨文件跳转和引用可能不全。需要更完整的结果时设置 `g:clangd_background_index = 1` 并重启 Vim。
- Python 补全需要支持 Python 3 的 Vim。安装 Ruff 并使其在 PATH 中可用后，`Space 8` 会检查当前缓冲区的内容，包括未保存的修改。
- 中文文档使用 vimcdoc。SnipMate 先加载上游片段，再加载本仓库的个人覆盖项，包括 C 头文件保护和独立一行的大括号。
- 备份、交换、撤销文件分别放入 `~/.vim/backup/`、`~/.vim/swap/`、`~/.vim/undo/`。持久撤销会保留编辑历史。大于 5 MiB 的文件只对每行前 300 列做语法高亮。

## C/C++ 工程

### 生成编译数据库

在 CMake 工程根目录使用实际构建参数配置，例如使用 Makefiles 或 Ninja 生成器时运行以下命令。

```sh
cmake -S . -B build -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
```

已有工程应选用原构建目录与工具链。普通 Makefile 工程可在安装 Bear 后用 `bear -- make -j4` 记录一次实际编译。用最新的 `compile_commands.json` 提供宏定义、目标平台和头文件搜索路径。如果数据库位于其他目录，可以在工程的 `.clangd` 里指定位置。

```yaml
CompileFlags:
  CompilationDatabase: build
```

对于只读源码工程，可在 `.clangd` 中使用 `CompileFlags.Add` 补充 `-I`、`-D` 等参数。配置只允许 clangd 查询 `/usr/bin/` 下的 cc、c++、gcc 和 g++。交叉编译需要另行检查编译数据库和可信的编译器路径。

### 排查问题

1. 在 Vim 中执行 `:echo &filetype` 和 `:verbose setlocal omnifunc?`。clangd 已连接时 C/C++ 的值为 `lsp#complete`。若显示 `omni#cpp#complete#Main`，当前使用传统补全。
2. 检查 `:PlugStatus`、`:echo exepath('clangd')` 和版本化命令，例如 `:echo exepath('clangd-14')`。LSP 启用时执行 `:LspStatus`。若程序存在但启动失败，检查动态库和版本，或在本机配置中手动关闭 LSP 后重启。
3. 找不到标准头文件时，使用实际的 clangd 命令测试编译参数。以下路径按工程调整。

```sh
clangd --check=src/main.cpp --compile-commands-dir=build \
  --query-driver=/usr/bin/c++,/usr/bin/cc,/usr/bin/g++,/usr/bin/gcc
```

ctags 和 cscope 可以与 clangd 一起使用。建议在工程根目录启动 Vim，cscope 会读取当前目录的 `cscope.out` 或 `$CSCOPE_DB`。标签文件从当前文件所在目录及工作目录向上查找。在仓库根目录执行 `./install bin shell`，新开终端即可使用 `update_tags`。

## 常用快捷键

Leader 是空格。表中快捷键默认在普通模式使用。

| 按键 | 功能 |
| --- | --- |
| `Space f` / `Space b` / `Space r` | 文件、缓冲区、历史文件 |
| `Space :` | 命令历史，原来的 `Space c` 前缀留给 NERDCommenter |
| `Space g` / `Space G` | 项目搜索和动态搜索，见下文 |
| `Space t` / `Space T` | 当前文件符号、项目符号 |
| `F5` / `Space lt` | 将光标下的单词、TODO 等标记的匹配项放入 quickfix |
| `Space n` / `Space p` / `Space q` | 下一个、上一个、切换 quickfix 窗口 |
| `F3` / `F4` / `F6` | NERDTree、Tagbar、YankRing |
| `Ctrl-N` | 多光标选择下一个匹配项 |
| `Space mtm` | 切换表格模式，表格操作前缀改为 `Space mt` |
| `Space a` | 切换头文件和源文件 |
| `Space ih` / `Space is` / `Space ihn` | 分屏打开光标下的头文件、对应实现、下一个同名文件。已取消插入模式映射 |
| `Ctrl-]` / `Ctrl-O` / `Ctrl-I` | 标签跳转、后退、前进 |
| `Ctrl-_` 后接 `s g c t e f i d` 之一 | cscope 查询 |
| `Space u` / `Space Space u` | 异步、同步调用 update_tags |
| `F10` / `F10 r` | 加载 CCTree 缓存、从 cscope.out 重建 |
| `Space jd` / `Space jg` / `Space jn` / `Space jr` | Jedi 跳转、赋值、引用、重命名 |
| `Space vp` / `Space vl` / `Space vs` | Vimux 输入命令、重跑、发送段落或选区 |
| `Space vm` / `Space vmc` / `Space vma` | make、make clean、输入 make 参数 |

### LSP 快捷键

只对启用 LSP 的 C/C++ 缓冲区生效。

| 按键 | 功能 |
| --- | --- |
| `gd` / `gD` / `gr` | 定义、声明、引用 |
| `K` / `Space ld` / `Space li` | 悬浮文档、预览定义、跳转实现 |
| `Space lr` / `Space la` / `Space lf` | 重命名、代码操作、格式化 |
| `[d` / `]d` / `Space ls` | 上一个诊断、下一个诊断、服务状态 |

### 项目搜索和批量替换

搜索从 Vim 当前目录开始。优先使用 rg 的 `:Rg` 和 `:RG`，其次使用 ag 的 `:Ag` 和全屏 `:Ag!`。只有 GNU grep 时，两个键都会预填 `:ProjectSearch`。默认通过 `RIPGREP_CONFIG_PATH` 让 rg 和 ag 共用 `~/.agignore`，项目可用 `.ignore` 补充规则。

`:ProjectSearch` 支持正则表达式。可先查看 quickfix 列表，再用 `:cfdo` 按文件替换。以下操作保留修改在缓冲区，确认后自行保存。

```vim
:ProjectSearch old_name
:cfdo %s/\<old_name\>/new_name/gce
```

遇到按键等待时，可用 `:verbose imap <Space>` 或 `:verbose nmap <Space>` 查看映射来源。测试脚本在临时 HOME 中检查启动、传统补全、空格映射、片段和搜索，不会安装或更新插件。
