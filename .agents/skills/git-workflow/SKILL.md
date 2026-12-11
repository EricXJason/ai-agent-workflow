---
name: git-workflow
description: >-
  當使用者明確下達版控指令（「初始化 git」、「開分支」、「切回 <分支>」、
  「push分支」、「發布到主線」（相容「發布到master」、「發布到main」、「push到master」）、
  「倒回上一個 commit」、「git 重置化」、「整理成單一提交」，或舊習慣用詞「push到feature」）時使用。
  僅在提問或討論中提及時不觸發。
---

# Git 版本控制與發布 Skill（GitHub Flow 標準）

一律使用終端機 Git CLI / GitHub CLI 執行，禁止黑箱外掛。採用業界主流 **GitHub Flow**：單一常駐主線（`main` 或 `master`，判斷方式見 §0.1）＋ 短命功能分支（`feature/<名稱>`、`fix/<名稱>`、`chore/<名稱>`）。

> 日常常駐契約（預設無 Git、主線定義、禁止直接在主線開發、功能分支原子 Commit、禁止自主 push、純英文 Commit 格式）已定義於 `AGENTS.md` §4，本 Skill 負責具體的分支操作與發布流水線。

## 0. 指令與防護總覽

| 指令 | 防護 | 行為摘要 |
| :--- | :--- | :--- |
| `初始化 git` | 一次性 | 建私有倉庫與主線（見 §2） |
| `開分支 <feature/名稱>` | 免確認 | 從最新主線切出短命功能／修復分支（見 §3.1） |
| `切回 <分支名>` | 免確認 | 工作區有變更先在原分支原子 Commit，再 `git checkout` |
| `push分支` *(相容 `push到feature`)* | 免確認 | 同步並推送當前功能分支至遠端（見 §3.2） |
| `發布到主線` *(相容 `發布到master`、`發布到main`、`push到master`)* | 單行確認（指令已明確授權時免） | 檢查、Squash 合併進主線、必要時更新 README、推送、清理分支、回報 CI（見 §3.3） |
| `倒回上一個 commit` | 🛑 確認 | 撤回當前功能分支最近一次本地提交（見 §3.4） |
| `git 重置化` | 🛑 二次確認 | 清除本地 `.git` 並重建主線（見 §3.5） |
| `整理成單一提交` | 🛑 二次確認 | 把主線歷史壓成一個提交並強制推送（見 §3.6） |

### 0.1 主線判斷（所有指令共用）

每個指令開始時先決定 `MAIN`，下文的 `"$MAIN"` 皆指它；回報時寫出實際分支名稱。

```bash
MAIN=$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's@^origin/@@')
[ -z "$MAIN" ] && MAIN=$(git config --get init.defaultBranch)
[ -z "$MAIN" ] && MAIN=master
```

遠端已存在但本機沒有 `origin/HEAD` 時，先執行 `git remote set-head origin --auto` 再判斷。

## 1. 全域守衛
1. **本機資產守衛**：禁止刪除或覆蓋 `AI-AGENT-WORKFLOW-GUIDE.md`、`AGENTS*.md`、`CLAUDE.md`、`.agents/`、`.claude/`、`docs/change-log.md`、`docs/check-list.md`、`docs/development-plan.md`；禁用 `git clean -x`。
2. **衝突不自行解決**：pull / rebase / merge 發生衝突立即中止（`git rebase --abort` 或 `git reset --hard HEAD`），用繁中通報衝突清單等人類裁決。
3. **提交前驗證**：必須先通過該專案技術棧對應的編譯／靜態檢查與受影響範圍測試，且 `git status --short` 無 `.env`、金鑰、憑證，方可提交。
4. **只提交本次任務的檔案**：工作區出現與本次任務無關的未提交變更（例如人類自己的修改、`.gitignore` 的調整）時，一律用 `git add <檔案>` 指定檔案，不得 `git add -A` 夾帶，也不得丟棄；發布流程遇到這種變更時停下來詢問。
5. **刪除受版控檔案**：使用 `git rm`，並在 `docs/change-log.md` 寫明刪除原因。
6. **不可逆操作前先備份**：強制推送、`reset --hard`、刪除遠端分支之前，先確認有可回復的本地參照（分支或 reflog 內的雜湊），並在回報中寫出。

