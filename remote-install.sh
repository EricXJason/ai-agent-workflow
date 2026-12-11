#!/usr/bin/env bash
# ============================================================================
# ai-agent-workflow 遠端安裝與更新腳本（從 GitHub 抓取指定版本）
# 用法:
#   安裝:  curl -fsSL https://raw.githubusercontent.com/EricXJason/ai-agent-workflow/<版本>/remote-install.sh | bash -s -- --all
#   更新:  curl -fsSL https://raw.githubusercontent.com/EricXJason/ai-agent-workflow/<版本>/remote-install.sh | bash -s -- --update
#   指定路徑: bash remote-install.sh "/path/to/project" --all
# 版本: <版本> 建議填標籤（例如 v1.3.1）；腳本預設抓取與網址相同的標籤，沒有指定時才抓 master。
#   也可用環境變數 AI_WORKFLOW_REF=<標籤或分支> 指定；AI_WORKFLOW_REPO 可換成自己的 fork。
# 邊界: 會印出實際抓取的提交雜湊；其餘參數原樣交給 install.sh（見其說明）。
# ============================================================================
set -euo pipefail

REPO_URL="${AI_WORKFLOW_REPO:-https://github.com/EricXJason/ai-agent-workflow.git}"
REF="${AI_WORKFLOW_REF:-master}"

TARGET_DIR="$(pwd)"
PASS_ARGS=()

if [[ $# -gt 0 && "${1:-}" != --* ]]; then
  TARGET_DIR="$(cd "$1" && pwd)"
  shift
fi

while [[ $# -gt 0 ]]; do
  case "$1" in
    --ref) REF="${2:?--ref 需要指定標籤或分支}"; shift 2 ;;
    *) PASS_ARGS+=("$1"); shift ;;
  esac
done

if ! command -v git >/dev/null 2>&1; then
  echo "錯誤：找不到 git 指令，請先安裝 Git。" >&2
  exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "▶ 正在從 GitHub 抓取工作流 ($REPO_URL @ $REF)..."
git clone --depth 1 --branch "$REF" --quiet "$REPO_URL" "$TMP_DIR/repo"
echo "▶ 實際版本: $(git -C "$TMP_DIR/repo" rev-parse --short HEAD)"

bash "$TMP_DIR/repo/install.sh" "$TARGET_DIR" ${PASS_ARGS[@]+"${PASS_ARGS[@]}"}
