#!/usr/bin/env bash
# ============================================================================
# ai-agent-workflow 安裝與單向升級腳本
# 用法:
#   ./install.sh <目標專案路徑> [--all | --front | --back | --unity] [選項]
# 規則檔選項:
#   --all         前端 + 後端（等同 --front --back）
#   --front       前端通用規範 AGENTS-FRONT.md
#   --back        後端規範 AGENTS-BACK.md 與 security-baseline Skill
#   --unity       Unity 規範 AGENTS-UNITY.md
#   --ui-admin    後台／管理系統介面預設組合 AGENTS-UI-ADMIN.md（自動連帶 --front）
# 行為選項:
#   --update      升級既有專案；已啟用的規則檔由 CLAUDE.md 的 @ 匯入判斷，不必重填參數
#   --project     目標專案沒有 AGENTS-PROJECT.md 時，建立範本（含規則例外與 commit-scopes）
#   --local-ignore  忽略規則寫入 .git/info/exclude，不修改 .gitignore（不想公開工具名稱時使用）
#   --dry-run     只列出會做的事，不修改任何檔案
# 管理範圍: 只替換本工具管理的檔案（AGENTS*.md、各 Skill 資料夾、hooks、scripts）；
#   專案自己放在 .claude/、.agents/ 內的其他檔案（settings、自訂 Skill）不會被刪除或覆蓋。
# ============================================================================
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() { sed -n '2,22p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; }

if [[ $# -lt 1 || "$1" == "-h" || "$1" == "--help" ]]; then usage; exit 1; fi

TARGET="$(cd "$1" && pwd)"
shift

USE_FRONT=false; USE_BACK=false; USE_UNITY=false; USE_UI_ADMIN=false
IS_UPDATE=false; MAKE_PROJECT=false; LOCAL_IGNORE=false; DRY=false

for arg in "$@"; do
  case "$arg" in
    --all) USE_FRONT=true; USE_BACK=true ;;
    --front) USE_FRONT=true ;;
    --back) USE_BACK=true ;;
    --unity) USE_UNITY=true ;;
    --ui-admin) USE_UI_ADMIN=true ;;
    --update) IS_UPDATE=true ;;
    --project) MAKE_PROJECT=true ;;
    --local-ignore) LOCAL_IGNORE=true ;;
    --dry-run) DRY=true ;;
    *) echo "未知參數: $arg" >&2; usage; exit 1 ;;
  esac
done

if [[ "$TARGET" == "$SRC" ]]; then echo "錯誤：目標專案不能是工作流來源目錄本身。" >&2; exit 1; fi

CHANGED=0

# 執行動作；--dry-run 時什麼都不做（說明文字由呼叫端先行輸出）
act() { if [[ "$DRY" == true ]]; then return 0; else "$@"; fi; }

# 把來源檔案同步到目標；內容相同就略過
sync_file() { # $1=來源 $2=目標
  if [[ -f "$2" ]] && cmp -s "$1" "$2"; then return; fi
  if [[ -f "$2" ]]; then echo "  更新 ${2#"$TARGET"/}"; else echo "  新增 ${2#"$TARGET"/}"; fi
  CHANGED=$((CHANGED+1))
  act mkdir -p "$(dirname "$2")"
  act cp -p "$1" "$2"
}

# 把來源資料夾整個替換到目標（只用於本工具管理的 Skill 資料夾）
sync_dir() { # $1=來源 $2=目標
  if [[ -d "$2" ]] && diff -rq "$1" "$2" >/dev/null 2>&1; then return; fi
  if [[ -d "$2" ]]; then echo "  更新 ${2#"$TARGET"/}/"; else echo "  新增 ${2#"$TARGET"/}/"; fi
  CHANGED=$((CHANGED+1))
  act rm -rf "$2"
  act mkdir -p "$(dirname "$2")"
  act cp -a "$1" "$2"
}

# 在檔案結尾補一行（已存在則略過）
ensure_line() { # $1=檔案 $2=內容
  if [[ -f "$1" ]] && grep -qxF -- "$2" "$1"; then return; fi
  CHANGED=$((CHANGED+1))
  if [[ "$DRY" == true ]]; then echo "  補上 ${1#"$TARGET"/}: $2"; return; fi
  mkdir -p "$(dirname "$1")"
  if [[ -s "$1" && -n "$(tail -c1 "$1")" ]]; then echo >> "$1"; fi
  echo "$2" >> "$1"
}

