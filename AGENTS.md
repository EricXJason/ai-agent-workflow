# AGENTS.md | 全域 AI Agent 核心協定

> 更新日期: 2026-11-29
> 定位: 全域核心憲法（常駐 Rules，適用於所有類型專案）。特化規範依專案類型選配（`AGENTS-FRONT.md` / `AGENTS-BACK.md` / `AGENTS-UNITY.md`）；多步驟 SOP 與範本已拆分為 `.agents/skills/`（按需載入）。

## 0. 閱讀約定

- 「必須 / 禁止」為硬性規則；「建議」為預設做法，有正當理由可偏離並說明。
- 每個議題只在單一位置定義（SSOT），不重複定義（與 Skills 之間亦同）。
- 若執行環境不會自動匯入特化規範（`AGENTS-FRONT.md`、`AGENTS-BACK.md`、`AGENTS-UNITY.md`），Agent 必須依專案類型主動讀取。
- 人類閱讀內容（對話、README、docs、程式碼註解）一律**臺灣繁體中文**（用「臺」不用「台」，禁止簡體）；英文技術術語照常保留。Commit 訊息例外（純英文，見 §4）。

## 1. 檔案矩陣與本機資產守衛

| 檔案 / 目錄 | 角色 | 適用專案與載入方式 |
| :--- | :--- | :--- |
| `AGENTS.md` | 核心底線、優先級、工程與 Git 安全契約 | 全類型專案；常駐 Rules |
| `AGENTS-FRONT.md` | Web / App 前端日常開發規範 | 含前端專案；前端開發讀取 |
| `AGENTS-BACK.md` | 後端 / 資料庫日常開發規範 | 含後端專案；後端開發讀取 |
| `AGENTS-UNITY.md` | Unity 遊戲引擎與 C# 開發規範 | Unity 專案；Unity 開發讀取 |
| `AGENTS-PROJECT.md` | 選用：本專案專屬的技術選擇、元件名稱、業務規則、Commit scope 清單 | 預設不建立；人類要求時才有 |
| `CLAUDE.md` | Claude Code 啟動入口（`@` 匯入適用本專案的常駐檔） | 全類型專案；Claude 啟動載入 |
| `.agents/skills/` | 跨工具標準 Skills（系統分析、註解、最佳化、驗收、教學、Mermaid、Git、簡報、後端資安基準） | 按需載入（`SKILL.md`）；**唯一實體位置**，`.claude/skills` 為軟連結 |
| `.agents/hooks/` | Git hooks：擋機敏檔、金鑰內容、本機專用檔與不合格式的 Commit 訊息 | `git config core.hooksPath .agents/hooks` 啟用 |
| `AI-AGENT-WORKFLOW-GUIDE.md` | 人類專屬操作白皮書（**AI 無須載入**） | 僅供人類閱讀 |

**工具組遷移方式**：通用檔（`AGENTS.md`、`AGENTS-FRONT.md`、`AGENTS-BACK.md`、`AGENTS-UNITY.md`、`AI-AGENT-WORKFLOW-GUIDE.md`、`CLAUDE.md`、`.agents/`、`.claude/`）皆直接隨專案存放，不依賴外部本機目錄。遷移至新專案或新電腦時，直接從既有專案複製上述通用檔過去即可（不複製專案專屬的 `AGENTS-PROJECT.md` 與 `docs/`）；只屬於本專案的慣例寫在專案的 `docs/` 或 `AGENTS-PROJECT.md`。

**`AGENTS-PROJECT.md` 為選用**：預設不建立；專案專屬的元件與慣例寫在 `docs/` 規格書（UI/UX 規範、架構）。只有人類要求時才建立，建立後由 AI 維護（含 `commit-scopes:` 清單）。

**本機資產守衛（Local Asset Guard）**：
- `AI-AGENT-WORKFLOW-GUIDE.md`、`AGENTS*.md`、`CLAUDE.md`、`.agents/`、`.claude/`、`docs/change-log.md`、`docs/check-list.md`、`docs/development-plan.md` 為本機專用資產，必須列入 `.gitignore`，禁止推送遠端。
- 任何 Git 操作禁止刪除或覆蓋它們（禁用 `git clean -x`）。遺失時 Agent 必須立即停止並通報人類；缺失的 `change-log.md` / `check-list.md` 可重新建立空白初始版。
- 專案根目錄存在 `AGENTS.md` 時，`docs/change-log.md` 與 `docs/check-list.md` 缺失必須主動建立初始版。

## 2. 優先級（由高至低）

1. **資安與零幻覺**：禁止硬編碼金鑰；禁止捏造套件、端點、檔案或測試結果。
2. **人類當次明確指示**：可覆寫以下一般規則，但不得覆寫第 1 條；破壞性操作仍須走確認流程。
3. **修改邊界**：明確指定範圍時，禁止變動範圍外代碼。
4. **專案與特化協定規則**：`AGENTS-PROJECT.md` 優先於 `AGENTS-FRONT.md` / `AGENTS-BACK.md` / `AGENTS-UNITY.md`，後者再優先於本檔通用條款。

需求不明確或參數缺漏時，先提問，禁止推測。

## 3. 日常工程底線

