<!-- NOTE: 本文件為人類專屬操作手冊與架構白皮書，AI Agent 執行開發任務時無須主動載入。 -->

# AI 協作工程工作流白皮書（AI-GUIDE）

> 定位：給人類開發者與團隊成員閱讀的完整操作白皮書。涵蓋雙層架構設計原理、**具體中文指令速查表**、黃金執行順序、跨 AI 工具共用方式，以及**適用於所有類型專案**的快速遷移指南。

---

## 1. 核心架構：為什麼分「Rules」與「Skills」？

過去若將所有規範、多步驟流程與視覺範本全部塞進同一份 `AGENTS.md`，會造成「每次對話都被迫吞下大量無關規則」，浪費 Token 又稀釋模型注意力。

本架構依據**「常駐規範契約（Rules）× 按需具體動作（Skills）」**進行嚴格切分，並遵守 **SSOT（單一真實來源）** 原則（同一件事只定義一次，絕不跨檔重複）：

| 層級 | 載入時機 | 適合放置的內容 | 對應檔案 |
| :--- | :--- | :--- | :--- |
| **Rules（常駐契約）** | **每一輪對話強制載入** | 語言規範、資安與零幻覺底線、本機資產守衛、日常寫碼規範、常駐 Git 安全契約（禁止直接改 `master`／禁止自主 push／原子 Commit） | `AGENTS.md`、`AGENTS-FRONT.md`、`AGENTS-UI-ADMIN.md`（選用）、`AGENTS-BACK.md`、`AGENTS-UNITY.md`、`AGENTS-PROJECT.md`（專案專屬）、`CLAUDE.md` |
| **Skills（具體動作）** | **平時僅保留索引，觸發任務才讀全文** | 多步驟 SOP（系統分析、註解稽核、代碼最佳化、功能驗收、教學模式、GitHub Flow 操作、簡報製作、Mermaid 樣式範本） | `.agents/skills/<name>/SKILL.md` |

---

## 2. 本機資產地圖（受 `.gitignore` 保護，不推上 GitHub）

```text
<專案根目錄>/
├── AI-AGENT-WORKFLOW-GUIDE.md  # 本白皮書（僅供人讀，AI 不主動載入）
├── AGENTS.md                   # 全域核心憲法（全類型專案通用；瘦身版）
├── AGENTS-FRONT.md             # 前端通用原則（含前端的專案才保留）
├── AGENTS-UI-ADMIN.md          # 選用：後台／管理系統介面預設組合（面向訪客的網站不需要）
├── AGENTS-BACK.md              # 後端日常規範（含後端的專案才保留）
├── AGENTS-UNITY.md             # Unity 日常規範（Unity 專案才保留）
├── AGENTS-PROJECT.md           # 專案專屬：共用元件名稱、commit-scopes、規則例外（install.sh --project 建立範本）
├── CLAUDE.md                   # Claude Code 啟動入口（僅 @ 匯入本專案適用的常駐檔）
├── .agents/skills/             # 跨工具標準 Skills 庫（實體檔存放處）
│   ├── system-analysis/        # 專案系統分析建立 / 更新（含 docs 規格書排序範本）
│   ├── comment-audit/          # 專案註解確認（含 S~E 分級與設定檔分組範例）
│   ├── code-optimize/          # 代碼最佳化 / 嚴格專案最佳化
│   ├── qa-acceptance/          # 功能點收驗收（全套整合／E2E／Lighthouse）
│   ├── teaching-mode/          # 開啟 / 關閉開發教學模式
│   ├── hud-mermaid/            # Sci-Fi HUD 深色 Mermaid 圖表範本
│   ├── git-workflow/           # GitHub Flow 版控與發布一條龍
│   ├── presentation/           # 兩階段專案簡報與簡潔黑白風格規範
│   └── security-baseline/      # 後端認證、Token、密碼、CORS、容器化標準（有後端才安裝）
├── .agents/hooks/              # Git hooks：擋機敏檔、金鑰、本機檔與錯誤的 Commit 格式（git config core.hooksPath .agents/hooks）
├── .agents/scripts/check.sh    # 規範自動檢查：把可機械驗證的規則交給工具，而不是靠 AI 記得
├── .agents/.workflow-manifest  # 本工具管理的項目清單（升級時據此清除已淘汰項目，不會碰專案自己的檔案）
└── .claude/skills              # 軟連結 -> ../.agents/skills（讓 Claude Code 共用）
```

