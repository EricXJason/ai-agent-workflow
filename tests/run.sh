#!/usr/bin/env bash
# ============================================================================
# 腳本名稱: tests/run.sh
# 用途: 工作流自身的回歸測試：安裝腳本、Git hooks、規範檢查腳本。
# 執行: bash tests/run.sh      （全部在暫存目錄進行，不會修改任何真實專案）
# 邊界: remote-install.sh 的測試需要乾淨的工作樹（它抓的是已提交的內容），否則自動略過。
# ============================================================================
set -uo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
PASS=0; FAIL=0

ok()   { PASS=$((PASS+1)); echo "  ✔ $1"; }
bad()  { FAIL=$((FAIL+1)); echo "  ✘ $1"; }
check() { # $1=說明 $2...=條件指令
  local msg="$1"; shift
  if "$@" >/dev/null 2>&1; then ok "$msg"; else bad "$msg"; fi
}
check_not() { local msg="$1"; shift; if "$@" >/dev/null 2>&1; then bad "$msg"; else ok "$msg"; fi; }

new_repo() { # 建立一個空的 git 專案並回傳路徑
  local d="$WORK/$1"; mkdir -p "$d"; git -C "$d" init -q; git -C "$d" config user.email t@example.com; git -C "$d" config user.name tester
  echo "$d"
}

echo "▶ 安裝腳本"
P=$(new_repo fresh)
bash "$SRC/install.sh" "$P" --all >/dev/null
check "安裝 --all：產生 AGENTS.md、前端與後端規範" bash -c "[ -f '$P/AGENTS.md' ] && [ -f '$P/AGENTS-FRONT.md' ] && [ -f '$P/AGENTS-BACK.md' ]"
check_not "--all 不安裝後台介面組合與 Unity 規範" bash -c "[ -f '$P/AGENTS-UI-ADMIN.md' ] || [ -f '$P/AGENTS-UNITY.md' ]"
check "CLAUDE.md 匯入對應規範" bash -c "grep -qx '@AGENTS-FRONT.md' '$P/CLAUDE.md' && grep -qx '@AGENTS-BACK.md' '$P/CLAUDE.md'"
check "後端專案安裝 security-baseline" test -d "$P/.agents/skills/security-baseline"
check ".claude/skills 指向 ../.agents/skills" bash -c "[ \"\$(readlink '$P/.claude/skills')\" = '../.agents/skills' ]"
check "hooks 與檢查腳本可執行" bash -c "[ -x '$P/.agents/hooks/pre-commit' ] && [ -x '$P/.agents/hooks/commit-msg' ] && [ -x '$P/.agents/scripts/check.sh' ]"
check "git 啟用 core.hooksPath" bash -c "[ \"\$(git -C '$P' config core.hooksPath)\" = '.agents/hooks' ]"
check ".gitignore 含 AI 資產與本機文檔" bash -c "grep -qxF 'AGENTS*.md' '$P/.gitignore' && grep -qxF '.claude/' '$P/.gitignore' && grep -qxF 'docs/change-log.md' '$P/.gitignore'"
OUT=$(bash "$SRC/install.sh" "$P" --update)
check "再次 --update 且沒有變更時回報已是最新" bash -c "echo '$OUT' | grep -q '已是最新'"

echo "▶ 升級不破壞專案自己的檔案"
P=$(new_repo keep)
mkdir -p "$P/.claude" "$P/.agents/skills/my-custom"
echo '{"permissions":{}}' > "$P/.claude/settings.json"
echo 'mine' > "$P/.agents/skills/my-custom/SKILL.md"
printf '@AGENTS.md\n@AGENTS-FRONT.md\n自訂一行\n' > "$P/CLAUDE.md"
echo 'stale' > "$P/AGENTS-UNITY.md"
bash "$SRC/install.sh" "$P" --update >/dev/null
check ".claude/settings.json 保留" test -f "$P/.claude/settings.json"
check "專案自訂 Skill 保留" test -f "$P/.agents/skills/my-custom/SKILL.md"
check "CLAUDE.md 的自訂內容保留" grep -qx '自訂一行' "$P/CLAUDE.md"
check_not "只存在檔案、未匯入的 Unity 規範不會被啟用" grep -q 'AGENTS-UNITY' "$P/CLAUDE.md"
check "--update 依 CLAUDE.md 匯入更新前端規範" test -f "$P/AGENTS-FRONT.md"
check_not "沒有匯入後端時不安裝後端規範與資安 Skill" bash -c "[ -f '$P/AGENTS-BACK.md' ] || [ -d '$P/.agents/skills/security-baseline' ]"

