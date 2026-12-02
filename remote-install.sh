#!/usr/bin/env bash
# ============================================================================
# ai-agent-workflow 遠端一鍵安裝與更新腳本（從 GitHub 抓取最新版）
# 用法：
#   安裝最新：curl -fsSL https://raw.githubusercontent.com/EricXJason/ai-agent-workflow/master/remote-install.sh | bash -s -- --all
#   更新舊案：curl -fsSL https://raw.githubusercontent.com/EricXJason/ai-agent-workflow/master/remote-install.sh | bash -s -- --update
#   指定路徑：bash remote-install.sh "/path/to/project" --all
# ============================================================================
set -euo pipefail

REPO_URL="${AI_WORKFLOW_REPO:-https://github.com/EricXJason/ai-agent-workflow.git}"
BRANCH="${AI_WORKFLOW_BRANCH:-master}"

TARGET_DIR="$(pwd)"
PASS_ARGS=()

if [[ $# -gt 0 && "${1:-}" != --* ]]; then
  TARGET_DIR="$(cd "$1" && pwd)"
  shift
fi

for arg in "$@"; do
  PASS_ARGS+=("$arg")
done

if ! command -v git >/dev/null 2>&1; then
  echo "錯誤：找不到 git 指令，請先安裝 Git。" >&2
  exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "▶ 正在從 GitHub 抓取最新工作流 ($REPO_URL @ $BRANCH)..."
git clone --depth 1 --branch "$BRANCH" --quiet "$REPO_URL" "$TMP_DIR/repo"

bash "$TMP_DIR/repo/install.sh" "$TARGET_DIR" "${PASS_ARGS[@]}"
