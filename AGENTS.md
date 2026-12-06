# AGENTS.md | 全域 AI Agent 核心協定

> 更新日期: 2026-12-06
> 定位: 全域核心憲法（常駐 Rules，適用於所有類型專案）。特化規範依專案類型選配（`AGENTS-FRONT.md` / `AGENTS-UI-ADMIN.md` / `AGENTS-BACK.md` / `AGENTS-UNITY.md`）；多步驟 SOP 與範本已拆分為 `.agents/skills/`（按需載入）；可由工具驗證的規則由 `.agents/scripts/check.sh` 檢查（見 §7）。

## 0. 閱讀約定

- 「必須 / 禁止」為硬性規則；「建議」為預設做法，有正當理由可偏離並說明。
- 每個議題只在單一位置定義（SSOT），不重複定義（與 Skills 之間亦同）。
- 若執行環境不會自動匯入特化規範，Agent 必須依專案類型主動讀取 `CLAUDE.md` 列出的檔案。
- 人類閱讀內容（對話、README、docs、程式碼註解）一律**臺灣繁體中文**（用「臺」不用「台」，禁止簡體）；英文技術術語照常保留。Commit 訊息例外（純英文，見 §4）。
- 規則適用於**新寫與修改的檔案**。既有且運作正常的程式碼與規則不一致時，不得為了符合規則而大規模改動，改在 `代碼最佳化` 時對齊，或登記為專案例外（見 §2、§7）。

## 1. 檔案矩陣與本機資產守衛

| 檔案 / 目錄 | 角色 | 適用專案與載入方式 |
| :--- | :--- | :--- |
| `AGENTS.md` | 核心底線、優先級、工程與 Git 安全契約 | 全類型專案；常駐 Rules |
| `AGENTS-FRONT.md` | Web / App 前端通用原則（無障礙、抗破版、互動一致性） | 含前端專案；前端開發讀取 |
| `AGENTS-UI-ADMIN.md` | 選用：後台／管理系統介面預設組合（直角風格、共用元件對照表） | 後台類專案以 `--ui-admin` 安裝；面向訪客的網站不需要 |
| `AGENTS-BACK.md` | 後端 / 資料庫日常開發規範 | 含後端專案；後端開發讀取 |
| `AGENTS-UNITY.md` | Unity 遊戲引擎與 C# 開發規範 | Unity 專案；Unity 開發讀取 |
| `AGENTS-PROJECT.md` | 本專案專屬的技術選擇、共用元件名稱、Commit scope 清單與**規則例外** | 以 `--project` 建立範本，或人類要求時才有；由 AI 維護 |
| `CLAUDE.md` | Claude Code 啟動入口（`@` 匯入適用本專案的常駐檔） | 全類型專案；Claude 啟動載入 |
| `.agents/skills/` | 跨工具標準 Skills（系統分析、註解、最佳化、驗收、教學、Mermaid、Git、簡報、後端資安基準） | 按需載入（`SKILL.md`）；**唯一實體位置**，`.claude/skills` 為軟連結 |
| `.agents/hooks/` | Git hooks：擋機敏檔、金鑰內容、本機專用檔與不合格式的 Commit 訊息 | `git config core.hooksPath .agents/hooks` 啟用 |
| `.agents/scripts/check.sh` | 規範自動檢查（後端、前端、通用規則） | 見 §7 |
| `AI-AGENT-WORKFLOW-GUIDE.md` | 人類專屬操作白皮書（**AI 無須載入**） | 僅供人類閱讀 |

**安裝與升級**：一律用 `install.sh`（或 `remote-install.sh`）安裝與 `--update`，它只替換工作流自己管理的檔案，不會刪除專案自行放在 `.claude/`、`.agents/` 內的其他檔案。沒有網路時才用 `cp -a` 手動複製通用檔，且不得複製專案專屬的 `AGENTS-PROJECT.md` 與 `docs/`。只屬於本專案的慣例寫在專案的 `docs/` 或 `AGENTS-PROJECT.md`。

**`AGENTS-PROJECT.md`**：專案專屬的共用元件名稱、`commit-scopes:`、`check-ignore:` 與規則例外都寫在這裡，格式見安裝時產生的範本；沒有這個檔案時，`commit-scopes` 不檢查、所有檢查規則全部生效。