# ----------------------------------------------------------------------------
# 1. 決定要啟用的規則檔（--update 時從 CLAUDE.md 的 @ 匯入判斷，沒有 CLAUDE.md 才看檔案是否存在）
# ----------------------------------------------------------------------------
if [[ "$IS_UPDATE" == true ]]; then
  if [[ -f "$TARGET/CLAUDE.md" ]]; then
    grep -qx '@AGENTS-FRONT.md' "$TARGET/CLAUDE.md" && USE_FRONT=true || true
    grep -qx '@AGENTS-BACK.md' "$TARGET/CLAUDE.md" && USE_BACK=true || true
    grep -qx '@AGENTS-UNITY.md' "$TARGET/CLAUDE.md" && USE_UNITY=true || true
    grep -qx '@AGENTS-UI-ADMIN.md' "$TARGET/CLAUDE.md" && USE_UI_ADMIN=true || true
  else
    [[ -f "$TARGET/AGENTS-FRONT.md" ]] && USE_FRONT=true || true
    [[ -f "$TARGET/AGENTS-BACK.md" ]] && USE_BACK=true || true
    [[ -f "$TARGET/AGENTS-UNITY.md" ]] && USE_UNITY=true || true
    [[ -f "$TARGET/AGENTS-UI-ADMIN.md" ]] && USE_UI_ADMIN=true || true
  fi
fi
[[ "$USE_UI_ADMIN" == true ]] && USE_FRONT=true

echo "▶ 安裝來源: $SRC (v$(cat "$SRC/VERSION"))"
echo "▶ 目標專案: $TARGET"
[[ "$DRY" == true ]] && echo "▶ 模式: dry-run（不會修改任何檔案）"

# ----------------------------------------------------------------------------
# 2. 通用資產
# ----------------------------------------------------------------------------
sync_file "$SRC/AGENTS.md" "$TARGET/AGENTS.md"
sync_file "$SRC/AI-AGENT-WORKFLOW-GUIDE.md" "$TARGET/AI-AGENT-WORKFLOW-GUIDE.md"
sync_file "$SRC/VERSION" "$TARGET/.ai-workflow-version"

# 本工具管理的項目清單：用來在升級時移除「來源已刪除」的舊項目，同時不碰專案自己的檔案
MANIFEST="$TARGET/.agents/.workflow-manifest"
NEW_ITEMS=""

