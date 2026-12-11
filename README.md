# starship-theme

一套基于 [Starship](https://starship.rs) 的 shell 提示符主题：**彩色文字 + 细箭头分隔 + 完整路径**，配色为 Catppuccin Mocha，无背景色块。

适合直接拷到新机器（Linux / macOS / WSL）上使用。

## 效果

```
󰕈 heymans › ~/code/lusheng-shop-php/backend ›  main ! ›  ❯
󰕈 heymans › ~/code/Winc ›  dev ›  ❯
```

- 操作系统图标 + 用户名（红）
- 完整路径，不截断（桃色）
- Git 分支（绿）、Git 状态（黄）
- 语言版本（C/Rust/Go/Node/Bun/PHP/Java/Kotlin/Haskell/Python，绿）
- conda 环境（蓝）
- 命令耗时（淡灰，仅长命令时显示）

分段之间是暗色细箭头 `›`，模块为空时箭头自动消失。

## 依赖

| 依赖 | 说明 |
| --- | --- |
| `starship` | 提示符引擎，跨平台 |
| Nerd Font | 图标字体，否则会出现方块。推荐 `JetBrainsMono Nerd Font`、`FiraCode Nerd Font`，并设为终端字体 |
| fish / bash / zsh | 任一即可；脚本会自动写入对应初始化 |

字体下载：<https://www.nerdfonts.com/font-downloads>

## 安装

```bash
git clone https://github.com/Kexience/starship-theme.git
cd starship-theme
./install.sh
```

脚本会：

1. 检查 `starship`，没有则尝试用 brew / pacman / dnf / apt / 官方脚本安装；
2. 备份已有 `~/.config/starship.toml` 后写入本主题；
3. 在 fish / bash / zsh 的初始化文件中追加 `starship init`（已存在则跳过）。

装完新开终端，或执行 `exec fish` / `exec zsh` / `exec bash`。

### 手动安装

不想跑脚本也可以，主题只有一个文件，且配色已内置：

```bash
mkdir -p ~/.config
cp starship.toml ~/.config/starship.toml

# fish
echo 'starship init fish | source' >> ~/.config/fish/config.fish
# bash
echo 'eval "$(starship init bash)"' >> ~/.bashrc
# zsh
echo 'eval "$(starship init zsh)"' >> ~/.zshrc
```

## 卸载

```bash
./install.sh --uninstall
```

会恢复安装前备份的配置，并清掉各 rc 文件里的 starship 初始化。备份文件形如 `~/.config/starship.toml.bak.20261211-083000`。

## 自定义

全部在 `starship.toml` 里，常用位置：

```toml
palette = 'catppuccin_mocha'   # 可换 catppuccin_frappe / macchiato / latte、ayu_*（文件内已内置）

[directory]
truncation_length = 0          # 0 = 完整路径；改小可截断
truncate_to_repo = false       # 在 git 仓库内也显示完整路径

[time]
disabled = true                # false 恢复显示时间

[git_branch]
style = "fg:green"             # 分支颜色

[cmd_duration]
disabled = false               # 关掉可去掉耗时提示
```

分隔符是每个模块 `format` 里的 `[›](fg:overlay0)`：

- 换成 `[\ue0b1]`（Nerd Font 细箭头）或 `[\ue0b0]`（实心三角）
- 删掉这 16 处即可变成纯空格分隔

## 目录结构

```
starship-theme/
├── starship.toml   # 主题本体（配色内置，单文件）
├── install.sh      # 安装 / 卸载
└── README.md
```

## 其他平台

- **Windows PowerShell**：`Install-Module starship` 或 `winget install Starship.Starship`，然后在 `$PROFILE` 加 `Invoke-Expression (&starship init powershell)`，把 `starship.toml` 放到 `$HOME\.config\starship.toml`。
- **WSL**：同 Linux 用法；终端字体要在 Windows 侧的终端软件里设置。
- 图标依赖字体，仅换配置文件不够。