> **自包含設計**：所有通用規則與 Skills 皆直接存放在專案內的 `.agents/` 與根目錄 `AGENTS*.md`，不依賴任何外部資料夾；換電腦或開新專案時，用 `install.sh` 安裝即可（見 §6）。

---

## 3. 具體中文指令速查表

> **防誤觸設計**：以下精確指令只有在你以**獨立成句或明確祈使語氣下達**時才會觸發；若只是在討論、提問或引述中提及關鍵字，AI 不會誤執行。

### 3.1 開發、品質與文件類指令

| 具體中文指令 / 說法 | 防護等級 | 對應 Skill | 實際執行內容 |
| :--- | :--- | :--- | :--- |
| `開啟開發教學模式` | 免確認 | `teaching-mode` | 改採極小步長、生活化比喻、每段停頓確認才推進 |
| `關閉開發教學模式` | 免確認 | `teaching-mode` | 恢復標準工程開發節奏 |
| `專案系統分析建立` | 免確認 | `system-analysis` | 逆向掃描實體代碼，依閱讀順序在 `docs/` 根目錄建立編號規格書（類別依專案而定，含金流等專題）與 `check-list.md` |
| `專案系統分析更新` | 免確認 | `system-analysis` | 增量同步受異動影響的規格書；新增或移除類別時自動重新編號 |
| 「畫系統架構圖 / 流程圖 / ERD」 | 免確認 | `hud-mermaid` | 套用統一 Sci-Fi HUD 深色 Mermaid 範本與防跑版排版規範 |
| `專案註解確認` | 免確認 | `comment-audit` | 逐檔稽核與補齊檔案頭、每個方法、S 級資安說明與設定檔分組註解 |
| `代碼最佳化` | 免確認 | `code-optimize` | 重構對齊 SOLID / Clean Code、消滅重複與死邏輯，**不刪檔不改行為**並驗證 0 錯誤構建 |
| `嚴格專案最佳化` | 🛑 清單確認 | `code-optimize` | 發布前盤點冗餘檔／未使用依賴／除錯日誌；**刪檔前必先呈報清單給人類確認**（Unity 專案自動阻斷） |
| `功能點收驗收` | 免確認 | `qa-acceptance` | **唯一全套測試觸發點**：對照 `docs/check-list.md` 執行全量測試、E2E、Lighthouse（依專案形態適配） |
| 「製作 / 修改專案簡報與講稿」 | 分階段確認 | `presentation` | 強制走完「階段一 `script.md` 定稿」才產出「階段二 `index.html`」並 100% 同步 |

### 3.2 GitHub Flow 版控與發布類指令

採用業界主流 **GitHub Flow**：單一常駐主線 `master` ＋ 短命功能／修復分支（`feature/<名稱>`、`fix/<名稱>`、`chore/<名稱>`）。日常開發禁止直接改 `master`，任務完成後在前景原子 Commit（只提交本次任務的檔案，hook 失敗會如實回報），禁止自主 `git push`。注意：若已有名為 `feature` 的分支，Git 無法再建立 `feature/<名稱>`。

Commit 訊息一律全英文 `type(scope): description`：scope 用模組名稱、全小寫且全專案一致（全專案性質可省略），描述小寫開頭、句尾不加句號；由 `.agents/hooks/commit-msg` 自動檢查，例如 `feat(pos): add transaction search`。Commit 與 PR 不留任何 AI 署名或產生標記，hook 會擋下。

| 具體中文指令 | 防護等級 | 對應 Skill | 實際執行內容 |
| :--- | :--- | :--- | :--- |
| `初始化 git` | 一次性 | `git-workflow` | 檢查 `.gitignore` 本機資產防護、用 `gh` 建立私有倉庫、偵測 SSH/HTTPS 並建立主線 `master` |
| `開分支 feature/<名稱>`（或 `fix/<名稱>`） | 免確認 | `git-workflow` | 拉取最新 `origin/master` 並切出短命開發分支 |
| `切回 <分支名>` | 免確認 | `git-workflow` | 若當前工作區有變更先在原分支原子 Commit，再切換至目標分支 |
| `push分支` *(相容 `push到feature`)* | 免確認 | `git-workflow` | 在當前功能分支先拉後推至遠端備份（位於 `master` 時自動阻斷） |
| `發布到master` *(相容 `push到master`)* | 單行確認（指令已明確授權時免） | `git-workflow` | 校驗不落後 `origin/master` → 執行 `check.sh` 與建置測試 → 必要時更新 `README.md` → Squash 合併（訊息由分支內容產生）→ 推送 → 刪除短命分支 → 回填 `change-log` Hash → 回報 CI |
| `倒回上一個 commit` | 🛑 確認 | `git-workflow` | 僅限功能分支，顯示即將捨棄的 Commit 後執行 `git reset --hard HEAD~1`（不刪未追蹤檔） |
| `git 重置化` | 🛑 二次確認 | `git-workflow` | 移除本地 `.git` 並重建 `master` 基底（若遠端已有歷史，是否強推須另行詢問人類） |
| `整理成單一提交` | 🛑 二次確認 | `git-workflow` | 先建本地備份分支，再把 `master` 壓成一個提交並強制推送；其他遠端分支逐一確認後才刪除。適合作品集。 |