echo "▶ 淘汰項目清理"
P=$(new_repo stale)
bash "$SRC/install.sh" "$P" --front >/dev/null
mkdir -p "$P/.agents/skills/old-skill"; echo x > "$P/.agents/skills/old-skill/SKILL.md"
echo 'skills/old-skill' >> "$P/.agents/.workflow-manifest"
bash "$SRC/install.sh" "$P" --update >/dev/null
check_not "manifest 內、來源已不存在的 Skill 會被移除" test -d "$P/.agents/skills/old-skill"
mkdir -p "$P/.agents/skills/not-managed"; echo x > "$P/.agents/skills/not-managed/SKILL.md"
bash "$SRC/install.sh" "$P" --update >/dev/null
check "不在 manifest 內的資料夾不會被動" test -d "$P/.agents/skills/not-managed"

echo "▶ 安裝選項"
P=$(new_repo admin)
bash "$SRC/install.sh" "$P" --ui-admin --project >/dev/null
check "--ui-admin 連帶安裝前端規範與介面組合" bash -c "[ -f '$P/AGENTS-UI-ADMIN.md' ] && [ -f '$P/AGENTS-FRONT.md' ]"
check "--project 建立範本並匯入" bash -c "[ -f '$P/AGENTS-PROJECT.md' ] && grep -qx '@AGENTS-PROJECT.md' '$P/CLAUDE.md'"
echo '自己的內容' > "$P/AGENTS-PROJECT.md"
bash "$SRC/install.sh" "$P" --update --project >/dev/null
check "已有 AGENTS-PROJECT.md 時不覆蓋" grep -qx '自己的內容' "$P/AGENTS-PROJECT.md"
P=$(new_repo localignore)
echo 'node_modules/' > "$P/.gitignore"
bash "$SRC/install.sh" "$P" --front --local-ignore >/dev/null
check_not "--local-ignore 不修改 .gitignore" grep -q 'AGENTS' "$P/.gitignore"
check "--local-ignore 寫入 .git/info/exclude" grep -qxF 'AGENTS*.md' "$P/.git/info/exclude"
P=$(new_repo dry)
OUT=$(bash "$SRC/install.sh" "$P" --all --dry-run)
check_not "--dry-run 不建立任何檔案" bash -c "[ -e '$P/AGENTS.md' ] || [ -e '$P/.agents' ]"
check "--dry-run 有列出動作" bash -c "echo '$OUT' | grep -q '新增 AGENTS.md'"
P=$(new_repo hooks_other)
git -C "$P" config core.hooksPath .husky
check "已有其他 hooksPath 時安裝仍正常完成" bash "$SRC/install.sh" "$P" --front
check "已有其他 hooksPath 時不覆蓋" bash -c "[ \"\$(git -C '$P' config core.hooksPath)\" = '.husky' ]"
check_not "拒絕以工作流來源目錄當目標" bash "$SRC/install.sh" "$SRC" --front

P=$(new_repo split-ignore)
printf 'docs/change-log.md\ndocs/check-list.md\ndocs/development-plan.md\n' >> "$P/.git/info/exclude"
bash "$SRC/install.sh" "$P" --front >/dev/null
check_not "已由 .git/info/exclude 忽略的項目不重複寫進 .gitignore" grep -qxF 'docs/change-log.md' "$P/.gitignore"
check "其他未忽略的項目仍寫入 .gitignore" grep -qxF 'CLAUDE.md' "$P/.gitignore"

echo "▶ commit-msg hook"
CM="$SRC/.agents/hooks/commit-msg"
msg_ok()  { printf '%s\n' "$2" > "$WORK/msg"; if bash "$CM" "$WORK/msg" >/dev/null 2>&1; then ok "$1"; else bad "$1"; fi; }
msg_bad() { printf '%s\n' "$2" > "$WORK/msg"; if bash "$CM" "$WORK/msg" >/dev/null 2>&1; then bad "$1"; else ok "$1"; fi; }
msg_ok  "合格訊息" "feat(pos): add transaction search"
msg_ok  "省略 scope" "fix: handle empty cart"
msg_ok  "Merge 訊息放行" "Merge branch 'x' into master"
msg_bad "type 不在清單" "update: change things"
msg_bad "描述大寫開頭" "feat: Add thing"
msg_bad "句尾句號" "feat: add thing."
msg_bad "含中文" "feat: 新增功能"
msg_bad "AI 署名" "$(printf 'feat: add thing\n\nCo-Authored-By: Claude <noreply@anthropic.com>')"
msg_bad "產生標記" "$(printf 'feat: add thing\n\n🤖 Generated with Claude Code')"
P=$(new_repo scopes)
printf 'commit-scopes: pos inventory\n' > "$P/AGENTS-PROJECT.md"
printf 'feat(billing): add thing\n' > "$WORK/msg"
check_not "scope 不在清單內被擋" bash -c "cd '$P' && bash '$CM' '$WORK/msg'"
printf 'feat(pos): add thing\n' > "$WORK/msg"
check "scope 在清單內放行" bash -c "cd '$P' && bash '$CM' '$WORK/msg'"

