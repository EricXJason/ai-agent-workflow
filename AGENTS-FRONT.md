# AGENTS-FRONT.md | 前端通用規範

> 更新日期: 2026-12-12
> 適用: Web 前端與跨平台 App（Angular、React、Vue、Next.js、TypeScript）。繼承 `AGENTS.md`；多分支映射見 `AGENTS.md` §3，註解底線見 §5；HTTP 動詞定義見 `AGENTS-BACK.md` §1（純前端專案依後端提供的 API 文件）。
> 本檔只寫**任何前端專案都成立的原則**。視覺風格與共用元件的具體做法屬於產品決定：後台／管理系統可選用 `AGENTS-UI-ADMIN.md`；各專案實際的元件名稱與例外寫在 `AGENTS-PROJECT.md`。

## 1. 套件管理

- 新專案一律使用 `pnpm`（`pnpm add`、`pnpm install`、`pnpm run build`）；既有專案已使用 `yarn.lock` 或 `bun.lockb` 時沿用，不主動切換。
- 偵測到 `package-lock.json` 時，先詢問使用者是否切換。同意後刪除 `package-lock.json` 與 `node_modules/`，執行 `pnpm install` 產生 `pnpm-lock.yaml`。禁止同時保留兩種 lock 檔。

## 2. 命名與組織

| 對象 | 規則 |
| :--- | :--- |
| 工具、腳本、樣式檔 | `kebab-case`（`auth-service.ts`、`main.scss`） |
| UI 元件檔 | `PascalCase`（`UserProfileCard.tsx`），或框架慣例（Angular `user-profile.component.ts`） |
| 變數、函式 | `camelCase` |
| 私有屬性 | `private camelCase` 或 `#camelCase`，禁止無差別加底線 |
| 類別、介面、型別 | `PascalCase`，介面不加 `I` |
| 常數 | `UPPER_SNAKE_CASE` |
| Hook / Composable | `use` 開頭（`useDebounce`） |

**通訊契約**：前端呼叫的端點與動詞必須與後端 Controller 100% 一致。

**前端先行**：後端未提供的功能可先做前端，資料暫存瀏覽器或使用暫代資料；服務檔以 `TODO: [端點對接]` 寫明預計端點並登記於 `docs/development-plan.md`，暫代資料不得進入正式發布；既有前後端功能修改時前後端一起改。標註格式：

```typescript
/**
 * TODO: [端點對接] 取得使用者個人資料
 * Method: GET /api/v1/users/{userId}
 * 請求: Header Authorization: Bearer <TOKEN>、Path userId
 * 回應: 200 (User Profile JSON)、401、404
 * 暫代: 先回傳本地 mockData，端點就緒後替換
 */
```

## 3. 樣式與版面

- **單一樣式方案**：專案起步期在 `docs/development-plan.md` 選定一種（原生 SCSS / CSS 搭配 CSS 自訂變數，或 Tailwind CSS），之後全專案統一，禁止混用。色彩與間距集中在 CSS 變數或 `tailwind.config.js`，元件內不寫死。
- **抗破版**：
  - 動態文字容器必須有溢出防護（`text-overflow: ellipsis` + `overflow: hidden`，或 `-webkit-line-clamp`）。
  - 含彈性或截斷文字的 flex 子元素必須設 `min-width: 0`。
  - 按鈕與膠囊標籤短文字設 `white-space: nowrap`。
  - 任何寬度都禁止整頁水平捲動。表格放不下時必須改成不需橫向滑動的呈現（例如轉為卡片，每格顯示欄位名稱），禁止以 `overflow-x: auto` 讓表格橫向滑動。程式碼區塊、橫向圖表這類**內容本身就是橫向**的元素，可在元件內部捲動，但不得撐開整頁。
