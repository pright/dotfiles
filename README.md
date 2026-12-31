# dotfiles

[English](README.en.md) · 简体中文

Linux 下的 [Vim](vim/README.md)、[tmux](tmux/README.md)、Git 和 Bash 配置。可克隆到任意目录，以下以 `~/dotfiles` 为例。

```sh
git clone https://github.com/pright/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

首次安装 Git 模块时，依次提示填写默认身份和个人身份。只用一个身份时填第一项即可。两项都可按回车跳过。普通重装不会再问，运行 `./install git` 可补填缺少的身份。

```sh
./install --help                 # 查看用法和示例
./install --list-modules         # 查看模块名及用途
./install --list-paths           # 查看所有安装路径，兼容 --list
./install --list-paths vim tmux  # 只查看指定模块的安装路径
./install --dry-run              # 只预览待执行的操作
./install -i                     # 交互多选，等同于 --menu
./install                        # git vim tmux bin shell
./install git bin shell          # 只安装指定模块
./install --migrate --no-plugins # 从旧目录布局迁移，保留现有插件
./install --check                # 检查链接、依赖和插件
```

菜单默认勾选前五项。用 ↑/↓ 或 `j` / `k` 移动，空格切换，`a` 全选或清空，`d` 恢复默认，回车确认，`q` 或 `Esc` 取消。用 `./install -i --dry-run` 预览所选操作。

安装使用 Bash 和软链接。发现同名文件或其他来源的链接会停止。shell 模块备份已有的 `~/.bashrc`，加载提示符、zoxide 和 PATH。第三方安装器写入的启动命令原样保留。新开终端生效。

## 日常更新

在仓库根目录运行 `git pull --ff-only`。已有脚本和配置通过软链接更新，通常无需重装。重启 Vim、新开 Bash 或在 tmux 中按 `Ctrl-b R` 加载相应配置。

新增脚本、插件或链接时，运行对应模块的安装命令，例如 `./install bin` 或 `./install vim tmux`。可用 `./install --check` 检查安装状态。升级 tmux 后，`./install tmux --check` 可检查客户端与运行中的服务版本是否一致。

## Git 与 Gerrit

`./install git` 和 `./install bin` 都会安装 `~/.local/bin/git-pub`。单装 Git 时无需配置 PATH。`git clsm` 克隆仓库及子模块。

默认启用 `fetch.prune`，按远程的 fetch 映射清理过期引用。使用自定义映射的仓库可按需执行 `git config --local fetch.prune false`。

默认启用 `rerere.enabled`。Git 会在每个仓库中记录冲突解决方案，合并或变基时遇到相同冲突会尝试复用。用 `git diff` 检查结果，确认后再用 `git add` 暂存。要在当前仓库关闭此功能，运行 `git config --local rerere.enabled false`。

- `~/.gitconfig-local` 保存本机默认身份，也可保存内部地址映射。
- `~/.config/dotfiles/git-personal` 可选。仅在安装这套配置的 dotfiles 仓库及其关联工作树、`~/personal/` 下的仓库中覆盖默认身份。
- `~/.config/dotfiles/git-paths` 由 `./install git` 根据安装脚本所在仓库的实际位置生成，只保存路径匹配规则。升级旧配置后运行一次 `./install git`。可用 `./install git --check` 检查规则是否过期。

直接编辑对应文件即可修改身份。在仓库内运行 `git var GIT_AUTHOR_IDENT` 核对。Git 不自动推断身份，未配置默认身份时，个人范围以外的仓库可用 `git config --local` 设置 `user.name` 和 `user.email`。

安装 Git 配置时检测到 delta 就启用双栏差异和 `n` / `N` 导航。卸载 delta 后重新运行 `./install git` 恢复默认分页器。

```sh
git pub --show         # 仅预览目标，不联网
git pub                # 推送到 origin 的 refs/for/<上游分支>
git pub review         # 指定远端，目标分支不变
```

## 新机器依赖

| 功能 | 另行准备 |
| --- | --- |
| 基础安装 | Bash、GNU 常用命令、Git、curl、tar、gzip |
| 编辑和终端 | Vim 8.2+、tmux 3.2+。Jedi 需要 Vim 支持 +python3 |
| 源码索引 | Python 3、Universal Ctags 和用于交叉引用的 cscope。Ubuntu 可用 `sudo apt install universal-ctags cscope` |
| 终端剪贴板 | OSC 52 由本地终端支持。X11 回退需要 xsel |
| C/C++ 开发 | 按项目安装编译器、标准库头文件和构建工具。仅在需要捕获实际编译命令时安装 Bear，Ubuntu 可用 `sudo apt install bear` |

Vim 模块安装 vim-plug、插件和 fzf 二进制。需要 Bash 快捷键和补全时运行 `~/.fzf/install`。tmux 模块安装 TPM 和插件。单独安装 tmux 时，菜单需要另装 fzf。

`./install --check` 分别检查当前 PATH 中的 fzf 和 Vim 选用的 fzf，读取已安装的 fzf.vim 所需的最低版本，并验证 Vim 选择的 clangd 能否输出版本号。检查不会启动项目索引。`[WARN]` 表示可选功能不可用，`[FAIL]` 表示检查未通过。

## 可选工具

```sh
./install rg              # 仅补装 ripgrep
./install delta           # 补装 Git 差异查看器
./install tmux-bin        # 可选，安装用户版 tmux，保留系统版
./install zoxide          # 仅补装目录跳转工具
./install tools           # 补装 rg、delta、zoxide、clangd 和 Ruff
./install tools --check
./install tools --upgrade # 升级到仓库指定版本
```

除显式指定 `tmux-bin` 外，优先使用已有命令。下载的工具安装在 `~/.local/opt`，链接到 `~/.local/bin`。升级只切换本仓库管理的链接，保留旧版本。需要 curl、sha256sum 和 tar 或 unzip。[工具版本](tools/install) 支持 Linux x86_64，rg、delta、zoxide 和 tmux 也支持 ARM64。搜索优先用 rg，其次用 ag，共用[忽略规则](shell/agignore)。

Bash 中用 `z 关键词` 跳转，`zi` 用 fzf 交互选择。记录保留在本机。首次从 autojump 迁移时，可用 zoxide 0.11 的 `zoxide import autojump` 导入路径。

## 工程工具

- `update_compdb`（默认 `-g` / `--generate`）在源码根目录复用或生成编译数据库，支持内核、已配置的 CMake 工程和 Makefile 预演。`--check` 只读检查格式和位置，不验证源文件覆盖率。其他构建目录用 `--build-dir` 指定。
- `update_compdb --bear` 用 Bear 记录实际的 `make -B -j2` 全量构建。用 `update_compdb -- ./build.sh` 记录自定义构建。要更新已有数据库，可运行 `update_compdb -f` 或 `update_compdb --bear -j4 -f`，结果校验通过后才替换原文件。见 [Vim 的编译数据库说明](vim/README.md#准备编译数据库)。
- `update_tags`（默认 `-i` / `--index`）在工程根目录生成索引。需要 Python 3 和 Universal Ctags，可选 cscope。`.skipdirs` 每行一个相对目录。含空格的路径只进 ctags。
- `update_tags`、Vim 项目搜索和 fzf 默认跟随软链接，可能访问工程外目录。索引按真实路径去重。单次索引可用 `update_tags --no-follow`，统一关闭可在加载配置前设置 `export DOTFILES_FOLLOW_SYMLINKS=0`。
- `update_tags -n` 预览索引范围，`update_tags -cn` 预览清理列表，`update_tags -c` 执行清理。清理仅检查当前目录的六个索引文件，始终跳过软链接和 Git 跟踪的文件。

```sh
./tests/tmux-bin    # 离线测试 tmux 安装和升级
./tests/smoke       # 需要 tmux 3.2+、rg、Universal Ctags、cscope
./vim/tests/smoke
```