echo "▶ pre-commit hook"
PC="$SRC/.agents/hooks/pre-commit"
stage_and_run() { # $1=說明 $2=預期(pass|block) $3=檔名 $4=內容
  local d; d=$(new_repo "pc_$RANDOM")
  mkdir -p "$d/$(dirname "$3")"; printf '%s\n' "$4" > "$d/$3"
  git -C "$d" add -f "$3"
  if (cd "$d" && bash "$PC" >/dev/null 2>&1); then r=pass; else r=block; fi
  if [ "$r" = "$2" ]; then ok "$1"; else bad "$1（實際 ${r}）"; fi
}
stage_and_run ".env 被擋" block ".env" "A=1"
stage_and_run ".env.example 放行" pass ".env.example" "JWT_SECRET="
stage_and_run "私鑰檔被擋" block "deploy/id_rsa" "x"
stage_and_run "私鑰標頭被擋" block "a.txt" "-----BEGIN RSA PRIVATE KEY-----"
stage_and_run "GitHub token 被擋" block "a.txt" "t=ghp_abcdefghijklmnopqrstuvwxyz0123456789"
stage_and_run "寫死的密碼指派被擋" block "app.properties" "db.password=Sup3rSecretValue99"
stage_and_run "環境變數引用放行" pass "app.properties" "db.password=\${DB_PASSWORD}"
stage_and_run "短數值設定放行" pass "app.properties" "jwt.access-token-expiration-ms=900000"
stage_and_run "程式碼的變數賦值不誤判" pass "src/A.java" 'this.accessTokenExpirationMs = accessTokenExpirationMsFromConfig;'
stage_and_run "程式碼寫死的密碼字面值被擋" block "src/A.java" 'String apiKey = "Zk39sdf8723hsdf89234hsdf";'
stage_and_run "測試目錄的假值放行" pass "src/test/A.java" 'String secret = "unit-test-secret-key-0123456789";'
stage_and_run "allow-secret 標記放行" pass "t.java" 'String password = "test-value-0000000000"; // allow-secret'
stage_and_run "AGENTS.md 被擋" block "AGENTS.md" "x"
stage_and_run ".agents/ 被擋" block ".agents/x.sh" "x"
stage_and_run "一般檔案放行" pass "src/a.txt" "hello"

echo "▶ check.sh 規範檢查"
CK="$SRC/.agents/scripts/check.sh"
P=$(new_repo fixture)
mkdir -p "$P/src/main/java/app/controller" "$P/src/main/java/app/repository" "$P/src/main/java/app/service" "$P/src/main/resources" "$P/web/src"
cat > "$P/src/main/java/app/controller/UserController.java" <<'J'
/** 檔頭 */
package app.controller;
class UserController {
    private final UserRepository userRepository;
}
J
cat > "$P/src/main/java/app/service/UserService.java" <<'J'
/** 檔頭 */
package app.service;
@Data
class UserService {
    @Autowired private OtherService other;
    private final OtherService another;
    public void run() { System.out.println("x"); }
}
J
cat > "$P/src/main/java/app/repository/UserRepository.java" <<'J'
/** 檔頭 */
package app.repository;
interface UserRepository {
    @Query(value = "SELECT 1")
    int one();
    int two();
    void save(Object o);
}
J
printf 'spring.jpa.hibernate.ddl-auto=update\napp.jwt.secret=${JWT_SECRET:abc}\n' > "$P/src/main/resources/application.properties"
printf '/** 檔頭 */\nconst c = "#ff0000";\nconfirm("x");\nif (a) {\n} else if (b) {\n} else if (c) {\n} else if (d) {\n}\n' > "$P/web/src/a.ts"
printf '.a { user-select: none; overflow-x: auto; outline: none; }\n' > "$P/web/src/a.scss"
printf '<input type="time">\n' > "$P/web/src/a.html"
git -C "$P" add -A
OUT=$(cd "$P" && bash "$CK" 2>&1); RC=$?
check "有 ERROR 時結束碼為 1" test "$RC" -eq 1
for code in R-B01 R-B02 R-B04 R-B06 R-B07 R-B09 R-B10 R-B11 R-B12 R-F01 R-F05 R-F02 R-F03 R-F04 R-F06 R-S01 R-G04; do
  check "偵測到 $code" bash -c "echo \"\$1\" | grep -q '$code'" _ "$OUT"
