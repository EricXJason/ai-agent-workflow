#!/usr/bin/env bash
# ============================================================================
# 腳本名稱: check.sh
# 用途: 檢查專案是否違反「可由工具驗證」的規範（規則定義見 AGENTS*.md，代碼 R-xxx 見下方各規則）。
# 用法: .agents/scripts/check.sh [--staged] [--list]
#   預設檢查全專案（git 追蹤的檔案；非 git 專案掃描整個目錄）；--staged 只檢查暫存檔；--list 只列出規則。
# 輸出: ERROR（必須修正）、WARN（需人判斷）；有 ERROR 時結束碼為 1。
# 例外: AGENTS-PROJECT.md 的 `check-ignore:` 列出規則代碼（空白分隔）時，該規則停用；原因寫在「規則例外」。
# 邊界: 只做機械式比對（grep / awk），不判斷設計取捨；相容 macOS 內建的 bash 3.2 與 BSD 工具。
# ============================================================================
set -u

MODE=all
for arg in "$@"; do
  case "$arg" in
    --staged) MODE=staged ;;
    --list) MODE=list ;;
    *) echo "未知參數: $arg" >&2; exit 2 ;;
  esac
done

ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
cd "$ROOT" || exit 2

# ----------------------------------------------------------------------------
# 【規則清單】代碼｜等級｜說明（--list 輸出；新增規則時同步更新這裡）
# ----------------------------------------------------------------------------
RULES='R-G01|ERROR|.env 等機敏檔受版控（.env.example 除外）
R-G02|ERROR|同時存在 package-lock.json 與 pnpm-lock.yaml
R-G03|WARN|程式碼或設定出現 @author 標記
R-G04|WARN|程式檔缺少檔頭摘要註解
R-B01|ERROR|使用 @Autowired
R-B02|ERROR|使用 Lombok @Data
R-B03|ERROR|使用 @ManyToMany
R-B04|ERROR|使用 System.out.print
R-B05|ERROR|使用 ModelMapper
R-B06|ERROR|ddl-auto 不是 none
R-B07|ERROR|機敏設定鍵（secret/password/key/token）帶有非空預設值
R-B08|WARN|機敏設定鍵帶有空預設值
R-B09|ERROR|Repository 的 @Query 不是 nativeQuery
R-B10|WARN|Repository 有未標 @Query 的方法（save/saveAll 除外）
R-B11|ERROR|Controller 直接注入 Repository
R-B12|WARN|Service 注入另一個 Service（Facade 與基礎設施服務請登記例外）
R-B13|WARN|Service 的 public 方法沒有 @Transactional（純計算、寄信可忽略）
R-S01|WARN|連續 4 個以上分支的 else-if 鏈（Java、TypeScript）
R-F01|ERROR|使用瀏覽器原生 confirm/alert
R-F02|WARN|使用原生 type=time / datetime-local
R-F03|WARN|使用 overflow-x: auto|scroll（確認不是表格或整頁）
R-F04|WARN|使用 user-select: none（確認不是可閱讀的內容）
R-F05|ERROR|TypeScript 內出現色碼
R-F06|WARN|使用 outline: none|0（確認有替代焦點樣式）
R-F07|WARN|殘留 console.log / console.debug
R-F08|WARN|使用 toFixed（金額數量應走共用格式化函式）
R-F09|WARN|多個檔案各自監聽 window 的 Esc'
if [ "$MODE" = list ]; then printf '%s\n' "$RULES" | awk -F'|' '{printf "%-6s %-5s %s\n",$1,$2,$3}'; exit 0; fi

# ----------------------------------------------------------------------------
# 【例外清單】讀取 AGENTS-PROJECT.md 的 check-ignore: 行
# ----------------------------------------------------------------------------
IGNORED=" "
if [ -f AGENTS-PROJECT.md ]; then
  IGNORED=" $(sed -nE 's/^check-ignore:[[:space:]]*//p' AGENTS-PROJECT.md | head -1) "
fi

# ----------------------------------------------------------------------------
# 【檔案清單】排除第三方、建置產物與工作流自身
# ----------------------------------------------------------------------------
if [ "$MODE" = staged ]; then
  LIST=$(git diff --cached --name-only --diff-filter=ACMR)
