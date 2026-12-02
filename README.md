# ai-agent-workflow

> 一套可跨電腦、跨專案快速導入的 **AI 協作工程工作流與標準化開發規範系統**，專為 **Antigravity（Gemini）**、**Claude Code** 與 **OpenAI Codex** 設計。

[![Version](https://img.shields.io/badge/version-v1.1.0-111827.svg)](#)
[![Tools](https://img.shields.io/badge/AI%20Agents-Antigravity%20%7C%20Claude%20Code%20%7C%20Codex-2563eb.svg)](#)

這套工作流將軟體工程的架構底線、資安基準、Git 安全契約、系統分析逆向工程、QA 驗收與 HTML 簡報製作，沉澱為可重複複用的 **`AGENTS*.md` 憲法分層** 與 **`.agents/skills/` 模組化技能庫**，讓 AI Agent 在任何新舊專案中都能以一致的高品質標準協作，同時透過 `.gitignore` 隔離，**絕不污染業務專案的 Git 歷史**。

---

## 核心特色

- **雲端單一真實來源（SSOT）**：任何電腦只要兩條指令即可從 GitHub「安裝最新」或「更新」，不依賴本機特定資料夾路徑。
- **跨工具零縫銜接**：`.agents/skills/` 為唯一實體技能目錄，`.claude/skills` 自動以軟連結對齊，`CLAUDE.md` 依專案類型動態 `@` 匯入前後端規範。
- **安全隔離不污染專案**：自動將工作流本機資產加入目標專案 `.gitignore`，業務專案遠端倉庫完全乾淨。
- **Git Hooks 主動守門**：內建 `.agents/hooks/`，自動攔截 `.env`、金鑰憑證、本機專用資產誤提交，並檢查 Conventional Commits 格式與移除 AI 署名痕跡。
- **9 大工程級 Skills 隨插即用**：涵蓋系統分析、註解稽核、程式碼最佳化、後端資安、QA 驗收、Mermaid 圖表、Git 版控、HTML 簡報製作與教學模式。

---

## 快速開始（只需兩個指令）

在目標專案根目錄開啟終端機，依需求執行以下其中一條指令即可：

### 1. 安裝最新（新專案首次導入）

```bash
# 全端專案（載入 核心 + 前端 + 後端 規範與全部 Skills）
curl -fsSL https://raw.githubusercontent.com/EricXJason/ai-agent-workflow/master/remote-install.sh | bash -s -- --all
```

也可依專案類型精簡載入：

```bash
# 僅前端專案
curl -fsSL https://raw.githubusercontent.com/EricXJason/ai-agent-workflow/master/remote-install.sh | bash -s -- --front

# 僅後端專案
curl -fsSL https://raw.githubusercontent.com/EricXJason/ai-agent-workflow/master/remote-install.sh | bash -s -- --back

# Unity 遊戲專案
curl -fsSL https://raw.githubusercontent.com/EricXJason/ai-agent-workflow/master/remote-install.sh | bash -s -- --unity

# 僅核心規範（不載入特化規則）
curl -fsSL https://raw.githubusercontent.com/EricXJason/ai-agent-workflow/master/remote-install.sh | bash
```

### 2. 更新（既有專案升級至最新版）

```bash
curl -fsSL https://raw.githubusercontent.com/EricXJason/ai-agent-workflow/master/remote-install.sh | bash -s -- --update
```

> `--update` 會自動偵測專案內既有的 `AGENTS-FRONT.md` / `AGENTS-BACK.md` 設定並保留啟用狀態，同時不會覆蓋專案專屬的 `AGENTS-PROJECT.md` 與 `docs/`。

<details>
<summary>離線或本機 clone 使用方式（選用）</summary>

```bash
git clone https://github.com/EricXJason/ai-agent-workflow.git
./ai-agent-workflow/install.sh "/path/to/your-project" --all
./ai-agent-workflow/install.sh "/path/to/your-project" --update
```

</details>

---

## 檔案架構一覽

| 檔案 / 目錄 | 角色說明 |
|---|---|
| `AGENTS.md` | **全域核心憲法**：優先級、零幻覺原則、日常工程底線、GitHub Flow 安全契約、註解底線 |
| `AGENTS-FRONT.md` | **前端開發規範**：元件拆分、狀態管理、API Service 慣例與無障礙設計底線 |
| `AGENTS-BACK.md` | **後端開發規範**：分層邊界、資料庫與交易一致性、錯誤處理與 API 契約 |
| `AGENTS-UNITY.md` | **Unity 開發規範**：`.meta` 同步、Microsoft C# 命名、Zero-GC 效能與資產版控 |
| `CLAUDE.md` | **Claude Code 啟動入口**：依安裝參數動態 `@` 匯入適用本專案的規範檔 |
| `AI-AGENT-WORKFLOW-GUIDE.md` | **人類操作白皮書**：完整指令對照與日常使用指南（AI 無須載入） |
| `.agents/skills/` | **9 大跨工具標準 Skills**（唯一實體位置） |
| `.agents/hooks/` | **Git Hooks 守衛**：防呆攔截機敏資訊與不合規 Commit |
| `remote-install.sh` / `install.sh` | **遠端與本機一鍵安裝／升級腳本** |

---

## 內建 9 大工程 Skills

| Skill | 觸發指令 / 適用情境 | 核心能力 |
|---|---|---|
| `system-analysis` | 「專案系統分析建立 / 更新」 | 逆向掃描實體程式碼，同步 `docs/` 編號規格書與 `check-list.md` |
| `comment-audit` | 「專案註解確認」 | 依 S～E 資安與關鍵度分級全面稽核檔案頭摘要、方法註解與設定檔 |
| `code-optimize` | 「代碼最佳化 / 嚴格專案最佳化」 | 重構重複邏輯、收斂分支與效能調校，並驗證單元測試與建置 |
| `security-baseline` | 認證、Token、寄信、容器化時自動套用 | 雙 Token 輪替吊銷、Argon2id、CORS/CSRF、Dockerfile 資安基準 |
| `qa-acceptance` | 「功能點收驗收」 | 執行全套整合測試、E2E、Lighthouse 與交付驗收 |
| `presentation` | 製作／修改／匯出專案簡報時 | 1920×1080 單檔離線簡報（含演講講稿、PDF/PPTX/JPG/ZIP 匯出、字級與留白規範） |
| `hud-mermaid` | 繪製架構圖、流程圖、ERD 時 | 全專案統一的深色 Sci-Fi HUD Mermaid 樣式與排版規範 |
| `git-workflow` | 「開分支 / push分支 / 發布到master」等 | GitHub Flow 分支管理、防誤推 `master` 與發布前文件同步 |
| `teaching-mode` | 「開啟 / 關閉開發教學模式」 | 漸進式引導與實作教學 |

---

## 維護者：回推通用經驗到雲端

當您在某個專案中實作並打磨出可跨專案複用的 Skill 改良時，可在該專案請 AI 協助「回推 workflow 到雲端」：
1. 比對專案內修改的通用資產（`AGENTS*.md`、`.agents/`）與本倉庫最新版的 `git diff`。
2. 人工確認差異不包含單一專案專屬資訊後，再提交並推送至本倉庫。

---

## Author

- **EricXJason** — [GitHub](https://github.com/EricXJason)
