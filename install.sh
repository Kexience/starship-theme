#!/usr/bin/env bash
# 一键安装 / 卸载这套 starship 主题（彩字 + 细箭头，Catppuccin Mocha）
#
#   ./install.sh              安装
#   ./install.sh --uninstall  卸载（恢复安装前的配置）
#
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SRC="$SCRIPT_DIR/starship.toml"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
DEST="$CONFIG_DIR/starship.toml"
SHELL_NAME="$(basename -- "${SHELL:-bash}")"
STAMP="$(date +%Y%m%d-%H%M%S)"

info() { printf '\033[1;36m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

# ---------------------------------------------------------------- starship
install_starship() {
  if command -v starship >/dev/null 2>&1; then
    info "已检测到 starship $(starship --version | head -n1 | awk '{print $2}')"
    return
  fi

  info "未检测到 starship，尝试安装..."
  if command -v brew >/dev/null 2>&1; then
    brew install starship
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --noconfirm starship
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y starship
  elif command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update && sudo apt-get install -y starship
  else
    info "使用官方脚本安装"
    curl -sS https://starship.rs/install.sh | sh -s -- -y
  fi
  command -v starship >/dev/null 2>&1 || die "starship 安装失败，请手动安装：https://starship.rs"
}

# ---------------------------------------------------------------- config
install_config() {
  [ -f "$SRC" ] || die "找不到 $SRC"
  mkdir -p "$CONFIG_DIR"

  if [ -f "$DEST" ]; then
    local backup="$DEST.bak.$STAMP" n=1
    while [ -e "$backup" ]; do backup="$DEST.bak.$STAMP-$n"; n=$((n + 1)); done
    cp "$DEST" "$backup"
    info "已备份原配置 -> $backup"
  fi
  cp "$SRC" "$DEST"
  info "配置已写入 $DEST"
}

# ---------------------------------------------------------------- shell hook
has_hook() {
  local pattern="$1"
  grep -qs "$pattern" "$HOME/.bashrc" "$HOME/.zshrc" "${ZDOTDIR:-$HOME}/.zshrc" \
    "$CONFIG_DIR/fish/config.fish" "$CONFIG_DIR"/fish/conf.d/*.fish 2>/dev/null
}

install_hook() {
  case "$SHELL_NAME" in
    fish)
      local rc="$CONFIG_DIR/fish/config.fish"
      mkdir -p "$(dirname "$rc")"
      [ -f "$rc" ] || : > "$rc"
      if has_hook 'starship init fish'; then
        info "fish 已加载 starship，跳过"
      else
        cat >> "$rc" <<'EOF'

# >>> starship-theme >>>
if type -q starship
    starship init fish | source
end
# <<< starship-theme <<<
EOF
        info "已写入 fish 初始化 -> $rc"
      fi
      ;;
    zsh)
      local rc="${ZDOTDIR:-$HOME}/.zshrc"
      [ -f "$rc" ] || : > "$rc"
      if has_hook 'starship init zsh'; then
        info "zsh 已加载 starship，跳过"
      else
        cat >> "$rc" <<'EOF'

# >>> starship-theme >>>
eval "$(starship init zsh)"
# <<< starship-theme <<<
EOF
        info "已写入 zsh 初始化 -> $rc"
      fi
      ;;
    bash)
      local rc="$HOME/.bashrc"
      [ -f "$rc" ] || : > "$rc"
      if has_hook 'starship init bash'; then
        info "bash 已加载 starship，跳过"
      else
        cat >> "$rc" <<'EOF'

# >>> starship-theme >>>
eval "$(starship init bash)"
# <<< starship-theme <<<
EOF
        info "已写入 bash 初始化 -> $rc"
      fi
      ;;
    *)
      warn "未识别的 shell：$SHELL_NAME"
      warn '请手动添加初始化，例如 PowerShell：Invoke-Expression (&starship init powershell)'
      ;;
  esac
}

# ---------------------------------------------------------------- uninstall
strip_hook() {
  local rc="$1"
  [ -f "$rc" ] || return 0
  grep -qs 'starship-theme' "$rc" || return 0
  awk '
    /^# >>> starship-theme >>>$/ { skip = 1; next }
    /^# <<< starship-theme <<<$/ { skip = 0; next }
    !skip { print }
  ' "$rc" > "$rc.starship-tmp" && mv "$rc.starship-tmp" "$rc"
  info "已移除 $rc 中的 starship 初始化"
}

uninstall() {
  if ls "$DEST".bak.* >/dev/null 2>&1; then
    # 取最早的一份：那才是安装本主题之前的原始配置
    local oldest
    oldest="$(ls -1tr "$DEST".bak.* | head -n1)"
    cp "$oldest" "$DEST"
    info "已恢复安装前的配置：$oldest"
  else
    rm -f "$DEST"
    info "已删除 $DEST（没有找到备份）"
  fi

  strip_hook "$HOME/.bashrc"
  strip_hook "$HOME/.zshrc"
  strip_hook "${ZDOTDIR:-$HOME}/.zshrc"
  strip_hook "$CONFIG_DIR/fish/config.fish"
  for f in "$CONFIG_DIR"/fish/conf.d/*.fish; do
    if [ -f "$f" ]; then strip_hook "$f"; fi
  done
  info "卸载完成，新开终端生效"
}

# ---------------------------------------------------------------- nerd font
check_font() {
  cat <<'EOF'

提示：这套提示符用到了 Nerd Font 图标（󰕈 󰥔  ❯）。
     请确认终端字体是 Nerd Font（如 JetBrainsMono Nerd Font），
     否则会出现方块或问号：https://www.nerdfonts.com/font-downloads

EOF
}

main() {
  case "${1:-}" in
    --uninstall|-u) uninstall ;;
    --help|-h)
      sed -n '2,6p' "${BASH_SOURCE[0]}"
      ;;
    *)
      install_starship
      install_config
      install_hook
      check_font
      info "完成！新开终端或执行：exec $SHELL_NAME"
      ;;
  esac
}

main "$@"