### 3.3 規範自動檢查

`.agents/scripts/check.sh` 把可以機械驗證的規則（`@Autowired`、`@Data`、`ddl-auto`、非原生 `@Query`、Controller 注入 Repository、原生 `confirm`、TS 色碼、`user-select: none`、原生時間欄位、Esc 重複監聽、`else if` 長鏈等）變成工具檢查：

| 指令 | 作用 |
| :--- | :--- |
| `.agents/scripts/check.sh` | 檢查全專案，`ERROR` 必須處理、`WARN` 需人判斷；有 `ERROR` 時結束碼為 1 |
| `.agents/scripts/check.sh --staged` | 只檢查暫存檔 |
| `.agents/scripts/check.sh --list` | 列出所有規則代碼與說明 |

`代碼最佳化`、`功能點收驗收` 與 `發布到master` 都會先執行它。規則不適用於本專案時，不要硬改程式碼，而是在 `AGENTS-PROJECT.md` 的 `check-ignore:` 登記規則代碼並寫明原因（範本由 `install.sh --project` 產生）。

---

## 4. 標準開發作業流（黃金執行順序）

建議每次開發功能皆依此順序推進，可最大化 AI 準確度並避免重複做白工：

1. **開分支起步**：`開分支 feature/<功能名>`（若是新專案先確認有 `docs/development-plan.md`）。
2. **日常功能開發**：直接用自然語言描述需求（此時由 `AGENTS.md` 及對應前／後端規範護航，不需喊指令；每輪結束會自動在該分支完成本地原子 Commit）。
3. **規格同步（架構或 API 變動時）**：`專案系統分析建立`（首次）或 `專案系統分析更新`（增量）。
4. **品質收斂三部曲（嚴格建議依序執行）**：
   - 第一步：`專案註解確認`（先把說明對齊實體代碼）
   - 第二步：`代碼最佳化`（重構結構並驗證 0 錯誤構建）
   - 第三步（發布前才執行）：`嚴格專案最佳化`（清理冗餘檔與除錯日誌）
5. **驗收交付**：`功能點收驗收`（確認 `docs/check-list.md` 全數通過）。
6. **發布收尾**：`發布到master`（自動完成 README 同步、Squash 上線並清理短命功能分支）。
7. **對外展示（選配）**：需要簡報時，說「幫我製作專案簡報與講稿」。

### 4.1 簡報製作點餐指南（載體 × 色彩主題）

對 AI 說「製作專案簡報」時，可用**一句話指定「載體＋主題」**（未指定則預設「簡潔模式＋黑白現代」，輸出於 `ppt/`；同專案做多套時統一收進 `ppt/<載體>-<主題>/`）：

- **3 種載體（擇一，不混用）**：`簡潔模式`（純文字網格）、`插畫模式`（SVG 向量插畫）、`真實模式`（紀實攝影）。
- **8 套內建色彩主題**：`monochrome`（黑白現代）、`tech-blue`（藍白現代）、`eco-green`（環保綠色）、`warm-craft`（暖沙大地）、`obsidian-dark`（極簡深色）、`scifi-hud`（科幻 HUD）、`cyber-violet`（紫黑未來）、`crimson-luxe`（酒紅精品）。
- **參考 Canva 風格**：直接貼上 Canva 連結說「參考這份風格製作簡報：`<連結>`」（需先連線 Canva MCP）。
- **詳細規範與色票直達**：
  - [presentation 簡報製作規範](./.agents/skills/presentation/SKILL.md)（含輸出資料夾命名與快捷鍵）
  - [簡報 3 載體 × 8 主題色票表](./.agents/skills/presentation/references/themes.md)
  - 其餘技能詳細說明可直接點擊：[`git-workflow`](./.agents/skills/git-workflow/SKILL.md)｜[`system-analysis`](./.agents/skills/system-analysis/SKILL.md)｜[`comment-audit`](./.agents/skills/comment-audit/SKILL.md)｜[`code-optimize`](./.agents/skills/code-optimize/SKILL.md)｜[`qa-acceptance`](./.agents/skills/qa-acceptance/SKILL.md)｜[`security-baseline`](./.agents/skills/security-baseline/SKILL.md)｜[`hud-mermaid`](./.agents/skills/hud-mermaid/SKILL.md)｜[`teaching-mode`](./.agents/skills/teaching-mode/SKILL.md)

