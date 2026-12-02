#!/usr/bin/env bash
# ============================================================================
# ai-agent-workflow 一鍵安裝與單向升級腳本
# 用法：
#   ./install.sh <目標專案路徑> [--all | --front | --back | --unity] [--update]
# 範例：
#   ./install.sh "/Users/hsuche-cheng/Documents/my-app" --all
#   ./install.sh "/Users/hsuche-cheng/Documents/my-game" --unity
#   ./install.sh "/Users/hsuche-cheng/Documents/my-app" --update
# ============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ $# -lt 1 ]]; then
  echo "用法: $0 <目標專案路徑> [--all | --front | --back | --unity] [--update]"
  exit 1
fi

TARGET_DIR="$(cd "$1" && pwd)"
shift

USE_FRONT=false
USE_BACK=false
USE_UNITY=false
IS_UPDATE=false

for arg in "$@"; do
  case "$arg" in
    --all)   USE_FRONT=true; USE_BACK=true ;;
    --front) USE_FRONT=true ;;
    --back)  USE_BACK=true ;;
    --unity) USE_UNITY=true ;;
    --update) IS_UPDATE=true ;;
    *) echo "未知參數: $arg"; exit 1 ;;
  esac
done

# 更新模式自動偵測現有專案已啟用的特化規則
if [[ "$IS_UPDATE" == true ]]; then
  [[ -f "$TARGET_DIR/AGENTS-FRONT.md" ]] && USE_FRONT=true
  [[ -f "$TARGET_DIR/AGENTS-BACK.md" ]] && USE_BACK=true
  [[ -f "$TARGET_DIR/AGENTS-UNITY.md" ]] && USE_UNITY=true
fi

echo "▶ 安裝來源: $SCRIPT_DIR (v$(cat "$SCRIPT_DIR/VERSION"))"
echo "▶ 目標專案: $TARGET_DIR"

# 1. 複製核心通用資產（保留軟連結）
cp -a "$SCRIPT_DIR/AGENTS.md" "$TARGET_DIR/"
cp -a "$SCRIPT_DIR/AI-AGENT-WORKFLOW-GUIDE.md" "$TARGET_DIR/"
cp -a "$SCRIPT_DIR/VERSION" "$TARGET_DIR/.ai-workflow-version"
rm -rf "$TARGET_DIR/.agents" "$TARGET_DIR/.claude"
cp -a "$SCRIPT_DIR/.agents" "$TARGET_DIR/"
cp -a "$SCRIPT_DIR/.claude" "$TARGET_DIR/"

# 2. 按需複製特化規則與動態生成 CLAUDE.md
{
  echo "@AGENTS.md"
  if [[ "$USE_FRONT" == true ]]; then
    cp -a "$SCRIPT_DIR/AGENTS-FRONT.md" "$TARGET_DIR/"
    echo "@AGENTS-FRONT.md"
  fi
  if [[ "$USE_BACK" == true ]]; then
    cp -a "$SCRIPT_DIR/AGENTS-BACK.md" "$TARGET_DIR/"
    echo "@AGENTS-BACK.md"
  fi
  if [[ "$USE_UNITY" == true ]]; then
    cp -a "$SCRIPT_DIR/AGENTS-UNITY.md" "$TARGET_DIR/"
    echo "@AGENTS-UNITY.md"
  fi
} > "$TARGET_DIR/CLAUDE.md"

# 3. 安全追加 .gitignore 排除規則（不覆蓋目標專案現有設定）
GITIGNORE="$TARGET_DIR/.gitignore"
touch "$GITIGNORE"
IGNORE_ENTRIES=(
  "AGENTS*.md"
  "CLAUDE.md"
  "AI-AGENT-WORKFLOW-GUIDE.md"
  ".ai-workflow-version"
  ".agents/"
  ".claude/"
)
for entry in "${IGNORE_ENTRIES[@]}"; do
  if ! grep -qxF "$entry" "$GITIGNORE"; then
    echo "$entry" >> "$GITIGNORE"
  fi
done

# 4. 若目標專案已初始化 Git，自動啟用 commit-msg / pre-commit hooks
if [[ -d "$TARGET_DIR/.git" ]]; then
  git -C "$TARGET_DIR" config core.hooksPath .agents/hooks
  echo "✔ 已於目標專案啟用 Git Hooks (.agents/hooks)"
fi

echo "✔ 完成！工作流已單向同步至 $TARGET_DIR"
