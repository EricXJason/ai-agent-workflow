---
name: security-baseline
description: >-
  新增或修改後端的認證、登入、Token 簽發與換發、密碼雜湊、CORS、CSRF、Cookie、
  寄信服務，或撰寫 Dockerfile、容器部署、日誌與健康檢查時使用。
  提供雙 Token、輪替吊銷、密碼演算法、資安註解等級與容器化的標準做法。
---

# 後端資安與部署基準 Skill

常駐規則只保留機敏設定與錯誤回應底線（`AGENTS-BACK.md` §4），本 Skill 是實作細節，只在動到下列範圍時載入。專案實際的資安設計以 docs 的資安規格（`NN-security.md`）為準，兩者不一致時先通報人類。

## 1. 資安檔案的註解屬 S 級（依 `comment-audit` Skill）

- `SecurityConfig`：寫出過濾鏈的處理順序、每條授權規則的用意、CORS／CSRF／Session 開或關的理由。
- Token 服務：寫出 JWT 內容（宣告欄位）、簽章演算法、有效期與密鑰來源。
- 認證 Service：逐步寫登入、換發、重放偵測、登出流程。
- Cookie：寫出 HttpOnly、Secure、SameSite、Path 各自防什麼。
- 錯誤處理：寫出 401／403 的回應格式與前端如何反應。

## 2. 認證與 Token

- **雙 Token**：Access Token 5～15 分鐘、無狀態、Bearer 傳送；Refresh Token 7～14 天，只放 `HttpOnly; Secure; SameSite=Strict` Cookie，僅供換發端點使用。
- **輪替與吊銷**：每次換發作廢舊 Token 並簽發新 Token；已作廢 Token 再被使用視為重放攻擊，作廢該使用者所有活躍 Token。登出或資安事件時主動吊銷。Token 狀態儲存於 Redis 或資料庫（如 `refresh_tokens` 表），由專案選定並記載於資安規格。
- **密碼**：使用 Argon2id，禁止 MD5、SHA 或單用 bcrypt。
- **CORS**：前端走同源反向代理時關閉 CORS 並在註解寫明理由；需要跨網域時用明確白名單（禁止 `*`），並同步更新資安規格。

## 3. 郵件

雲端環境常封鎖 SMTP 587／465，主力使用 HTTP REST 郵件 API（HTTPS 443，例如 Brevo）；SMTP 僅作本機離線備用。

## 4. 容器化與可觀測性

- Docker 多階段建置：編譯與執行分離，使用最小化 Base Image，以非 root 使用者執行。
- 結構化 JSON 日誌，必含 `timestamp`、`level`、`traceId`、`service`、`message`。
- 提供保活探針（Spring Boot 為 `/actuator/health`）。