- **Header RWD**：小螢幕禁止直接隱藏導覽列，必須提供觸控區 ≥ 44×44px 的漢堡按鈕與完整抽屜 / 折疊選單。
- **用語專業精簡**：介面文字（說明、提示、錯誤訊息）使用正式書面語，避免口語（「要」「不用」「找不到就…」）。
- **禁止裝飾性文字與重複識別**：介面只顯示有實際語意或功能意義的文字，禁止無意義的裝飾銘牌、點綴性英文或重複系統名稱（同一頁已有主標題時，禁止在角落再重複顯示）。
- **文字可選取**：可閱讀的內容（內文、表格、卡片、清單、連結）必須能被選取複製，禁止設 `user-select: none`。純操作控制（按鈕、開關、分段選項）與不含文字的拖曳把手，為避免連點時反白，可以關閉選取。可點擊的卡片要判斷「剛拖曳選取文字」時不觸發動作。
- **無障礙**：一般文字對比 ≥ 4.5:1，大字 ≥ 3:1（WCAG 2.1 AA）；鍵盤焦點必須有高對比焦點環，禁止裸 `outline: none`（要移除時必須提供替代的焦點樣式）。
- **密碼輸入框**：所有密碼 `<input>` 必須有顯示 / 隱藏切換；用響應式狀態（Angular Signal、React `useState`、Vue `ref` 等）切換 `type` 為 `text` / `password`；切換按鈕為 `type="button"`，並使用自明 SVG 圖示。

## 4. 互動一致性（原則）

每一種互動全專案只有一個共用元件，新增前先找既有元件，沒有才做成共用元件後全站一起改用。下列各項的**外觀與具體做法由專案決定**（可選用 `AGENTS-UI-ADMIN.md` 的預設組合），但「只有一種」是硬性要求：

| 情境 | 通用原則 |
| :--- | :--- |
| 對話框與確認 | 共用外框元件與共用確認服務；禁止瀏覽器原生 `confirm`／`alert`。 |
| 未存檔保護 | 有編輯的頁面與對話框都實作離開保護（路由守衛＋`beforeunload`），有變更時一律跳同一個對話框。 |
| 日期與時間 | 由同一個選擇元件處理；時間固定 24 小時制，禁止使用會依語系顯示上午／下午的原生 `type="time"`／`datetime-local`。 |
| Esc 鍵 | 由單一機制依層級處理，一次按鍵只關閉最上層；禁止多個元件各自監聽 `window` 的 Esc 造成一次按鍵關閉多層。 |
| 載入中 | 同一種載入情境只有一種呈現（全畫面遮罩或區塊內載入由專案決定並記載於 `docs/development-plan.md`）；禁止各頁手刻不同的轉圈與文字。 |
| 輸入錯誤 | 離開欄位就在欄位下方顯示錯誤，不必等按送出；區塊型錯誤用 `role="alert"`。 |
| 數字與單位 | 金額與數量的顯示格式由共用格式化函式處理，禁止各頁自己 `toFixed`；計算保留較多位小數，只在顯示時四捨五入。 |
| 起迄日期 | 成對的起／迄日期欄位，選擇器必須互相限制（起日 `max` 為迄日、迄日 `min` 為起日），並用共用工具修正手動輸入的顛倒值。 |

## 5. 代碼架構

- **註解**：依 `AGENTS.md` §5 與 `comment-audit` Skill；每個 `.ts` 檔頭有摘要，範本 `.html` 第一行是本頁或本元件的摘要註解；攔截器、路由守衛、認證服務屬資安 S 級。
- **TS 零色票**：`.ts` / `.tsx` 內禁止出現十六進位、RGB、HSL 色碼。色彩全部放在 SCSS / CSS 變數（`var(--c-...)`）或 CSS 類別，邏輯端只傳遞類別名或變數名。圖表庫等必須取得實際色值時，執行期以 `getComputedStyle` 讀取 CSS 變數。

## 6. MCP

對接 Figma 等設計工具且環境具備 MCP 時，主動建議啟用（見 `AGENTS.md` §6）。
