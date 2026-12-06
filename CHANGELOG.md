# 變更記錄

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