elif git rev-parse --git-dir >/dev/null 2>&1; then
  LIST=$(git ls-files)
else
  LIST=$(find . -type f | sed 's|^\./||')
fi
FILES=$(printf '%s\n' "$LIST" | grep -vE '(^|/)(node_modules|dist|build|target|\.angular|coverage|\.agents|\.claude)/|(^|/)(pnpm-lock\.yaml|package-lock\.json)$|\.(min\.js|map|svg|png|jpg|woff2?|ttf)$' || true)

ERRORS=0
WARNS=0

# 結果一律寫入暫存檔（逐檔掃描在子 shell 內進行，無法直接累計計數）
TMP=$(mktemp)
trap 'rm -f "$TMP" "$TMP.out"' EXIT

# 寫入一筆結果（規則在例外清單內時略過）
report() { # $1=規則代碼 $2=等級 $3=位置 $4=說明
  case "$IGNORED" in *" $1 "*) return ;; esac
  echo "$2 $1 $3 $4" >> "$TMP"
}

# 取出符合副檔名的檔案
pick() { printf '%s\n' "$FILES" | grep -E "$1" || true; }

# 以 grep 批次找出符合 pattern 的非註解行
scan() { # $1=代碼 $2=等級 $3=檔名regex $4=排除檔名regex $5=pattern(ERE) $6=說明 [$7=額外排除行regex] [$8=grep旗標]
  local list
  list=$(pick "$3")
  if [ -n "$4" ]; then list=$(printf '%s\n' "$list" | grep -vE "$4" || true); fi
  [ -n "$list" ] || return 0
  printf '%s\n' "$list" | tr '\n' '\0' | xargs -0 grep -nH${8:-E} -- "$5" 2>/dev/null \
    | grep -vE '^[^:]+:[0-9]+:[[:space:]]*(\*|//|/\*|#|<!--)' \
    | { if [ -n "${7:-}" ]; then grep -vE -- "$7" || true; else cat; fi; } \
    | while IFS= read -r hit; do
        rest=${hit#*:}
        report "$1" "$2" "${hit%%:*}:${rest%%:*}" "$6"
      done
}

TEST_RE='(^|/)(test|tests|__tests__)/|\.(spec|test)\.[jt]sx?$|(Test|IT)\.java$'

# ---- 通用 ----
for f in $(printf '%s\n' "$LIST" | grep -E '(^|/)\.env($|\.)' | grep -vE '\.env\.(example|sample|template)$' || true); do
  report R-G01 ERROR "$f" "機敏檔不得入版控"
done
if [ -f package-lock.json ] && [ -f pnpm-lock.yaml ]; then report R-G02 ERROR "package-lock.json" "禁止同時保留兩種 lock 檔"; fi
for d in $(find . -maxdepth 3 -name package-lock.json -not -path '*/node_modules/*' 2>/dev/null | sed 's|/package-lock.json||'); do
  [ -f "$d/pnpm-lock.yaml" ] && report R-G02 ERROR "$d/package-lock.json" "禁止同時保留兩種 lock 檔"
done
scan R-G03 WARN '\.(java|ts|tsx|js|scss|css|html|sql|properties|ya?ml)$' '' '@author\b' "只允許在根目錄 README.md 載明作者"

# 檔頭：前 12 行內需要有註解起始符號（html 看第一行）
for f in $(pick '\.(java|ts|tsx)$'); do
  [ -f "$f" ] || continue
  head -12 "$f" | grep -qE '/\*|^[[:space:]]*//' || report R-G04 WARN "$f:1" "缺少檔頭摘要註解"
done
for f in $(pick '\.html$' | grep -vE '(^|/)index\.html$' || true); do
  [ -f "$f" ] || continue
  head -1 "$f" | grep -q '<!--' || report R-G04 WARN "$f:1" "缺少檔頭摘要註解"
done

# ---- 後端 ----
scan R-B01 ERROR '\.java$' '' '@Autowired' "禁止欄位注入，改用建構子注入"
scan R-B02 ERROR '\.java$' '' '@Data\b' "禁止 @Data"
scan R-B03 ERROR '\.java$' '' '@ManyToMany' "多對多必須拆為中介實體"
scan R-B04 ERROR '\.java$' "$TEST_RE" 'System\.out\.print' "禁止 System.out，改用 @Slf4j"
scan R-B05 ERROR '\.java$' '' 'ModelMapper' "禁止執行期反射映射庫"
scan R-B06 ERROR '(application.*\.(properties|ya?ml))$' '' 'ddl-auto[[:space:]]*[=:][[:space:]]*(update|create|create-drop|validate)' "ddl-auto 必須為 none"
SENS='\$\{[A-Za-z0-9_.-]*(secret|password|passwd|key|token)[A-Za-z0-9_.-]*:'
scan R-B07 ERROR '\.(java|properties|ya?ml)$' "$TEST_RE|expiration|ttl|timeout|-ms" "${SENS}[^}]+\}" "機敏設定不得有預設值" '' iE
scan R-B08 WARN '\.(java|properties|ya?ml)$' "$TEST_RE|expiration|ttl|timeout|-ms" "${SENS}\}" "機敏設定帶有空預設值，確認是否為選用功能" '' iE

# Repository：@Query 必須 nativeQuery，且每個方法都應有 @Query
for f in $(pick 'Repository\.java$'); do
  [ -f "$f" ] || continue
  awk -v F="$f" '
    function out(code, lvl, n, msg) { printf "%s %s %s:%d %s\n", lvl, code, F, n, msg }
    { line=$0 }
    inq { buf = buf line; n2=gsub(/\(/,"(",line); c2=gsub(/\)/,")",line); depth += n2 - c2
          if (depth <= 0) { inq=0; if (buf !~ /nativeQuery[ ]*=[ ]*true/) out("R-B09","ERROR",qline,"@Query 必須使用 nativeQuery = true"); pending=1 }
          next }
    line ~ /@Query[ ]*\(/ { qline=NR; buf=line; tmp=line; o=gsub(/\(/,"(",tmp); c=gsub(/\)/,")",tmp); depth=o-c
          if (depth <= 0) { if (buf !~ /nativeQuery[ ]*=[ ]*true/) out("R-B09","ERROR",qline,"@Query 必須使用 nativeQuery = true"); pending=1 } else { inq=1 }
          next }
    line ~ /^[ \t]*(\/\/|\*|\/\*)/ { next }
    line ~ /^[ \t]*@/ { next }
    line ~ /;[ \t]*$/ {
      if (pending) { pending=0; next }
      if (match(line, /[A-Za-z_][A-Za-z0-9_]*\(/)) {
        name=substr(line, RSTART, RLENGTH-1)
        if (name != "save" && name != "saveAll" && name != "flush") out("R-B10","WARN",NR,"方法 " name " 未使用 @Query")
      }
    }' "$f" >> "$TMP"
done

# Controller 不得注入 Repository
for f in $(pick 'Controller\.java$'); do
  [ -f "$f" ] || continue
  grep -nE 'private final [A-Za-z0-9_]*Repository ' "$f" | while IFS= read -r l; do report R-B11 ERROR "$f:${l%%:*}" "Controller 不得注入 Repository"; done
done

# Service 之間互相注入（Facade 不在此限）
for f in $(pick 'Service\.java$'); do
  [ -f "$f" ] || continue
  grep -nE 'private final [A-Za-z0-9_]*Service ' "$f" | while IFS= read -r l; do report R-B12 WARN "$f:${l%%:*}" "Service 注入另一個 Service"; done
done

# Service public 方法需有 @Transactional
for f in $(pick 'Service\.java$' | grep -vE "$TEST_RE"); do
  [ -f "$f" ] || continue
  awk -v F="$f" '
    /^[ \t]*\*\// || /^[ \t]*$/ { ann=""; next }
    /^[ \t]*@/ { ann = ann $0; next }
    /^    public [^=]*\(/ && !/ class / && !/ interface / && !/ enum / && !/ record / {
      if (ann !~ /@Transactional/ && ann !~ /@Override/) { match($0, /[A-Za-z_][A-Za-z0-9_]*\(/); printf "WARN R-B13 %s:%d %s 未標註 @Transactional\n", F, NR, substr($0, RSTART, RLENGTH-1) }
      ann=""; next }
    { ann="" }' "$f" >> "$TMP"
done

# else-if 鏈長度（同一縮排連續 3 個以上 else if，即 4 個以上分支）
for f in $(pick '\.(java|ts|tsx)$' | grep -vE "$TEST_RE"); do
  [ -f "$f" ] || continue
  awk -v F="$f" '
    { match($0, /^[ \t]*/); ind=RLENGTH }
    /\}[ \t]*else if[ \t]*\(/ { if (ind == cind) cnt++; else { cind=ind; cnt=1 }
        if (cnt == 3) printf "WARN R-S01 %s:%d 連續 4 個以上分支的 else-if 鏈，請改用 Map 或 switch\n", F, NR; next }
    /^[ \t]*$/ { next }
    { if (ind < cind) { cnt=0; cind=-1 } }' "$f" >> "$TMP"
done

# ---- 前端 ----
scan R-F01 ERROR '\.(ts|tsx|js|vue)$' "$TEST_RE" '(window\.)?(^|[^A-Za-z0-9_.$])(confirm|alert)\(' "禁止原生 confirm/alert，改用共用確認服務" '(public|private|protected|function|async|static)[[:space:]]|[A-Za-z]+[[:space:]]+(confirm|alert)\('
scan R-F02 WARN '\.(html|tsx|vue)$' '' 'type="(time|datetime-local)"' "原生時間欄位會依語系顯示上午／下午，請改用共用選擇元件"
scan R-F03 WARN '\.(scss|css)$' '' 'overflow(-x)?:[[:space:]]*(auto|scroll)' "確認不是造成表格或整頁水平捲動"
scan R-F04 WARN '\.(scss|css|html)$' '' 'user-select:[[:space:]]*none|select-none' "確認不是可閱讀的內容"
scan R-F05 ERROR '\.(ts|tsx)$' "$TEST_RE" "['\"]#[0-9a-fA-F]{3,8}['\"]|rgba?\\(|hsla?\\(" "TS 不得出現色碼，改用 CSS 變數"
scan R-F06 WARN '\.(scss|css)$' '' 'outline:[[:space:]]*(none|0)\b' "確認有替代的焦點樣式"
scan R-F07 WARN '\.(ts|tsx|js|vue)$' "$TEST_RE" 'console\.(log|debug)\(' "移除除錯輸出"
scan R-F08 WARN '\.(ts|tsx|html)$' "$TEST_RE" '\.toFixed\(' "金額與數量改用共用格式化函式"

TS_FILES=$(pick '\.(ts|tsx)$' | grep -vE "$TEST_RE" || true)
ESC_FILES=""
if [ -n "$TS_FILES" ]; then
  # shellcheck disable=SC2086
  KEY_FILES=$(grep -lE "window:keydown" $TS_FILES 2>/dev/null || true)
  # shellcheck disable=SC2086
  [ -n "$KEY_FILES" ] && ESC_FILES=$(grep -lE "Escape|'Esc'" $KEY_FILES 2>/dev/null || true)
fi
if [ "$(printf '%s\n' "$ESC_FILES" | grep -c .)" -gt 1 ]; then
  for f in $ESC_FILES; do report R-F09 WARN "$f:1" "多個檔案各自監聽 window 的 Esc，一次按鍵可能關閉多層"; done
fi

# ----------------------------------------------------------------------------
# 【彙整輸出】去重、排序，並依 ERROR 數決定結束碼
# ----------------------------------------------------------------------------
if [ -s "$TMP" ]; then
  sort -u "$TMP" | while IFS= read -r l; do
    code=$(printf '%s' "$l" | awk '{print $2}')
    case "$IGNORED" in *" $code "*) continue ;; esac
    echo "$l"
  done > "$TMP.out"
  cat "$TMP.out"
  ERRORS=$(grep -c '^ERROR' "$TMP.out" || true)
  WARNS=$(grep -c '^WARN' "$TMP.out" || true)
  rm -f "$TMP.out"
fi
echo "—— 檢查完成：ERROR ${ERRORS} / WARN ${WARNS} / 檔案 $(printf '%s\n' "$FILES" | grep -c .) 個"
[ "$ERRORS" -eq 0 ]