## 2. `初始化 git`
1. 已存在 `.git` 則回報現況，不重複初始化。
2. 確認本機 AI 資產（`AI-AGENT-WORKFLOW-GUIDE.md`、`AGENTS*.md`、`CLAUDE.md`、`.agents/`、`.claude/`）、本機文檔（`docs/change-log.md`、`docs/check-list.md`、`docs/development-plan.md`）與 `.env*`（保留 `!.env.example`）已被忽略：寫入 `.gitignore`，或寫入 `.git/info/exclude`（不想公開工具名稱時，效果相同）。
3. 啟用 Git hooks（`.agents/hooks/` 存在時）：`chmod +x .agents/hooks/* && git config core.hooksPath .agents/hooks`。
4. 遠端倉庫（Agent 直接建立，不要求手動到網頁建）：
   ```bash
   gh auth status
   OWNER=$(gh api user -q .login)
   gh repo view "$OWNER/<專案資料夾名稱>" || gh repo create <專案資料夾名稱> --private
   ```
5. 協定選擇：執行 `ssh -T git@github.com`（輸出含 `successfully authenticated` 則用 SSH URL `git@github.com:<owner>/<repo>.git`，否則用 HTTPS）。
6. 建立主線（新專案預設 `master`；人類指定或 `init.defaultBranch` 已設定時從之）：
   ```bash
   git init && git checkout -b "$MAIN"
   git add . && git commit -m "chore: initial baseline commit"
   git remote add origin <REMOTE-URL>
   git push -u origin "$MAIN"
   ```
7. 用繁中回報連線協議（SSH / HTTPS），並提示可接著使用 `開分支 feature/<名稱>` 開始開發。

## 3. 指令 SOP

### 3.1 `開分支 <分支名>`（如 `feature/payment`、`fix/login-error`）
1. 分支名稱必須是 `<type>/<名稱>`。若本地或遠端已有名為 `feature`、`fix`、`chore` 的分支，Git 無法再建立 `feature/<名稱>`（路徑衝突），先回報並請人類決定改名或刪除該分支。
2. 若工作區有未提交變更且當前在功能分支，先在原分支原子 Commit；若誤在主線有未提交變更，直接帶著工作區變更切出新分支再提交。
3. 同步最新主線並切出短命分支：
   ```bash
   git checkout "$MAIN"
   git ls-remote --exit-code --heads origin "$MAIN" >/dev/null && git pull --ff-only origin "$MAIN"
   git checkout -b <分支名>
   ```

### 3.2 `push分支`（推進當前功能分支至遠端備份）
1. 若當前位於主線，**立即阻斷**（不可繞過發布檢查直接推主線；請改用 `發布到主線` 或先 `開分支`）。
2. 確保工作區已通過檢查並原子 Commit，接著同步並推送當前分支 `CUR=$(git branch --show-current)`：
   ```bash
   git ls-remote --exit-code --heads origin "$CUR" >/dev/null && git pull --rebase origin "$CUR"
   git push -u origin "$CUR"
   ```
3. `pull --rebase` 衝突時執行 `git rebase --abort` 並用繁中通報衝突清單。

### 3.3 `發布到主線`（Squash 合併＋必要時更新 README＋清理短命分支＋回報 CI）
1. **狀態校驗**：
   - 確認 `CUR=$(git branch --show-current)` 不是主線；若在主線則阻斷並回報無功能分支待合併。
   - 工作區必須乾淨；有本次任務的變更先驗證並原子 Commit，有無關變更依 §1.4 停下來詢問。
   - 執行 `git fetch origin`；若 `origin/$MAIN` 存在且 `git rev-list --count HEAD..origin/$MAIN` 大於 0，先執行 `git rebase origin/$MAIN`（衝突則 `git rebase --abort` 並通報）。
   - 確認 `git rev-list --count "$MAIN"..HEAD` 大於 0（無差異則阻斷）。
2. **發布前驗證**：
   - 專案有 `.agents/scripts/check.sh` 時先執行，出現 `ERROR`（未登記例外者）即阻斷。
   - 執行專案的建置與受影響範圍測試；全部通過才繼續。
3. **README 只在需要時更新**：下列任一成立才在當前分支更新繁中 `README.md`（順序依專案實際適用項目：Badges → 摘要與體驗連結 → 系統架構圖 → 技術選型與 ADR → 完整 ERD → RESTful API 路由矩陣 → 目錄拓撲 → 環境變數對照表 → 本機建置與測試），並以 `docs: update readme for <變動內容>` 提交；沒有任何一項成立就略過。
   - 新增或移除 API 端點、資料表或環境變數。
   - 技術選型、目錄結構或建置與測試指令改變。
   - README 內寫明的數字（測試數量、端點數量等）與實際不符。