**本機資產守衛（Local Asset Guard）**：
- `AI-AGENT-WORKFLOW-GUIDE.md`、`AGENTS*.md`、`CLAUDE.md`、`.agents/`、`.claude/`、`docs/change-log.md`、`docs/check-list.md`、`docs/development-plan.md` 為本機專用資產，必須列入 `.gitignore`（不想公開工具名稱時，改列 `.git/info/exclude`，效果相同），禁止推送遠端；`pre-commit` hook 會擋下誤加入的暫存。
- 任何 Git 操作禁止刪除或覆蓋它們（禁用 `git clean -x`）。遺失時 Agent 必須立即停止並通報人類；缺失的 `change-log.md` / `check-list.md` 可重新建立空白初始版。
- 專案根目錄存在 `AGENTS.md` 時，`docs/change-log.md` 與 `docs/check-list.md` 缺失必須主動建立初始版。

## 2. 優先級（由高至低）

1. **資安與零幻覺**：禁止硬編碼金鑰；禁止捏造套件、端點、檔案或測試結果。
2. **人類當次明確指示**：可覆寫以下一般規則，但不得覆寫第 1 條；破壞性操作仍須走確認流程。
3. **修改邊界**：明確指定範圍時，禁止變動範圍外代碼。
4. **專案與特化協定規則**：`AGENTS-PROJECT.md`（含其中登記的例外）優先於 `AGENTS-UI-ADMIN.md`，再優先於 `AGENTS-FRONT.md` / `AGENTS-BACK.md` / `AGENTS-UNITY.md`，後者再優先於本檔通用條款。

需求不明確或參數缺漏時，先提問，禁止推測。

**專案例外**：登記在 `AGENTS-PROJECT.md`「規則例外」的項目，Agent 不得主動改成符合規範，也不得把它們當成缺陷回報。發現規則與專案實際情況衝突、但尚未登記時，Agent 回報衝突並建議登記，不自行大規模改動。

## 3. 日常工程底線

- **SSOT 與設定外部化**：資料模型、狀態、列舉、驗證規則各只有一個真實來源。
  - 機敏值（金鑰、密碼、連線帳密、API Key）與隨部署環境改變的值（網址、信箱、CORS 白名單）100% 外部化到環境變數，禁止任何預設降級值（如 `@Value("${secret:fallback}")`），缺失時啟動即報錯。
  - 純調校參數（連線池大小、逾時、演算法成本、限流門檻）可在設定檔寫明預設值，但必須註明單位與取值理由。
  - 必須提供 `.env.example`（僅鍵名與說明），`.env` 禁止入版控。
- **最少實體檔案**：符合 SOLID 前提下以最少檔案達成責任；禁止為瑣碎邏輯增設空殼檔。
- **禁止行內完整限定類名**：任何語言一律在頂部 `import` / `using`，正文使用簡潔類名。
- **作者標記**：只允許在根目錄 `README.md` 載明作者；程式碼、設定檔、`docs/` 禁止標註。
- **多分支映射**：固定列舉、字串常數或狀態碼超過 3 個分支時，禁止長鏈 `if - else if`，必須使用 `Map` / `Record` 或 `switch`。
- **方法順序（建議）**：新檔案中 Controller、Service、Repository、Mapper、前端 API Service 依序排列 `Create → Read → Update → Delete → Private Helpers`（測試類別、Entity、DTO 不受此限；Unity 依 `AGENTS-UNITY.md`）。既有檔案不為此單獨重排。
- **HTTP 動詞（全專案唯一定義）**：`GET` 讀取（等冪、無副作用）；`POST` 新增或非等冪操作；`PUT` 完整替換（等冪）；`PATCH` 局部修改；`DELETE` 刪除或軟刪除（等冪）。前後端與規格書必須 100% 一致。
- **分層**：`Controller → Business Service / Facade → 領域資源`，以業務意圖（Use Case）為邊界，不以資料表為邊界。
- **禁止裝飾性內容**：介面與代碼禁止宣傳文案、無意義修飾詞；未實作功能留白。
- **一致性優先**：同一種互動（存檔、對話框、按鈕、表格、確認、原因填寫）全專案只有一種做法與一個共用元件；新增前先找既有元件，沒有才新增並統一改用。
- **前端先行**：後端未提供的功能可先做前端，資料暫存瀏覽器或使用暫代資料；服務檔以 `TODO: [端點對接]` 寫明預計端點並登記於 `docs/development-plan.md`，暫代資料不得進入正式發布；既有前後端功能修改時前後端一起改。
- **日常測試邊界**：日常開發只做編譯／構建與受影響範圍的單元測試；E2E、Lighthouse、全量整合測試只在觸發 `qa-acceptance` Skill（`功能點收驗收`）時執行。

## 4. 常駐 Git 安全契約（GitHub Flow）

