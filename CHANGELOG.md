# 變更記錄

## v1.3.2

- **移除 `AGENTS-UI-ADMIN.md` 與 `--ui-admin` 選項**：後台介面預設組合屬產品決定，通用原則已在 `AGENTS-FRONT.md` §4（每種互動只有一種做法），具體元件與外觀改寫在各專案的 `AGENTS-PROJECT.md`。需要舊內容可從標籤 `v1.3.1` 取得。

## v1.3.1

- 回歸測試在 CI 以版本標籤觸發（detached HEAD）時，改用指向 HEAD 的標籤進行遠端安裝測試；安裝內容與 v1.3.0 相同。

## v1.3.0

### 通用性（任何語言、任何主線名稱）
- **主線不再寫死 `master`**：`AGENTS.md` 定義「主線」為遠端預設分支（`main` 或 `master` 自動判斷）；`git-workflow` 所有指令改用 `$MAIN`，`發布到主線` 為正式指令，`發布到master`、`發布到main`、`push到master` 皆相容。
- **`AGENTS.md` 只留與技術棧無關的規則**：HTTP 動詞、Controller 分層與 CRUD 方法順序移至 `AGENTS-BACK.md` §1；「前端先行」移至 `AGENTS-FRONT.md`；Spring 的 `@Value` 範例移至 Spring 章節；一致性原則改為通用一句，細則由各特化檔負責。
- **沒有特化規範的技術棧**（Python、Go、Rust、行動原生等）明訂採社群標準風格與專案 linter。
- **語言可由專案覆寫**：開源或跨國團隊可在 `AGENTS-PROJECT.md` 指定文件與註解語言；`comment-audit`、`system-analysis` 改為引用此設定。
- **`AGENTS-BACK.md` 標明範圍**：§1、§4 適用所有後端；Spring 專屬規則標示「Java / Spring」；SQL 參數綁定改為通用規則；允許遷移工具（Flyway、Alembic、Prisma Migrate 等）作為 DDL 唯一路徑；全端框架（Next.js、Nuxt）沿用框架目錄。
- **前端套件管理**：既有專案使用 `yarn` 或 `bun` 時沿用，不主動切換。
- **明訂執行環境**：macOS、Linux、WSL / Git Bash；遠端以 GitHub 為準。

### SSOT 與易讀性
- **Skill 清單只維護一處**（操作手冊 §3）：`AGENTS.md`、README、手冊目錄樹不再逐一列出 Skill，也不再寫死「9 大」數量。
- `AGENTS.md` 的檔案矩陣精簡為 AI 需要知道的角色，安裝細節留在操作手冊。
- `.ai-workflow-version` 補進本機資產守衛清單。
- `system-analysis` 的圖表風格依專案選定（HUD 或 neutral），不再與 `hud-mermaid` 衝突。
- `teaching-mode` 寫明只在當次對話有效，且仍遵守常駐規範。

### 修正
- **安裝不再重複寫入忽略規則**：項目已被 `.git/info/exclude` 或全域設定忽略時，不再補寫進會公開的 `.gitignore`。

### 新增
- **`demo-video` Skill**：專案展示影片（盤點、講稿定稿、逐幕擷取與口白對位、合成、字幕與縮圖、上傳文案），支援 Web、行動 App、Unity、API／CLI。
- `AGENTS-PROJECT.md` 範本新增「文件與註解語言」「Mermaid 風格」欄位。

## v1.2.0

### 修正（會造成損失或錯誤結果）
- **安裝腳本不再 `rm -rf .claude .agents`**：改為只替換本工具管理的檔案，專案自己的 `settings.json`、自訂 Skill 都會保留；升級依 manifest 清除已淘汰項目。
- **`--update` 改依 `CLAUDE.md` 的匯入判斷啟用哪些規範**，不再因為目錄裡殘留舊的 `AGENTS-UNITY.md` 就把它匯入；`CLAUDE.md` 只補缺少的匯入行，不重寫。
- **簡報引擎 `slides.js` 的講稿 PDF 標題、製作人與時間配置不再寫死**：改為簡報名稱，並由各頁預估時間加總。
- **SQL 註解規則補上 MySQL／MariaDB／TiDB 語法**：原本只寫 PostgreSQL／Oracle 的 `COMMENT ON`。
- **Refresh Cookie 的 `SameSite` 依部署決定**：前後端跨網域時必須用 `None`，原本一律 `Strict` 會讓換發失敗；補充 Argon2id 最低參數，bcrypt 僅限既有系統相容；Token 黑名單不可只放程序記憶體。
- **每次任務的 Commit 不再 `git add -A` 且在背景執行**：改為只提交本次任務的檔案，在前景執行，hook 失敗必須如實回報。
- **`change-log` 的 Hash 與 squash 發布衝突**：發布後由 `git-workflow` 回填成 `master` 上的新 Hash。
- **遷移方式只剩一套**：以 `install.sh` 為準，手動複製僅作離線備援。

### 新增
- `.agents/scripts/check.sh`：把可機械驗證的規則（`@Autowired`、`@Data`、`ddl-auto`、非原生 `@Query`、Controller 注入 Repository、原生 `confirm`、TS 色碼、原生時間欄位、`else if` 長鏈等）變成 `ERROR` / `WARN` 檢查，支援 `--staged`、`--list`。
- `AGENTS-PROJECT.md` 範本與 `install.sh --project`：登記規則例外與 `check-ignore:`，例外項目不得被硬改。
- `AGENTS-UI-ADMIN.md`：後台介面預設組合從 `AGENTS-FRONT.md` 拆出，改為選用（`--ui-admin`）。
- `install.sh` 選項：`--local-ignore`（寫入 `.git/info/exclude`）、`--dry-run`；`remote-install.sh` 支援 `--ref` 與版本標籤，並印出實際提交。
- `git-workflow`：`整理成單一提交` 指令；Squash 訊息由分支內容產生；發布前執行檢查；發布後回報 CI 與部署提醒；README 只在需要時更新；偵測 `feature` 分支造成的路徑衝突。
- `hud-mermaid`：新增 `neutral` 風格可選。
- `tests/run.sh` 與 GitHub Actions：涵蓋安裝、hooks、檢查腳本。

### 調整
- **`AGENTS-FRONT.md` 只留通用原則**：互動一致性改為「只有一種做法」，外觀交給專案；表格橫向捲動、`user-select` 的規則改為可實行的版本（內容本身橫向的元素、純操作控制可例外）。
- **設定外部化**：禁止預設值的範圍限縮為機敏值與隨環境改變的值；調校參數可有預設並註明理由。
- **註解底線**：公開介面與核心邏輯逐一說明，private 輔助依是否自明；禁止重述程式碼的註解。
- **方法順序**改為建議；既有檔案不為此單獨重排。
- **後端分層**：Facade 可編排多個 Service，單向呼叫基礎設施服務（寄信、Token 吊銷、稽核）允許；Service 可注入的 Repository 超過 3 個時說明原因；補上分段種子資料 `seed/` 的路徑。
- `pre-commit`：新增 `github_pat_`、JWT、「名稱像機敏值且寫死內容」的偵測，可用 `allow-secret` 排除誤判。
- `AGENTS-BACK.md` 章節編號修正（§5 MCP）。

## v1.1.0
- 新增 `AGENTS-UNITY.md`，Unity 規則由 Skill 改為常駐規範檔。
