---
name: hud-mermaid
description: >-
  當需要繪製或更新系統架構圖、業務流程圖、時序圖、狀態機或資料庫 ERD 時使用此 Skill，
  提供全專案統一的 Sci-Fi HUD 深色 Mermaid 樣式範本與排版規範。
---

# Sci-Fi HUD Mermaid 圖表規範 Skill

全專案所有架構圖、流程圖、時序圖、ERD 一律使用同一種 Mermaid 樣式；禁止純文字 ASCII 方塊圖。預設為深色 HUD 風格；偏好跟隨 GitHub 淺色／深色主題的中性樣式時，在 `AGENTS-PROJECT.md` 登記改用 `neutral`，選定後全專案統一，不混用。

## 執行步驟
1. 先讀取 [templates.md](./references/templates.md)，依選定風格（HUD 或 neutral）取得 Flowchart 與 ERD 的標準 `%%{init: ...}%%` 範本。
2. **嚴格檢查排版規範**（HUD 風格專屬的底襯與直角設定，neutral 風格不適用，其餘排版規則共通）：
   - **架構拓撲 `subgraph` 標題**：必須簡短，且不得長於內部卡片文字（如 `前端展示層`），否則 GitHub 會在右側出現大片空白。
   - **對稱與形狀**：各欄卡片數量建議對稱；卡片統一使用直角 `["..."]`，禁止混用圓柱體。
   - **連線文字**：必須保留深色底襯設定（範本已內建）。
3. 確保圖表內的節點名稱與關聯 100% 符合實體代碼，不得虛構不存在的模組或資料表。
