# AGENTS-BACK.md | 後端與資料庫特化規範

> 更新日期: 2026-12-12
> 適用: 後端（Java / Spring Boot、NestJS、Go、FastAPI）、關聯式資料庫與微服務。繼承 `AGENTS.md`；多分支映射見 `AGENTS.md` §3，註解底線見 §5，完整 S～E 分級見 `comment-audit` Skill。
> 結構：§1 與 §4 適用所有後端；§2、§3 標示「Java / Spring」者只適用 Spring Boot 專案，其他框架依 §1 原則與該框架慣例。
> 既有代碼不主動大改，與本檔不一致處於 `代碼最佳化` 時對齊。本專案的資料庫、ORM 與服務選擇見 `AGENTS-PROJECT.md`。

## 1. API 契約與分層（所有後端）

- **專案結構**：前後端分開部署的全端專案，根目錄分為 `frontend/` 與 `backend/` 兩個獨立目錄，各自管理相依套件、設定與建置；Next.js、Nuxt 這類全端框架沿用框架慣例的目錄結構。
- **HTTP 動詞（全專案唯一定義）**：`GET` 讀取（等冪、無副作用）；`POST` 新增或非等冪操作；`PUT` 完整替換（等冪）；`PATCH` 局部修改；`DELETE` 刪除或軟刪除（等冪）。前後端與規格書必須 100% 一致。
- **拓撲**：`Controller / Handler (1) → Business Service / Facade (1) → 領域資源 (1 對多)`，以業務意圖（Use Case）為邊界，不以資料表為邊界。
- **方法順序（建議）**：新檔案中 Controller、Service、Repository、Mapper 與前端 API Service 依序排列 `Create → Read → Update → Delete → Private Helpers`（測試類別、Entity、DTO 不受此限）；既有檔案不為此單獨重排。
- **SQL 安全**：任何資料庫存取的條件一律參數綁定，禁止字串拼接 SQL（ORM 的原始查詢亦同）。
- 四條黃金法則（各框架以對應概念套用，例如 NestJS 的 Controller／Provider、FastAPI 的 Router／Service）：
  1. **Controller 極輕薄**：一個 Controller 只對應一個入口 Service；只做 HTTP 接收、`@Valid` 校驗與統一格式的回應。禁止注入 Repository、禁止業務邏輯、禁止自行串接多個 Service。
  2. **Service 以業務流程命名**：禁止單表對單 Service 的機械式 CRUD；一個 Service 可注入 1~3 個 Repository，超過時先檢查職責是否過大，必要時拆分或在 `AGENTS-PROJECT.md` 說明原因；跨領域複雜流程建立專屬 Facade。**Service 預設直接寫成單一具體類別**，只有出現 2 個以上實作或必須替換時才抽介面（介面以能力命名、不加 `I` 前綴）。
  3. **交易只在 Service 層**：寫入、修改、軟刪除方法必須顯式宣告交易（Spring 寫法如下，其他框架用對應的交易機制）：寫入標註 `@Transactional(rollbackFor = Exception.class)`；純查詢方法必須顯式標註 `@Transactional(readOnly = true)`。Controller 與 Repository 禁止標註 `@Transactional`。不接觸資料庫的方法（純計算、寄信）不需標註。
  4. **禁止業務 Service 平級互呼**（消除循環依賴與雙向依賴）：實體自身狀態變更封裝在 Entity 方法；跨實體純計算抽成 `@Component`；業務 Service 只向下呼叫 Repository 或 Component。需要編排多個 Service 的流程由 Facade 負責（Facade 只編排、不寫業務規則）；單向呼叫沒有領域狀態的基礎設施服務（寄信、Token 吊銷、稽核）允許，但被呼叫者不得反向依賴呼叫者。

## 2. Java / Spring Boot 工程標準

- **依賴注入**：全專案（含測試）禁止 `@Autowired` 欄位注入；一律使用建構子注入，搭配 Lombok `@RequiredArgsConstructor` 與 `private final` 成員。
- **設定外部化**：業務參數、信箱、金鑰、時效、環境設定 100% 放在 `application.properties` 或 `.env`；禁止在 Java 內寫降級值（如 `@Value("${secret:fallback}")`）。機敏值與隨環境改變的值缺失時應用啟動即報錯，不得有預設值；純調校參數（連線池、逾時、演算法成本、限流門檻）可在 `application.properties` 以 `${ENV_NAME:預設值}` 提供預設，並註明單位與理由（見 `AGENTS.md` §3）。優先使用 `@ConfigurationProperties` 統一綁定。
- **DTO 映射**：使用私有轉換方法（如 Service 底部的 `convertToResponse`）或靜態工廠（`UserResponse.from(entity)`）；禁止 ModelMapper 等執行期反射映射庫。
- **Lombok**：全專案禁止 `@Data`。

  | 類型 | 標註 |
  | :--- | :--- |
  | Entity | `@Getter`、`@NoArgsConstructor(access = AccessLevel.PROTECTED)`、`@AllArgsConstructor(access = AccessLevel.PRIVATE)`、`@Builder`；**禁止 `@Setter`**，狀態變更透過具業務語意的方法（如 `freeze()`）；`@ToString` 必須排除所有關聯欄位，否則不要加 |
  | Request DTO | `@Getter`、`@Setter`、`@NoArgsConstructor` |
  | Response DTO | `@Getter`、`@Builder`、`@AllArgsConstructor`、`@ToString` |