4. **確認**：人類在指令中已明確授權（例如「直接發布」「不用確認」）時略過；否則單行確認：「✅ 功能分支（`<CUR>`）已通過檢查。即將 Squash 合併並發布至 `<MAIN>`，合併後自動刪除舊功能分支，確認？[Y/N]」
5. **Squash 提交訊息**：格式遵守 `AGENTS.md` §4，由分支內容產生，不用固定字串。
   - type：分支前綴 `feature/`→`feat`、`fix/`→`fix`、`chore/`→`chore`；內容全是文件時用 `docs`。
   - 分支只有一個提交：沿用該提交的訊息。
   - 多個提交：用一句祈使句彙整整個分支（例如 `feat: add payment retry and receipt export`），內文條列各提交主旨。
6. **原子序列**（記錄 `PRE=$(git rev-parse HEAD)`、`CUR=$(git branch --show-current)`）：
   ```bash
   git checkout "$MAIN" && git pull --ff-only origin "$MAIN"
   git merge --squash "$CUR"
   git commit -m "<步驟 5 的訊息>"
   git push origin "$MAIN"
   ```
   - **失敗處置（推送主線成功前失敗）**：本機完整回滾 —— `git reset --hard HEAD && git checkout "$CUR" && git reset --hard "$PRE"`，並回報中斷點。
   - **成功後清理短命分支**（推送主線成功後執行；此階段若失敗禁止回滾主線，僅回報狀態）：
     ```bash
     git branch -D "$CUR"
     git ls-remote --exit-code --heads origin "$CUR" >/dev/null && git push origin --delete "$CUR"
     ```
7. **收尾**：
   - **回填修訂紀錄**：squash 後原分支提交的 Hash 已失效，把 `docs/change-log.md` 中該分支各條目的 Hash 改成主線上新的提交 Hash。
   - **回報 CI 與部署**：專案有 GitHub Actions 時用 `gh run list --commit <hash>` 找到執行並以 `gh run watch --exit-status` 等結果，如實回報成功或失敗；專案使用平臺自動部署（Render、Cloudflare Pages、Vercel 等）時提醒：**CI 與部署通常同時進行，CI 失敗不會自動擋住部署**，部署結果需到平臺確認。
   - 最終乾淨停留在最新的主線。

### 3.4 `倒回上一個 commit`
1. 確認當前在功能分支且 `git rev-list --count "$MAIN"..HEAD` 大於 0；若位於主線 或無可撤回之功能分支獨立提交，立即阻斷：「⚠️ 當前無可安全撤回的功能分支獨立提交，操作已攔截。」
2. 顯示 `git log -1 --oneline` 與 `git status --short`，單行確認：「即將永久捨棄此提交，確認？[Y/N]」
3. 確認後執行 `git reset --hard HEAD~1`（**不加 `git clean -fd`**）。若曾推過遠端功能分支，提醒遠端將與本地分歧，是否 `--force-with-lease` 由人類決定。

### 3.5 `git 重置化`
🛑 二次確認後僅重置本地：移除 `.git`，依 §2 步驟 6 重建主線。若遠端已有歷史導致推送被拒，是否覆蓋遠端必須另行詢問人類。

### 3.6 `整理成單一提交`
把主線的歷史壓成一個提交並覆蓋遠端，適合作品集或需要乾淨歷史的專案。會改寫遠端歷史，必須二次確認。
1. **前置**：工作區乾淨；列出遠端所有分支與標籤（`git ls-remote --heads --tags origin`）、目前提交數，向人類說明影響後取得第一次確認：
   - 其他分支與他人的 clone 會與新歷史分歧。
   - 舊提交即使不在任何分支上，知道雜湊的人仍可能開得到；GitHub 的 Actions 執行紀錄也會保留，徹底清除需聯絡 GitHub Support 或重建倉庫。
2. **備份**：建立本地分支 `backup/pre-squash-<日期>` 指向目前主線（永不推送）。
3. **建立新提交並強制推送**（用 `commit-tree` 不動工作區）：
   ```bash
   OLD=$(git rev-parse "$MAIN")
   NEW=$(git commit-tree "$OLD^{tree}" -m "<純英文提交訊息，符合 AGENTS.md §4>")
   git diff --quiet "$OLD" "$NEW"            # 內容必須完全相同
   git push --force-with-lease="$MAIN":"$OLD" origin "$NEW":"$MAIN"
   git reset --soft "$NEW"
   ```
4. **其他遠端分支**：逐一列出並取得第二次確認後，才執行 `git push origin --delete <分支>`；對應的本地分支一併 `git branch -D`。
5. 回報新的提交數與 Hash，並依 §3.3 步驟 7 回報 CI。
