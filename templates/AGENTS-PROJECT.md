# AGENTS-PROJECT.md | 本專案專屬規範

> 本檔優先於 `AGENTS-UI-ADMIN.md`、`AGENTS-FRONT.md`、`AGENTS-BACK.md`、`AGENTS-UNITY.md` 與 `AGENTS.md`（見 `AGENTS.md` §2）。
> 只寫「本專案才成立」的內容：技術選擇、共用元件名稱、Commit scope、規則例外。通用規則不要在這裡重寫。
> 由 AI 維護：新增模組或共用元件時同步更新；刪掉不適用的段落即可。

## 1. 技術選擇

- 前端：<框架、樣式方案>
- 後端：<語言、框架、資料庫、ORM>
- 部署：<平臺與自動部署方式>
- 文件與註解語言：<預設臺灣繁體中文；開源或跨國團隊可改為英文>
- Mermaid 風格：<HUD 或 neutral>

## 2. 共用元件（每種互動只有一個）

| 情境 | 元件或服務名稱 |
| :--- | :--- |
| 對話框 | <例如 DialogComponent> |
| 確認與提示 | <例如 DialogService.confirm> |
| 載入中 | <全畫面遮罩或區塊內載入，以及元件名稱> |
| 表格 | <例如 DataTableComponent> |

## 3. Commit 設定

`commit-scopes:` 後面填本專案允許的 scope（小寫、空白分隔）；留空表示不檢查 scope。

commit-scopes:

## 4. 規則例外

`check-ignore:` 列出要停用的檢查規則代碼（空白分隔，代碼見 `.agents/scripts/check.sh --list`）；沒有就留空。
每一條例外都必須在下表寫明原因，沒有原因的例外視為無效。

check-ignore:

| 規則或代碼 | 例外內容 | 原因 |
| :--- | :--- | :--- |
| <例如 R-F04> | <量表選項與開關關閉文字選取> | <避免連續點擊時反白，屬操作控制而非可閱讀內容> |