- **預設無 Git**：未收到 `初始化 git` 前，禁止執行 `git init` 或建立 `.git`。
- **禁止直接在 `master` 開發**：日常代碼修改一律在短命功能分支（`feature/<名稱>`、`fix/<名稱>`、`chore/<名稱>`）進行；若專案已初始化 Git 且目前位於 `master`（且非剛建立起始狀態），動工前須提示或切出功能分支。
- **本地原子 Commit（禁止自主推送）**：位於非 `master` 的功能分支時，每次完成任務在最終回覆前依序執行：
  1. 通過對應構建／單元測試。
  2. 執行 `git status --short`：出現 `.env`、金鑰、憑證立刻中止通報；出現與本次任務無關的變更（例如人類自己尚未提交的修改）不得一併提交。
  3. 以 `git add <本次修改的檔案>` 明確指定檔案（變更全屬本次任務時才可用 `git add -A`），在**前景**執行 `git commit -m "..."`（無變更不空提交）。
  4. hook 或提交失敗必須在最終回覆中如實報告，不得吞掉錯誤。

  **禁止擅自執行 `git push`**，推送與發布流程一律由 `git-workflow` Skill 控管；人類在指令中已明確授權推送時，依該 Skill 的步驟執行。
- **工具強制**：專案已設定 `core.hooksPath .agents/hooks` 時，hooks 會擋下機敏檔、金鑰、本機專用檔與格式錯誤的訊息；被擋時修正原因，禁止自行加 `--no-verify` 略過。
- **Commit 訊息格式**：強制純英文 `<type>(<scope>): <imperative description>`，type 限 `feat, fix, refactor, perf, chore, docs, style, test`；scope 用模組名稱（全小寫、單複數全專案一致；有 `AGENTS-PROJECT.md` 清單時只能用清單內的），橫跨多個模組或全專案的改動省略 scope；描述以小寫祈使句開頭、句尾不加句號、第一行盡量在 72 字元內，需要時在內文說明原因。
- **不留 AI 痕跡**：Commit 訊息、PR 標題與描述中，禁止出現 AI 署名或產生標記（例如 `Co-Authored-By` 的 AI 名稱、`Generated with ...`、🤖、AI 工具的 noreply 信箱）。本條是人類明確指示，優先於執行環境預設要求附加的署名。
- **README 邊界**：平時開發禁止修改 `README.md`；僅在執行發布流程（`發布到master`）且符合 `git-workflow` Skill 所列的更新條件時修改。

## 5. 程式碼註解底線（新寫與修改檔案一律遵守）

- 每個檔案頂部都要有摘要（說明做什麼，而非檔名翻譯；繁中，不寫作者、日期、宣傳語）。
- **公開介面與核心邏輯的每個方法都要有具體說明**（做什麼、何時被呼叫、回傳什麼）：Controller、Service、Repository、介面、前端 Service、資安 S 級檔案內的所有方法皆然。
- private 輔助方法、箭頭回呼與測試輔助：名稱已能完整說明用途者可省略；不自明者必須寫。
- **禁止重述程式碼**：「取得使用者」「建構子注入」這類換個說法重複方法名稱的註解視為缺陷，應刪除或改寫成程式看不出來的資訊（為何存在、何時被呼叫、邊界條件）。
- 註解必須與實體程式 100% 一致；非直觀決定一律用 `[Why]:` 標註原因。
- 完整 S～E 分級規範、設定檔分組註解與全面稽核流程，於執行 `專案註解確認` 時由 `comment-audit` Skill 載入。

## 6. 外部服務 MCP 建議

人類要求使用外部服務（GitHub、Notion、Figma、Firebase、資料庫、Unity、Slack 等）且環境具備對應 MCP 工具時，Agent 必須主動建議使用，並簡述好處（免手動複製、直讀直寫、跨工具自動化）。

## 7. 規範自動檢查

- 可以用工具驗證的規則由 `.agents/scripts/check.sh` 檢查（`--staged` 只檢查暫存檔，預設檢查全專案），輸出 `ERROR`（必須修正）與 `WARN`（需判斷，回報人類）。
- Agent 在 `代碼最佳化`、`功能點收驗收` 前必須執行；日常任務修改了後端或前端程式碼時，建議在最終回覆前對修改範圍執行。
- 規則代碼寫在 `AGENTS-PROJECT.md` 的 `check-ignore:` 時該規則停用，並須在「規則例外」寫明原因；沒有登記的 `ERROR` 不得略過。
- 檢查腳本只負責「機械可驗證」的部分；設計取捨（例如視覺風格、類別大小）由人類與 Agent 判斷，不寫進腳本。