for d in "$SRC"/.agents/skills/*/; do
  name="$(basename "$d")"
  # 只有後端才需要 security-baseline
  if [[ "$name" == "security-baseline" && "$USE_BACK" != true ]]; then continue; fi
  sync_dir "${d%/}" "$TARGET/.agents/skills/$name"
  NEW_ITEMS="$NEW_ITEMS skills/$name"
done
for f in "$SRC"/.agents/hooks/*; do
  sync_file "$f" "$TARGET/.agents/hooks/$(basename "$f")"
  NEW_ITEMS="$NEW_ITEMS hooks/$(basename "$f")"
done
for f in "$SRC"/.agents/scripts/*; do
  sync_file "$f" "$TARGET/.agents/scripts/$(basename "$f")"
  NEW_ITEMS="$NEW_ITEMS scripts/$(basename "$f")"
done
if [[ "$DRY" != true ]]; then
  chmod +x "$TARGET"/.agents/hooks/* "$TARGET"/.agents/scripts/* 2>/dev/null || true
fi

# 移除舊版管理過、但新版已不存在的項目
if [[ -f "$MANIFEST" ]]; then
  while IFS= read -r item; do
    [[ -z "$item" ]] && continue
    case " $NEW_ITEMS " in *" $item "*) continue ;; esac
    if [[ -e "$TARGET/.agents/$item" ]]; then
      echo "  移除已淘汰的 .agents/$item"
      CHANGED=$((CHANGED+1))
      act rm -rf "$TARGET/.agents/$item"
    fi
  done < "$MANIFEST"
fi
if [[ "$DRY" != true ]]; then
  mkdir -p "$TARGET/.agents"
  printf '%s\n' $NEW_ITEMS > "$MANIFEST"
fi

# .claude/skills 軟連結：已是軟連結就校正；已是專案自己的實體資料夾則不動
if [[ -L "$TARGET/.claude/skills" || ! -e "$TARGET/.claude/skills" ]]; then
  if [[ "$(readlink "$TARGET/.claude/skills" 2>/dev/null || true)" != "../.agents/skills" ]]; then
    echo "  建立 .claude/skills -> ../.agents/skills"
    CHANGED=$((CHANGED+1))
    act mkdir -p "$TARGET/.claude"
    act ln -sfn ../.agents/skills "$TARGET/.claude/skills"
  fi
else
  echo "⚠ .claude/skills 是專案自己的資料夾，已略過軟連結；Claude Code 將讀不到 .agents/skills，請自行合併。" >&2
fi

# ----------------------------------------------------------------------------
# 3. 規則檔與 CLAUDE.md 匯入
# ----------------------------------------------------------------------------
IMPORTS="@AGENTS.md"
pick_spec() { # $1=旗標值 $2=檔名
  if [[ "$1" == true ]]; then
    sync_file "$SRC/$2" "$TARGET/$2"
    IMPORTS="$IMPORTS @$2"
  fi
}
pick_spec "$USE_FRONT" AGENTS-FRONT.md
pick_spec "$USE_UI_ADMIN" AGENTS-UI-ADMIN.md
pick_spec "$USE_BACK" AGENTS-BACK.md
pick_spec "$USE_UNITY" AGENTS-UNITY.md

if [[ "$MAKE_PROJECT" == true && ! -f "$TARGET/AGENTS-PROJECT.md" ]]; then
  sync_file "$SRC/templates/AGENTS-PROJECT.md" "$TARGET/AGENTS-PROJECT.md"
fi
[[ -f "$TARGET/AGENTS-PROJECT.md" ]] && IMPORTS="$IMPORTS @AGENTS-PROJECT.md"

# CLAUDE.md 只補缺少的匯入行，不刪除、不重排專案自己加的內容
for imp in $IMPORTS; do ensure_line "$TARGET/CLAUDE.md" "$imp"; done

# ----------------------------------------------------------------------------
# 4. 忽略規則（.gitignore 或 .git/info/exclude）
# ----------------------------------------------------------------------------
IGNORE_FILE="$TARGET/.gitignore"
if [[ "$LOCAL_IGNORE" == true ]]; then
  if git -C "$TARGET" rev-parse --git-dir >/dev/null 2>&1; then
    IGNORE_FILE="$(git -C "$TARGET" rev-parse --path-format=absolute --git-path info/exclude 2>/dev/null || echo "$TARGET/.git/info/exclude")"
  else
    echo "⚠ 目標專案不是 Git 專案，--local-ignore 無法使用，改寫入 .gitignore。" >&2
  fi
fi
IS_GIT=false
git -C "$TARGET" rev-parse --git-dir >/dev/null 2>&1 && IS_GIT=true
for entry in 'AGENTS*.md' 'CLAUDE.md' 'AI-AGENT-WORKFLOW-GUIDE.md' '.ai-workflow-version' '.agents/' '.claude/' \
             'docs/change-log.md' 'docs/check-list.md' 'docs/development-plan.md'; do
  # [Why]: 已被任一忽略來源（.gitignore、.git/info/exclude、全域設定）涵蓋時不再補寫，
  #        避免把已刻意放在 exclude 的項目重複寫進會公開的 .gitignore
  if [[ "$IS_GIT" == true ]] && git -C "$TARGET" check-ignore -q --no-index "${entry/\*/}" 2>/dev/null; then continue; fi
  ensure_line "$IGNORE_FILE" "$entry"
done

# ----------------------------------------------------------------------------
# 5. Git hooks（已有別的 hooksPath，例如 husky，就不覆蓋）
# ----------------------------------------------------------------------------
if git -C "$TARGET" rev-parse --git-dir >/dev/null 2>&1; then
  current="$(git -C "$TARGET" config --get core.hooksPath || true)"
  if [[ -z "$current" ]]; then
    echo "  啟用 Git hooks (core.hooksPath = .agents/hooks)"
    act git -C "$TARGET" config core.hooksPath .agents/hooks
  elif [[ "$current" != ".agents/hooks" ]]; then
    echo "⚠ 專案已使用其他 hooksPath（${current}），未覆蓋；請手動串接 .agents/hooks/pre-commit 與 commit-msg。" >&2
  fi
fi

if [[ "$CHANGED" -eq 0 ]]; then
  echo "✔ 已是最新，沒有需要變更的項目。"
else
  echo "✔ 完成：$CHANGED 項變更已同步至 $TARGET"
fi
