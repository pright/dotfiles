# dotfiles

Linux 下的 Vim、tmux、Git、Bash 配置和命令行工具。

```sh
./install --dry-run             # 预览
./install                       # git vim tmux utils shell
./install vim                   # 也可只安装指定模块
./install git utils
./install --migrate --no-plugins  # 从 ~/config 切换，保留已装插件
./install tools                 # 可选，补装 clangd、Ruff
```

安装使用 Bash 和软链接。遇到同名文件或其他来源的链接会停止。`--migrate` 只替换指向 `~/config` 对应文件的链接，并移除该目录下 relink、svndiff、update_git 对应的旧命令链接。

- [Vim](vimrc/README.md) 和 [tmux](tmuxconf/README.md) 分别使用 vim-plug 和 TPM。安装插件需要 Git 和 curl。
- Git 默认使用个人身份，`~/work/` 下的仓库额外读取本机的 `~/.gitconfig-work`。
- shell 备份已有的 `~/.bashrc` 到 `~/.config/dotfiles/`，追加一行加载命令。新开终端或执行 `. ~/.config/dotfiles/env.sh`。
- rg、ag、fzf 和 Vim 默认共用 [忽略规则](vimrc/_agignore)。项目可增加 `.ignore`。已有的 `RIPGREP_CONFIG_PATH` 优先。
- tools 适用于 Linux x86_64，依赖 curl、unzip 和 sha256sum。版本和校验值在 [tools/install](tools/install)，命令链接放在 `~/.local/bin`。

在工程根目录执行 `update_tags`。需要 Python 3 和 Universal Ctags，可选 cscope。优先用 rg，其次 ag。可在 `.skipdirs` 每行写一个相对目录。含空格的路径只进 ctags。

- `update_tags --clean` 只清理当前目录的六个索引文件，跳过软链接和 Git 跟踪的文件。加 `--dry-run` 可预览。

```sh
./tests/smoke          # 需要 tmux 3.2+、rg、Universal Ctags、cscope
./vimrc/tests/smoke
```
