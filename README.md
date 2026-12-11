# ai-agent-workflow

> 一套可跨電腦、跨專案快速導入的 **AI 協作工程工作流與標準化開發規範系統**，專為 **Antigravity（Gemini）**、**Claude Code** 與 **OpenAI Codex** 設計。

[![Version](https://img.shields.io/badge/version-v1.3.0-111827.svg)](CHANGELOG.md)
[![Tools](https://img.shields.io/badge/AI%20Agents-Antigravity%20%7C%20Claude%20Code%20%7C%20Codex-2563eb.svg)](#)

這套工作流將軟體工程的架構底線、資安基準、Git 安全契約、系統分析逆向工程、QA 驗收與 HTML 簡報製作，沉澱為可重複複用的 **`AGENTS*.md` 憲法分層** 與 **`.agents/skills/` 模組化技能庫**，讓 AI Agent 在任何新舊專案中都能以一致的高品質標準協作，同時透過 `.gitignore` 隔離，**絕不污染業務專案的 Git 歷史**。

---

## 核心特色

- **單一真實來源（SSOT）**：任何電腦用 `install.sh` 即可安裝或升級，不依賴本機特定資料夾路徑；建議鎖定版本標籤。
- **原則與偏好分離**：通用原則（資安、一致性、Git 安全）常駐；介面風格這類產品決定放在選用的 `AGENTS-UI-ADMIN.md`；專案自己的例外登記在 `AGENTS-PROJECT.md`，不必硬改程式碼去符合規範。
- **工具強制，不靠記憶**：Git hooks 擋機敏檔、金鑰、本機資產與不合格式的 Commit；`check.sh` 檢查可機械驗證的規則。
- **安全升級**：只替換本工具管理的檔案，不刪除專案自己放在 `.claude/`、`.agents/` 的內容，`CLAUDE.md` 只補缺少的匯入行。
- **跨工具零縫銜接**：`.agents/skills/` 為唯一實體技能目錄，`.claude/skills` 以軟連結對齊。
- **工程級 Skills 按需載入**：系統分析、註解稽核、程式碼最佳化、後端資安、QA 驗收、Mermaid、Git 版控、HTML 簡報、展示影片與教學模式（指令速查見操作手冊 §3）。
- **適用所有專案**：核心規範與語言無關；主線 `main` / `master` 自動判斷；macOS、Linux、WSL 皆可執行。
- **自帶回歸測試**：`tests/run.sh` 涵蓋安裝、hooks 與檢查腳本，CI 每次推送執行。

---

## 快速開始

在目標專案根目錄執行。`<版本>` 建議填標籤（例如 `v1.3.0`）；填 `master` 則永遠抓本工作流的最新版，但不可重現。

```bash
# 全端專案（核心 + 前端通用原則 + 後端規範與資安基準）
curl -fsSL https://raw.githubusercontent.com/EricXJason/ai-agent-workflow/<版本>/remote-install.sh | bash -s -- --all

# 升級既有專案（啟用哪些規範由 CLAUDE.md 判斷）
curl -fsSL https://raw.githubusercontent.com/EricXJason/ai-agent-workflow/<版本>/remote-install.sh | bash -s -- --update
```

| 選項 | 作用 |
|---|---|
| `--all` / `--front` / `--back` / `--unity` | 依專案類型選用規範 |
| `--ui-admin` | 加裝後台／管理系統介面預設組合（面向訪客的網站不需要） |
| `--project` | 沒有 `AGENTS-PROJECT.md` 時建立範本（規則例外、commit-scopes） |
| `--update` | 升級既有專案 |
| `--local-ignore` | 忽略規則寫入 `.git/info/exclude`，不公開工具名稱 |
| `--dry-run` | 只列出會做的事 |

<details>
<summary>本機 clone 使用方式（選用）</summary>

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
| `AGENTS.md` | **全域核心憲法**：優先級、零幻覺原則、日常工程底線、GitHub Flow 安全契約、註解底線、自動檢查 |
| `AGENTS-FRONT.md` | **前端通用原則**：抗破版、無障礙、互動一致性（只有一種做法，外觀由專案決定） |
| `AGENTS-UI-ADMIN.md` | **選用**：後台／管理系統介面預設組合（直角風格、共用元件對照表） |
| `AGENTS-BACK.md` | **後端規範**：分層邊界、資料庫與交易一致性、錯誤處理與 API 契約 |
| `AGENTS-UNITY.md` | **Unity 規範**：`.meta` 同步、Microsoft C# 命名、Zero-GC 效能與資產版控 |
| `templates/AGENTS-PROJECT.md` | **專案專屬範本**：共用元件名稱、commit-scopes、規則例外 |
| `CLAUDE.md` | **Claude Code 啟動入口**：依安裝參數 `@` 匯入適用的規範 |
| `AI-AGENT-WORKFLOW-GUIDE.md` | **人類操作白皮書**（AI 無須載入） |
| `.agents/skills/` | **跨工具標準 Skills**（唯一實體位置） |
| `.agents/hooks/` | **Git Hooks**：攔截機敏資訊、本機資產、不合規 Commit 與 AI 署名 |
| `.agents/scripts/check.sh` | **規範自動檢查**：`ERROR` / `WARN`，可用 `check-ignore:` 登記例外 |
| `install.sh` / `remote-install.sh` | **安裝與升級腳本**（只替換本工具管理的檔案） |
| `tests/run.sh` | **回歸測試**：安裝、hooks、檢查腳本 |

---

## Skills 與指令

完整的中文指令、防護等級與對應 Skill 只維護在 [AI-AGENT-WORKFLOW-GUIDE.md §3](AI-AGENT-WORKFLOW-GUIDE.md#3-具體中文指令速查表skill-唯一清單)，本頁不重複列出。

---

## 維護者：回推通用經驗到雲端

當您在某個專案中實作並打磨出可跨專案複用的 Skill 改良時，可在該專案請 AI 協助「回推 workflow 到雲端」：
1. 比對專案內修改的通用資產（`AGENTS*.md`、`.agents/`）與本倉庫最新版的 `git diff`。
2. 人工確認差異不包含單一專案專屬資訊後，再提交；提交前執行 `bash tests/run.sh`，通過後才推送並打版本標籤。

---

## Author

- **EricXJason** — [GitHub](https://github.com/EricXJason)
