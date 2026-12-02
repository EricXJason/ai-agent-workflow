# 01｜Git 版本控制與發布手冊（`git-workflow`）

> 採用 **GitHub Flow**：單一常駐主線 `master` ＋ 短命功能分支（`feature/*`、`fix/*`、`chore/*`）。日常在功能分支開發，由 AI 完成本地原子 Commit；只有明確下達以下指令時才操作遠端或分支切換。

## 常用指令速查

| 指令 | 需確認？ | 做的事情 |
|---|---|---|
| `初始化 git` | 一次性 | 建立 `.git`、設 `.gitignore`、啟用 `.agents/hooks`、自動用 `gh` 建私有倉並推上 `master` |
| `開分支 feature/<名稱>` | 免確認 | 從最新 `master` 切出短命分支（亦可開 `fix/<名稱>`、`chore/<名稱>`） |
| `切回 <分支名>` | 免確認 | 若當前有修改先自動原子 Commit，再切換分支 |
| `push分支` | 免確認 | 同步並推送當前功能分支到遠端備份（主線 `master` 會被攔截） |
| `發布到master` | 單行確認 | 自動依實體代碼更新繁中 `README.md` → Squash 合併進 `master` → 推送並刪除舊功能分支 |
| `倒回上一個 commit` | 需確認 | 撤回當前功能分支最近一次本地提交（保留工作區外其他檔案安全） |
| `git 重置化` | 二次確認 | 清除本地 `.git` 並重建乾淨 `master` |

## 內建安全守衛
- **Hooks 自動攔截**：`.agents/hooks/` 會擋下 `.env`、金鑰憑證、本機 AI 資產（`AGENTS*.md`、`guide-books/`、`.agents/` 等）與不符合 Conventional Commits 的訊息。
- **不留 AI 痕跡**：Commit 訊息與 PR 嚴禁出現 AI 署名或產生標記。
- **衝突不猜測**：Pull / Rebase 發生衝突會立即中止並列出衝突清單交由人工裁決。
