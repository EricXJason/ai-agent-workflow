# 註解格式、分級與設定檔規範

## 1. 檔頭格式（依語言改用原生註解語法）

```text
/**
 * 責任: <做什麼，一至數句；多項責任可條列>
 * 聯動: <上游依賴 → 本檔 → 下游消費>
 * 邊界: <限制、錯誤處置、安全考量、特殊例外；無則省略此行>
 */
```

- 範本 HTML 檔頭用一行 `<!-- 本頁（或本元件）的版面與內容摘要 -->`。
- SQL、shell、properties、yml 用該語言的行註解，寫用途、執行時機與覆寫方式。

## 2. 依檔案類型的分級

| 等級 | 檔案類型 | 頂部 Header | 方法註解 |
| :--- | :--- | :--- | :--- |
| **S 資安** | 過濾鏈與安全設定、Token 簽發與驗證、認證 Controller／Service、密碼雜湊、攔截器、路由守衛、CORS／CSRF／Cookie 設定、機敏設定綁定 | 完整寫出：請求經過的順序、每個開關（CORS、CSRF、Session、Cookie 屬性）開或關的理由、Token 內容與有效期、失敗時的回應與前端反應、密鑰來源 | 每個方法逐步寫流程（第一步…第二步…），每一行安全相關設定旁加 `[Why]:` |
| **A 核心邏輯** | Controller、Service、Facade、Repository、Component、前端 Service／Hook／Context、Unity 核心腳本 | 完整三行（責任、聯動、邊界） | 每個公開方法都寫具體意義（private 不自明者才寫）；`@param`／`@return` 在語意不自明時加 |
| **B 一般** | Entity、DTO、UI 元件、Util、型別、Mapper、範本、樣式 | 至少兩行（責任、聯動） | 公開方法都寫、private 不自明者才寫；欄位只對不自明者註解 |
| **C 測試** | 單元、整合、E2E | 一行（測試對象） | 測試名稱或 `@DisplayName` 表達情境與預期；輔助方法要寫說明 |
| **D 設定與腳本** | `properties`、`yml`、`Dockerfile`、`pom.xml`、workflow、shell、SQL | 頂部說明用途與覆寫方式 | 設定檔採分組註解；SQL 依方言註記每張表與每個欄位（MySQL／MariaDB／TiDB：`CREATE TABLE` 內的 `COMMENT=` 與欄位 `COMMENT`；PostgreSQL／Oracle：`COMMENT ON`） |
| **E 免註解** | `package.json`、`angular.json`、lock 檔、自動生成檔 | 無 | 說明改寫在對應 `docs/` 規格書 |

## 3. 設定檔「分組註解」範例

不要一行一個零散註解；每一組設定前面放一個區塊：先寫這一組在做什麼，再在區塊內逐行說明每個鍵的意義、單位與取值理由，最後才是設定值本身。機敏值以 `${環境變數}` 引用並在區塊中說明來源。

```properties
# ----------------------------------------------------------------------------
# 【3. HikariCP 連線池】
# 預先建立並重複使用資料庫連線，避免每個請求都重新連線。
#   spring.datasource.hikari.maximum-pool-size   最多同時保有幾條連線（10 條足夠門市規模）。
#   spring.datasource.hikari.idle-timeout        閒置多久（毫秒）的連線會被回收（30000 = 30 秒）。
# ----------------------------------------------------------------------------
spring.datasource.hikari.maximum-pool-size=10
spring.datasource.hikari.idle-timeout=30000
```

## 4. 註解標籤
- `// [Why]:` 非直觀緣由（例如為什麼關掉 CSRF、為什麼不能回滾）
- `// TODO:` 待辦（前端先行功能用 `TODO: [端點對接]` 寫出預計 Method、路徑、請求與回應）
- `// FIXME:` 待修復
- `// NOTE:` 架構備註
