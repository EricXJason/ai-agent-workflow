---
name: git-workflow
description: >-
  當使用者明確下達版控指令（「初始化 git」、「開分支」、「切回 <分支>」、
  「push分支」、「發布到master」、「倒回上一個 commit」、「git 重置化」，
  或舊習慣用詞「push到feature」、「push到master」）時使用。
  僅在提問或討論中提及時不觸發。
---

# Git 版本控制與發布 Skill（GitHub Flow 標準）

一律使用終端機 Git CLI / GitHub CLI 執行，禁止黑箱外掛。採用業界主流 **GitHub Flow**：單一常駐主線 `master` ＋ 短命功能分支（`feature/<名稱>`、`fix/<名稱>`、`chore/<名稱>`）。

> 日常常駐契約（預設無 Git、禁止直接在 `master` 開發、功能分支背景原子 Commit、禁止自主 push、純英文 Commit 格式）已定義於 `AGENTS.md` §4，本 Skill 負責具體的分支操作與發布流水線。

## 0. 指令與防護總覽

| 指令 | 防護 | 行為摘要 |
| :--- | :--- | :--- |
| `初始化 git` | 一次性 | 建私有倉庫與唯一主線 `master`（見 §2） |
| `開分支 <feature/名稱>` | 免確認 | 從最新 `master` 切出短命功能／修復分支（見 §3.1） |
| `切回 <分支名>` | 免確認 | 工作區有變更先在原分支原子 Commit，再 `git checkout` |
| `push分支` *(相容 `push到feature`)* | 免確認 | 同步並推送當前功能分支至遠端（見 §3.2） |
| `發布到master` *(相容 `push到master`)* | 單行確認 | Squash 合併進 `master`、更新 README、推送並自動刪除舊功能分支（見 §3.3） |
| `倒回上一個 commit` | 🛑 確認 | 撤回當前功能分支最近一次本地提交（見 §3.4） |
| `git 重置化` | 🛑 二次確認 | 清除本地 `.git` 並重建 `master`（見 §3.5） |

## 1. 全域守衛
1. **本機資產守衛**：禁止刪除或覆蓋 `AI-AGENT-WORKFLOW-GUIDE.md`、`AGENTS*.md`、`CLAUDE.md`、`.agents/`、`.claude/`、`docs/change-log.md`、`docs/check-list.md`、`docs/development-plan.md`；禁用 `git clean -x`。
2. **衝突不自行解決**：pull / rebase / merge 發生衝突立即中止（`git rebase --abort` 或 `git reset --hard HEAD`），用繁中通報衝突清單等人類裁決。
3. **提交前驗證**：必須先通過該專案技術棧對應的編譯／靜態檢查與受影響範圍測試，且 `git status --short` 無 `.env`、金鑰、憑證，方可提交。
4. **刪除受版控檔案**：使用 `git rm`，並在 `docs/change-log.md` 寫明刪除原因。

## 2. `初始化 git`
1. 已存在 `.git` 則回報現況，不重複初始化。
2. 確認 `.gitignore` 已排除本機 AI 資產（`AI-AGENT-WORKFLOW-GUIDE.md`、`AGENTS*.md`、`CLAUDE.md`、`.agents/`、`.claude/`）、本機文檔（`docs/change-log.md`、`docs/check-list.md`、`docs/development-plan.md`）與 `.env*`（保留 `!.env.example`）。
3. 啟用 Git hooks（`.agents/hooks/` 存在時）：`chmod +x .agents/hooks/* && git config core.hooksPath .agents/hooks`。
4. 遠端倉庫（Agent 直接建立，不要求手動到網頁建）：
   ```bash
   gh auth status
   OWNER=$(gh api user -q .login)
   gh repo view "$OWNER/<專案資料夾名稱>" || gh repo create <專案資料夾名稱> --private
   ```
5. 協定選擇：執行 `ssh -T git@github.com`（輸出含 `successfully authenticated` 則用 SSH URL `git@github.com:<owner>/<repo>.git`，否則用 HTTPS）。
6. 建立主線 `master`：
   ```bash
   git init && git checkout -b master
   git add . && git commit -m "chore: initial baseline commit"
   git remote add origin <REMOTE-URL>
   git push -u origin master
   ```
7. 用繁中回報連線協議（SSH / HTTPS），並提示可接著使用 `開分支 feature/<名稱>` 開始開發。