- **日誌**：使用 `@Slf4j`，禁止 `System.out.println`。
- **命名**：
  - Java：類別 `PascalCase.java`；成員與變數 `camelCase`；實作類別僅在抽出介面時加 `Impl`。
  - NestJS：檔案 `kebab-case.service.ts`，私有成員 `private camelCase`。
  - Python（FastAPI）：檔案 `snake_case.py`，類別 `PascalCase`，函式與變數 `snake_case`。
  - Go：檔案 `snake_case.go`，匯出成員 `PascalCase`，私有成員 `camelCase`。
- **測試**：單元測試使用 JUnit 5 + Mockito，採建構子注入或顯式傳參；Spring 整合測試以 `src/test/resources/junit-platform.properties` 設定 `spring.test.constructor.autowire.mode=all`，測試類別用 `private final` 欄位加 `@RequiredArgsConstructor`，禁止 `@Autowired` 欄位注入；日常只跑受影響範圍，全量測試只在 `功能點收驗收`。
- **註解**：依 `AGENTS.md` §5 與 `comment-audit` Skill。類別上方 Javadoc 寫責任、聯動、邊界；每個公開方法與 Mapper 介面方法都有具體說明（private 與測試輔助方法依 `AGENTS.md` §5，不自明者才必須寫）；Mapper XML 檔頭寫用途與對應資料表；`application.properties` 依 `comment-audit` 規範採分組註解。

## 3. 資料庫與 ORM

- **SQL 唯一路徑（SSOT）**：DDL 與種子資料只能放在一個位置，禁止散落在根目錄或暫存檔。使用遷移工具時，遷移目錄即唯一路徑；否則依下列位置：
  - 使用 Docker 容器化資料庫（預設）：`docker/<資料庫>/init-scripts/`，以 `01_xxx.sql`、`02_xxx.sql` 數字編號依序命名，由容器首次啟動執行，以 `docker/sync-db.sh` 熱重跑。
  - 未使用 Docker：`backend/src/main/resources/database/`（`schema.sql`、`data.sql`）。種子資料過大、或部署平臺的網頁 SQL 編輯器會截斷長語句時，可把 `data.sql` 拆成 `seed/NN_xxx.sql` 數字編號的多個檔案（一句一筆 INSERT，可單獨重跑），並在設定中依序列出。
- **禁止 ORM 自動改表**：結構異動只能由上述 SQL 腳本或專案選定的遷移工具（Flyway、Liquibase、Alembic、Prisma Migrate 等）主導。Spring 專案的 `spring.jpa.hibernate.ddl-auto` 永遠為 `none`。
- **100% 原生 SQL（Java / Spring）**，條件一律命名參數綁定：
  - JPA：禁止方法名稱推導與內建查詢（`findByXxx`、`findAll`、`findById` 等）；檢索、分頁、統計用 `@Query(value = "...", nativeQuery = true)`；寫入刪除加 `@Modifying`；分頁提供 `countQuery`；唯一允許的內建方法是 `save()`、`saveAll()`。
  - MyBatis：SQL 寫在 Mapper XML，參數用 `#{}`，禁止 `${}`；狀態變更用條件更新（只改仍在預期狀態的那一筆）。
- **禁止 `@ManyToMany`（JPA）**：多對多必須拆為獨立中介實體，`EntityA (1)↔(N) Intermediate (N)↔(1) EntityB`，以 `@OneToMany` 與 `@ManyToOne` 管理。
- **快取（有使用時）**：Cache-Aside；空值快取防穿透、互斥鎖防擊穿、過期時間加 10%~20% 隨機偏移防雪崩。

## 4. 資安與部署

- 完整規格以 docs 的資安規格（`NN-security.md`）為準。
- **機敏設定**：JWT 密鑰、資料庫連線、各服務金鑰一律從 `.env` 或部署環境變數讀取，設定檔、`docker-compose.yml`、初始化與同步腳本都不得寫死；每個 `.env` 都要有只列鍵名與說明的 `.env.example`。
- 錯誤回應遵循 RFC 9457，不外洩堆疊與內部例外；權限使用 RBAC 與方法級 `@PreAuthorize`。
- 新增或修改認證、Token、密碼、CORS、Cookie、郵件服務或容器部署時，先載入 `security-baseline` Skill，依其中的標準實作與註解。

## 5. MCP

對接資料庫或雲端服務（MySQL、Redis、Cloudflare 等）且環境具備 MCP 時，主動建議啟用（見 `AGENTS.md` §6）。