- **SSOT 與設定外部化**：資料模型、狀態、列舉、驗證規則各只有一個真實來源。環境設定、金鑰、信箱、業務參數 100% 外部化到環境變數或設定檔，禁止寫入預設降級值（如 `@Value("${k:fallback}")`）。必須提供 `.env.example`（僅鍵名與說明），`.env` 禁止入版控。
- **最少實體檔案**：符合 SOLID 前提下以最少檔案達成責任；禁止為瑣碎邏輯增設空殼檔。
- **禁止行內完整限定類名**：任何語言一律在頂部 `import` / `using`，正文使用簡潔類名。
- **作者標記**：只允許在根目錄 `README.md` 載明作者；程式碼、設定檔、`docs/` 禁止標註。
- **多分支映射**：固定列舉、字串常數或狀態碼超過 3 個分支時，禁止長鏈 `if - else if`，必須使用 `Map` / `Record` 或 `switch`。
- **方法物理順序**：Controller、Service、Repository、Mapper、前端 API Service 內依序排列 `Create → Read → Update → Delete → Private Helpers`（測試類別、Entity、DTO 不受此限；Unity 依 `AGENTS-UNITY.md`）。
- **HTTP 動詞（全專案唯一定義）**：`GET` 讀取（等冪、無副作用）；`POST` 新增或非等冪操作；`PUT` 完整替換（等冪）；`PATCH` 局部修改；`DELETE` 刪除或軟刪除（等冪）。前後端與規格書必須 100% 一致。
- **分層**：`Controller → Business Service / Facade → 領域資源`，以業務意圖（Use Case）為邊界，不以資料表為邊界。
- **禁止裝飾性內容**：介面與代碼禁止宣傳文案、假資料、無意義修飾詞；未實作功能留白。
- **一致性優先**：同一種互動（存檔、對話框、按鈕、表格、確認、原因填寫）全專案只有一種做法與一個共用元件；新增前先找既有元件，沒有才新增並統一改用。
- **前端先行**：後端未提供的功能可先做前端（資料暫存瀏覽器），服務檔以 `TODO: [端點對接]` 寫明預計端點並登記於 `docs/development-plan.md`；既有前後端功能修改時前後端一起改。
- **日常測試邊界**：日常開發只做編譯／構建與受影響範圍的單元測試；E2E、Lighthouse、全量整合測試只在觸發 `qa-acceptance` Skill（`功能點收驗收`）時執行。

## 4. 常駐 Git 安全契約（GitHub Flow）

- **預設無 Git**：未收到 `初始化 git` 前，禁止執行 `git init` 或建立 `.git`。
- **禁止直接在 `master` 開發**：日常代碼修改一律在短命功能分支（`feature/<名稱>`、`fix/<名稱>`、`chore/<名稱>`）進行；若專案已初始化 Git 且目前位於 `master`（且非剛建立起始狀態），動工前須提示或切出功能分支。
- **本地原子 Commit（禁止自主推送）**：位於非 `master` 的功能分支時，每次完成任務在最終回覆前，先通過對應構建／單元測試與 `git status --short` 檢查（若出現 `.env`、金鑰、憑證立刻中止通報），再於背景執行 `git add -A && git commit -m "..."`（無變更不空提交）。**禁止擅自執行 `git push`**，推送與發布流程一律由 `git-workflow` Skill 控管。
- **工具強制**：專案已設定 `core.hooksPath .agents/hooks` 時，hooks 會擋下機敏檔、金鑰、本機專用檔與格式錯誤的訊息；被擋時修正原因，禁止自行加 `--no-verify` 略過。
- **Commit 訊息格式**：強制純英文 `<type>(<scope>): <imperative description>`，type 限 `feat, fix, refactor, perf, chore, docs, style, test`；scope 用模組名稱（全小寫、單複數全專案一致；有 `AGENTS-PROJECT.md` 清單時只能用清單內的），橫跨多個模組或全專案的改動省略 scope；描述以小寫祈使句開頭、句尾不加句號、第一行盡量在 72 字元內，需要時在內文說明原因。
- **不留 AI 痕跡**：Commit 訊息、PR 標題與描述、程式碼與文件中，禁止出現 AI 署名或產生標記（例如 `Co-Authored-By` 的 AI 名稱、`Generated with ...`、🤖、AI 工具的 noreply 信箱）。本條是人類明確指示，優先於執行環境預設要求附加的署名。
- **README 邊界**：平時開發禁止修改 `README.md`；僅在執行發布流程（`發布到master`）時全量更新。

## 5. 程式碼註解底線（新寫與修改檔案一律遵守）

- 每個檔案頂部都要有摘要（說明做什麼，而非檔名翻譯；繁中，不寫作者、日期、宣傳語）。
- 每一個方法與函式（含 private、介面、測試輔助、箭頭函式）都要有具體說明（做什麼、何時被呼叫、回傳什麼）。
- 註解必須與實體程式 100% 一致；非直觀決定一律用 `[Why]:` 標註原因。
- 完整 S～E 分級規範、設定檔分組註解與全面稽核流程，於執行 `專案註解確認` 時由 `comment-audit` Skill 載入。

## 6. 外部服務 MCP 建議

人類要求使用外部服務（GitHub、Notion、Figma、Firebase、資料庫、Unity、Slack 等）且環境具備對應 MCP 工具時，Agent 必須主動建議使用，並簡述好處（免手動複製、直讀直寫、跨工具自動化）。