## 3. 指令 SOP

### 3.1 `開分支 <分支名>`（如 `feature/payment`、`fix/login-error`）
1. 若工作區有未提交變更且當前在功能分支，先在原分支原子 Commit；若誤在 `master` 有未提交變更，直接帶著工作區變更切出新分支再提交。
2. 同步最新 `master` 並切出短命分支：
   ```bash
   git checkout master
   git ls-remote --exit-code --heads origin master >/dev/null && git pull --ff-only origin master
   git checkout -b <分支名>
   ```

### 3.2 `push分支`（推進當前功能分支至遠端備份）
1. 若當前位於 `master`，**立即阻斷**（不可繞過發布檢查直接強推主線；請改用 `發布到master` 或先 `開分支`）。
2. 確保工作區已通過檢查並原子 Commit，接著同步並推送當前分支 `CUR=$(git branch --show-current)`：
   ```bash
   git ls-remote --exit-code --heads origin "$CUR" >/dev/null && git pull --rebase origin "$CUR"
   git push -u origin "$CUR"
   ```
3. `pull --rebase` 衝突時執行 `git rebase --abort` 並用繁中通報衝突清單。

### 3.3 `發布到master`（Squash 合併＋更新 README＋清理短命分支）
1. **狀態校驗**：
   - 確認 `CUR=$(git branch --show-current)` 非 `master`；若在 `master` 則阻斷並回報無功能分支待合併。
   - 確保當前分支工作區乾淨（有變更先通過驗證並原子 Commit）。
   - 執行 `git fetch origin`；若 `origin/master` 存在且 `git rev-list --count HEAD..origin/master` 大於 0，先執行 `git rebase origin/master`（衝突則 `git rebase --abort` 並通報）。
   - 確認 `git rev-list --count master..HEAD` 大於 0（無差異則阻斷）。
2. **備妥繁中 README**：在當前功能分支依 `docs/` 與實體代碼（小型專案無 `docs/` 時依實體代碼）全量更新繁中 `README.md`（若專案結構適用，順序為：Badges → 摘要與體驗連結 → 系統架構圖 → 技術選型與 ADR → 完整 ERD → RESTful API 路由矩陣 → 目錄拓撲 → 環境變數對照表 → 本機建置與測試），並 `git add README.md && git commit -m "docs: align production readme with verified architecture"`（無異動則略過）。
3. **單行確認**：「✅ 功能分支（`<CUR>`）與繁中 README 已就緒。即將 Squash 合併並發布至 `master`，合併後自動刪除舊功能分支，確認？[Y/N]」
4. **原子序列**（記錄 `PRE=$(git rev-parse HEAD)`、`CUR=$(git branch --show-current)`）：
   ```bash
   git checkout master && git pull --ff-only origin master
   git merge --squash "$CUR"
   git commit -m "feat: integrate $CUR into master"
   git push origin master
   ```
   - **失敗處置（`git push origin master` 成功前失敗）**：本機完整回滾 —— `git reset --hard HEAD && git checkout "$CUR" && git reset --hard "$PRE"`，並回報中斷點。
   - **成功後清理短命分支**（`git push origin master` 成功後執行；此階段若失敗禁止回滾 `master`，僅回報狀態）：
     ```bash
     git branch -D "$CUR"
     git ls-remote --exit-code --heads origin "$CUR" >/dev/null && git push origin --delete "$CUR"
     ```
   - 最終乾淨停留在最新 `master`。

### 3.4 `倒回上一個 commit`
1. 確認當前在功能分支且 `git rev-list --count master..HEAD` 大於 0；若位於 `master` 或無可撤回之功能分支獨立提交，立即阻斷：「⚠️ 當前無可安全撤回的功能分支獨立提交，操作已攔截。」
2. 顯示 `git log -1 --oneline` 與 `git status --short`，單行確認：「即將永久捨棄此提交，確認？[Y/N]」
3. 確認後執行 `git reset --hard HEAD~1`（**不加 `git clean -fd`**）。若曾推過遠端功能分支，提醒遠端將與本地分歧，是否 `--force-with-lease` 由人類決定。

### 3.5 `git 重置化`
🛑 二次確認後僅重置本地：移除 `.git`，依 §2 步驟 5 重建 `master`。若遠端已有歷史導致推送被拒，是否覆蓋遠端必須另行詢問人類。