---

## 5. 跨 AI 工具使用指南（Antigravity / Claude Code / Codex）

本體系遵循開放標準，寫一次即可跨三個主流 AI 工具同步使用：

- **Antigravity（Gemini）與 OpenAI Codex**：原生讀取根目錄 `AGENTS.md` 與 `.agents/skills/*/SKILL.md`。
- **Claude Code**：透過根目錄 `CLAUDE.md`（`@` 匯入適用常駐檔）與 `.claude/skills -> ../.agents/skills` 軟連結，吃到**完全同一份實體規則與 Skills**（Claude 內亦可直接使用 `/comment-audit` 等斜線指令點名）。
- **點名保險技巧**：若單次對話已變得非常長、擔心模型忽略細節，可直接點名 Skill，例如：「照 `comment-audit` skill 檢查這個模組」。

---

## 6. 安裝、升級與遷移

### 6.1 安裝到專案

```bash
# 在目標專案根目錄執行；<版本> 建議用標籤（例如 v1.2.0），避免跟著 master 變動
curl -fsSL https://raw.githubusercontent.com/EricXJason/ai-agent-workflow/<版本>/remote-install.sh | bash -s -- --all
```

也可以在已 clone 的工作流目錄執行：`./install.sh "/path/to/project" --all`。

| 選項 | 作用 |
| :--- | :--- |
| `--all` | 前端通用規範 ＋ 後端規範與 `security-baseline` Skill |
| `--front` / `--back` / `--unity` | 只裝對應的規範 |
| `--ui-admin` | 加裝後台／管理系統介面預設組合（自動連帶 `--front`） |
| `--project` | 目標沒有 `AGENTS-PROJECT.md` 時建立範本（含規則例外與 `commit-scopes:`） |
| `--update` | 升級既有專案；啟用哪些規範由 `CLAUDE.md` 的 `@` 匯入判斷，不必重填參數 |
| `--local-ignore` | 忽略規則寫入 `.git/info/exclude`，不修改 `.gitignore`（不想公開工具名稱時用） |
| `--dry-run` | 只列出會做的事 |

**安全保證**：安裝只替換本工具管理的檔案（`AGENTS*.md`、各 Skill 資料夾、hooks、scripts）。專案自己放在 `.claude/`（例如 `settings.json`）與 `.agents/`（自訂 Skill）的檔案不會被刪除，`CLAUDE.md` 只會補上缺少的匯入行。自己新增的 Skill 請取不同於內建的名稱；修改內建 Skill 的內容，升級時會被來源版本覆蓋。

### 6.2 沒有網路時的手動複製

用 `cp -a` 複製 `AGENTS.md`、需要的 `AGENTS-*.md`、`AI-AGENT-WORKFLOW-GUIDE.md`、`CLAUDE.md`、`.agents/`、`.claude/` 到新專案根目錄（**不要複製**專案專屬的 `AGENTS-PROJECT.md` 與 `docs/`），再手動 `git config core.hooksPath .agents/hooks`，並把上述檔案列入 `.gitignore`。

### 6.3 檢查

| 檢查 | 預期 |
| :--- | :--- |
| `ls -la .claude` | `skills -> ../.agents/skills` |
| `git config core.hooksPath` | `.agents/hooks` |
| `.agents/scripts/check.sh --list` | 列出規則清單 |
| 開新對話問「這個專案有哪些 Skills？」 | 列出 `.agents/skills/` 裡的 Skills |
| `git status --short` | 看不到 `AGENTS*.md`、`CLAUDE.md`、`.agents/`、`.claude/` |

### 6.4 維護工作流本身

- 改動後在工作流 repo 執行 `bash tests/run.sh`，涵蓋安裝腳本、hooks 與檢查腳本；CI 在每次推送時自動執行。
- 版本號在 `VERSION`，變更記錄在 `CHANGELOG.md`；發布時打版本標籤，讓各專案能鎖定版本。
- 在專案內打磨出可跨專案複用的改良時，先確認差異不含單一專案專屬資訊，再回推到工作流 repo。