done
check_not "save 方法不被誤判為缺少 @Query" bash -c "echo \"\$1\" | grep -q 'R-B10.*save'" _ "$OUT"
printf 'check-ignore: R-B01 R-B02\n' > "$P/AGENTS-PROJECT.md"
OUT=$(cd "$P" && bash "$CK" 2>&1)
check_not "check-ignore 停用指定規則" bash -c "echo \"\$1\" | grep -qE 'R-B01|R-B02'" _ "$OUT"
check "check-ignore 不影響其他規則" bash -c "echo \"\$1\" | grep -q 'R-B04'" _ "$OUT"
check "--list 列出規則" bash -c "bash '$CK' --list | grep -q R-F09"
P=$(new_repo clean)
printf '/** 檔頭 */\nclass A {}\n' > "$P/A.java"; git -C "$P" add -A
check "乾淨專案結束碼為 0" bash -c "cd '$P' && bash '$CK'"

echo "▶ 文件一致性（SSOT）"
MISSING=""
for d in "$SRC"/.agents/skills/*/; do
  n=$(basename "$d")
  grep -q "\`$n\`" "$SRC/AI-AGENT-WORKFLOW-GUIDE.md" || MISSING="$MISSING $n"
done
if [ -z "$MISSING" ]; then ok "每個 Skill 都列在操作手冊的指令速查表"; else bad "操作手冊缺少 Skill:${MISSING}"; fi
for d in "$SRC"/.agents/skills/*/; do
  n=$(basename "$d")
  head -5 "$d/SKILL.md" | grep -qx "name: $n" || { bad "Skill ${n} 的 SKILL.md name 與資料夾不一致"; continue; }
done
ok "SKILL.md 的 name 與資料夾名稱一致"
check_not "常駐規範不寫死 master 分支（主線定義行除外）" bash -c "grep -n 'master' '$SRC/AGENTS.md' '$SRC/AGENTS-FRONT.md' '$SRC/AGENTS-BACK.md' '$SRC/AGENTS-UNITY.md' '$SRC/AGENTS-UI-ADMIN.md' | grep -v '主線'"
check "VERSION 與 CHANGELOG 最新版本一致" bash -c "grep -m1 '^## v' '$SRC/CHANGELOG.md' | grep -qF \"v\$(cat '$SRC/VERSION')\""
check "README 版本徽章與 VERSION 一致" bash -c "grep -qF \"version-v\$(cat '$SRC/VERSION')\" '$SRC/README.md'"

echo "▶ remote-install.sh"
if [ -z "$(git -C "$SRC" status --porcelain 2>/dev/null)" ] && git -C "$SRC" rev-parse HEAD >/dev/null 2>&1; then
  P=$(new_repo remote)
  # [Why]: CI 以標籤觸發時是 detached HEAD，沒有目前分支，改用指向 HEAD 的標籤
  REF=$(git -C "$SRC" branch --show-current)
  [ -z "$REF" ] && REF=$(git -C "$SRC" describe --tags --exact-match HEAD 2>/dev/null)
  if [ -z "$REF" ]; then
    echo "  - HEAD 沒有分支也沒有標籤，略過"
  else
    if AI_WORKFLOW_REPO="file://$SRC" AI_WORKFLOW_REF="$REF" bash "$SRC/remote-install.sh" "$P" --front >/dev/null 2>&1; then ok "從指定版本安裝（${REF}）"; else bad "從指定版本安裝（${REF}）"; fi
    check "遠端安裝後產生規範檔" test -f "$P/AGENTS-FRONT.md"
  fi
else
  echo "  - 工作樹有未提交的變更，略過（先 commit 再測）"
fi

echo
echo "結果：通過 ${PASS} / 失敗 ${FAIL}"
[ "$FAIL" -eq 0 ]
