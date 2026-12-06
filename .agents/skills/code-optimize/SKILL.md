---
name: code-optimize
description: >-
  當使用者明確下達「代碼最佳化」或「嚴格專案最佳化」指令時使用。
  僅在提問、討論或引述中提及關鍵字時不觸發。
---

# 代碼最佳化與發布前淨化 Skill

本 Skill 適用於所有類型專案（全端 Web、純前端/App、純後端/微服務、CLI/套件庫、Unity）。請依使用者下達的指令執行對應流程。

## 1. `代碼最佳化`（品質重構）
**邊界**：不刪檔、不重組目錄、不改變外部行為。
0. 先執行 `.agents/scripts/check.sh` 取得基準報告；`AGENTS-PROJECT.md` 已登記為例外的項目不得改動，也不列入待辦。
1. 對齊專案語言規範與 SOLID / Clean Code / KISS / YAGNI（參考根目錄 `AGENTS.md` 與對應特化規範）。
2. 消除上帝類、魔術字串、死邏輯、重複程式碼與不當的長鏈 `if-else`。單一類別或元件超過約 500 行、或建構子注入超過 5 個依賴時評估拆分（行數只是提示，以職責是否單一為準）。**一次只重構一個單元，每個單元完成後立即建置並跑受影響的測試**，禁止一次大改後才驗證。
3. 確認類別、變數、方法命名精準自明（方法動詞開頭）。
4. 驗證 **0 錯誤構建**（依專案技術棧執行對應檢查：如後端編譯與單元測試、前端生產建置與型別檢查、Python/Go linter 與測試等）。
5. 位於 Git 功能分支時，依 `AGENTS.md` §4 完成原子 Commit，並將繁中摘要與 Commit Hash 寫入 `docs/change-log.md` 頂端（發布後 Hash 由 `git-workflow` 回填）。

## 2. `嚴格專案最佳化`（發布前淨化）
**硬性阻斷**：偵測到專案含 `Assets/`、`ProjectSettings/` 或屬於 Unity 專案時，**禁止執行並就地阻斷**（避免 GUID 斷裂）。

**受保護項目（禁止視為冗餘或刪除）**：
- `docker/**/init-scripts/`（或資料庫初始化目錄）
- `docs/`
- 專案設定檔、`.github/`、`.env.example`
- 本機 AI 資產：`AGENTS*.md`、`CLAUDE.md`、`AI-AGENT-WORKFLOW-GUIDE.md`、`.agents/`、`.claude/`

**執行步驟**：
1. 盤點並列出以下待清理清單：
   - 冗餘檔、暫存檔、無引用資產與死代碼
   - 過度分散的目錄結構、不統一的檔名
   - 套件管理混用 lock 檔與未使用的依賴
   - 非結構化除錯日誌（`console.log`、`System.out.println`、`print()` 等）
   - 確認無硬編碼金鑰
2. **刪除任何檔案前，必須先呈報完整清單並取得人類明確確認**。
3. 執行清理（不更動業務邏輯）。
4. 驗證 **0 錯誤構建** 後，依 `AGENTS.md` §4 完成原子 Commit 並寫入 `docs/change-log.md`。
