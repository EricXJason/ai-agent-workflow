---
name: qa-acceptance
description: >-
  當使用者明確下達「功能點收驗收」指令，或要求進行全套整合測試、E2E、Lighthouse 與驗收交付時使用。
  僅在提問或討論中提及時不觸發。
---

# 功能點收驗收 Skill

本 Skill 是全專案**唯一的全套驗證觸發點**（日常開發僅做編譯與受影響範圍單元測試；E2E、Lighthouse、全量整合測試只在觸發本 Skill 時執行），並依專案實際技術棧自動適配檢查項目。

## 執行步驟
0. 執行 `.agents/scripts/check.sh`，未登記例外的 `ERROR` 視為驗收失敗，`WARN` 逐項列入報告。
1. 讀取 `docs/check-list.md`（若缺失則先依現況建立初始版）。
2. 逐項對照 `docs/check-list.md` 列出本次待驗收的功能點。
3. 依專案實際形態執行全套驗證（沒有的層級直接標註「不適用」）：
   - **後端 / API**：全量編譯、整合測試與單元測試
   - **前端 / Web App**：生產環境建置（零錯誤零警告、嚴格型別檢查）、前端單元測試、E2E 測試與 Lighthouse 檢查
   - **CLI / 套件庫 / 腳本**：全量測試套件、打包驗證與 CLI 冒煙測試
   - **Unity**：依專案設定執行 EditMode / PlayMode TestRunner 與 Build 驗證
4. 專案使用 GitHub Actions 時，以 `gh run list` 確認目前提交的 CI 結果並寫入報告；沒有查證的不得宣稱通過。
5. 依據真實執行輸出更新 `docs/check-list.md` 狀態，並向使用者交付詳細驗收報告（嚴格遵守零幻覺原則：只報告實際執行且通過的項目，失敗或未測項目如實標註）。
