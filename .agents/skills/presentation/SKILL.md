---
name: presentation
description: >-
  當使用者要求製作、修改、同步或匯出專案簡報（HTML 投影片）或演講講稿
  （ppt/script.md 與 ppt/index.html）時使用。
---

# 專案簡報製作與風格 Skill

> **以程式為準**：快捷鍵、轉場與匯出行為的真實來源是 `assets/slides.js` 與 `assets/style.css`；本文與程式不一致時，以程式為準並回頭修正本文，不要反過來改程式去配合文字。

本 Skill 定義專案簡報的兩階段製作流程與通用技術架構；支援多風格擴充，未特別指定風格時，預設採用 **「簡潔黑白風格」**（請讀取 [monochrome-modern.md](./references/monochrome-modern.md) 取得完整視覺規範）。

## 0. 可用風格索引（Style Registry）

| 風格名稱 | 適用情境 | 規範檔案 | 樣式與骨架 |
|---|---|---|---|
| **簡潔黑白風格**（預設） | 工程架構報告、面試自我介紹、技術提案 | [monochrome-modern.md](./references/monochrome-modern.md) | `assets/style.css` ＋ `assets/template.html` |

## 1. 通用製作流程（硬性鐵律：永遠先動 `.md`，確認後才動 `.html`）

> **不可逆順序**：任何簡報新建、內容修改或排版調整涉及文字時，**永遠必須先修改 `ppt/script.md` 並取得人類確認，之後才准改動 `ppt/index.html`**；嚴禁先改 HTML 再回頭補改 Markdown。

### 階段一：先動文字與講稿（`ppt/script.md`）
1. **確立簡報名稱與時間預算**：
   - 於 `.md` 開頭（`# <簡報名稱> — 簡報文字與講稿`）及封面主標題明確定義**簡報名稱**；此名稱將作為階段二 HTML `<title>` 主題名與所有匯出檔案（PPTX、PDF、JPG、ZIP）的共同基底檔名（SSOT）。
   - 緊接著列出時間總覽，且各頁「預估時間」加總必須與總時長完全一致，禁止算術誤差。
2. **確定頁數與頁面文字**：每頁只放「結構化要點、關鍵詞、對比表」，嚴禁把長段口語逐字貼上投影片；跨頁切角不得重複；**嚴禁加入「一鍵」、「極致」等誇張宣傳修飾詞或自造不在 `docs/` 規劃內的名詞**。
3. **撰寫口語講稿**：採自然口語節奏；投影片列出的每一項重點均須在講稿中有對應交代，且順序頁講稿順序與畫面步驟一致。
4. **必須經人類確認定稿後，才可進入階段二**（未經確認禁止先動 `index.html`）。

### 階段二：再產出與同步 HTML 簡報（`ppt/index.html`）
1. **集中於 `ppt/` 目錄、HTML/CSS/JS 抽離且 100% 離線零框架**：簡報相關檔案（`ppt/index.html`、`ppt/style.css`、`ppt/slides.js`、`ppt/script.md`、`ppt/speech.md` 手機閱讀純講稿版、本地字體 `ppt/fonts/` 與圖片資源）一律集中於根目錄 `ppt/`；開新專案簡報時，**必須**直接從本 Skill 的 `assets/` 複製通用引擎（`slides.js`、`style.css`、`fonts/`）並以 `assets/template.html` 為基底改寫為 `ppt/index.html`（嚴禁從零手寫封面頂部、頁尾、結束頁或控制列外殼），只客製化內容頁版面樣式（每頁可在 `<section class="slide">` 上以 `data-tr` / `data-dur` 指定智慧轉場）。必須以純 HTML + CSS + Vanilla JS 實作，**嚴禁使用任何前端框架（React/Vue/Angular 等）、建置打包工具或連網外部資源（包含 Google Fonts CDN）**；字體必須下載至 `ppt/fonts/` 並透過本地 `@font-face` 與離線 Base64 子集字體內嵌腳本載入，且 `.slide` 必須直接宣告 `font-family`，確保在任何電腦與作業系統打開及匯出圖片皆 100% 一致。
2. **套用選定風格**：依使用者指定風格讀取對應規範；未指定時預設讀取並套用 **「簡潔黑白風格」**（[monochrome-modern.md](./references/monochrome-modern.md)）。
3. **100% 雙檔同步與名稱一致（SSOT）**：
   - HTML `<title>` **必須**直接填入階段一 `.md` 定義的簡報名稱（例如 `<title>專案簡報名稱</title>`），使 `getDeckBaseName()` 直接取得 `<簡報名稱>` 作為全套匯出檔名前綴（詳見 §2.4）。
   - `ppt/index.html` 中每一頁的投影片文字與 `<section class="slide" data-notes="...">` 必須與已定稿的 `ppt/script.md` 一字不差完全同步；同時產出／同步 `ppt/speech.md`（去除投影片條列與表格，僅留每頁秒數與純口語講稿，方便傳至手機看稿）。

## 2. 通用技術架構與互動規範

### 2.1 畫布與響應縮放（防止 100% 縮放裁切）
- 基準畫布鎖定 `--slide-w: 1920px`、`--slide-h: 1080px`（16:9）。
- `.stage` 佔滿 `100vw × 100vh`，`.deck-viewport` **必須**採絕對置中定位（`position: absolute; left: 50%; top: 50%; transform-origin: center center;`）。
- JS 動態計算等比例縮放：`scale = Math.min(window.innerWidth / 1920, window.innerHeight / 1080)`，套用 `transform: translate(-50%, -50%) scale(${scale})`。禁止僅靠 flex 置中未設絕對定位。
- **依內容密度與敘述目的靈活排版**：視覺風格預設採用「黑白現代風格」，但版面排版**嚴禁死板套用單一模板**，必須依每頁敘述目的與專案特性靈活變化（如左右不對稱 Bento、三欄卡片、橫向步驟時間軸、四象限矩陣、對照表格等）；增減項目時必須主動調整欄寬比例與內部格線，確保視覺均衡且 1920×1080 畫布內零裁切。

### 2.2 鍵盤控制、Hash 路由與控制列
- **鍵盤操作**：`ArrowRight` / `Space` / `PageDown` 下一頁；`ArrowLeft` / `PageUp` 上一頁；`Home` / `End` 跳首末頁；`F` 鍵切換全螢幕簡報模式；`N` 鍵切換講稿備註抽屜（`.notes-drawer`）；`P` 鍵觸發匯出簡報 PDF；`S` 鍵觸發匯出講稿 PDF；`M` 鍵切換全螢幕鼠標顯示。
- **右下角浮動控制列（`.floating-controls`，收納式設計）**：平時僅常駐 **`簡報模式 (F)`**、**`講稿備註 (N)`** 與 **`工具與匯出 ▾`** 三顆按鈕；點開「工具與匯出」懸浮選單（點擊外部或進入全螢幕自動收起）才展開 **轉場設定**（預設 `auto` 智慧節奏＋自動配速，亦可手動切換 `fade` / `slide` / `zoom` / `wipe` / `rise` / `none` 與秒數，記憶於 `localStorage`）、高對比 **Toggle 滑動開關**（**`全螢幕鼠標 (M)`** 預設關閉），以及 **匯出工具**（**`匯出簡報 PDF (P)`**、**`匯出講稿 PDF (S)`**、**`匯出 PPTX`**、**`匯出當頁圖片 (JPG)`** 與 **`匯出全部圖片 (ZIP)`**）；列印與全螢幕簡報模式時自動隱藏整列控制項。
- **動畫邊界（僅保留換頁轉場）**：只保留頁面層級轉場動畫，簡報內不使用非轉場進場動畫或背景動態，確保切換穩定、零閃爍、焦點集中；`@media print` 與 `prefers-reduced-motion` 必須關閉所有轉場動畫。
- **Hash 路由**：換頁同步 `history.replaceState(null, '', '#slide-N')` 並監聽 `hashchange`。
- **內部超連結**：頁首 Brand Logo 可點擊跳回目錄；目錄每項皆可點擊跳至對應頁面；頁尾提供 `◀ 上一頁` 與 `下一頁 ▶` 按鈕。

### 2.3 雙模式 PDF 列印匯出
- 透過動態 `<style id="printPageStyle">` 與 `body.print-script` 切換兩種原生向量列印格式，並強制啟用 `* { -webkit-print-color-adjust: exact !important; print-color-adjust: exact !important; }`：
  - **簡報 PDF（`P`）**：`@page { size: 1920px 1080px; margin: 0; }`，所有 `.slide` 設為 `display: flex !important; inset: auto; height: 1078px; overflow: hidden;`（保留 2px 容錯避免瀏覽器 sub-pixel 換頁多出空白頁），僅 `.slide:not(:last-child)` 設 `break-after: page;`，解除 `scale` 滿版輸出。
  - **講稿 PDF（`S`）**：`@page { size: A4 portrait; margin: 16mm 18mm; }`，隱藏 `.stage` 並顯示 `#scriptPrintView`（即時彙整全簡報頁碼、單元名稱、預估時間與 `data-notes` 講稿）。
  - 兩種模式匯出前均暫時替換 `document.title` 以控制瀏覽器列印對話框產生的 PDF 預設檔名，`afterprint` 事件後恢復原始標題。

### 2.4 匯出檔名命名規範

所有匯出格式以 `baseName` 為前綴，以 `_` 為分隔符號：

| 匯出格式 | 檔名格式 | 範例 |
|---|---|---|
| PPTX | `${baseName}_簡報.pptx` | `專案簡報名稱_簡報.pptx` |
| 簡報 PDF | `${baseName}_簡報.pdf`（瀏覽器列印對話框顯示） | `專案簡報名稱_簡報.pdf` |
| 講稿 PDF | `${baseName}_演講講稿.pdf`（瀏覽器列印對話框顯示） | `專案簡報名稱_演講講稿.pdf` |
| 當頁 JPG | `${baseName}_P${零填充頁碼}.jpg` | `專案簡報名稱_P01.jpg` |
| 全部圖片 ZIP | `${baseName}_簡報圖片.zip`（ZIP 內為 `P01.jpg`, `P02.jpg`…） | `專案簡報名稱_簡報圖片.zip` |

**`baseName` 取值規則**（`getDeckBaseName()` 函式）：
1. 讀取 `document.title`（即 `<title>` 定義的 `<簡報名稱>`）
2. 若含全形或半形 `｜` / `|` 副標分隔符號，相容擷取第一段並 `.trim()`
3. 過濾 Windows/Mac 非法檔名字元 `\ / : * ? " < > |`，以 `_` 取代
4. 若結果為空則降級為 `presentation`

> **注意**：`<title>` 標籤應直接定義為 `{簡報名稱}`，即為 `baseName`。

### 2.5 版面字級、留白與語言純淨度規範（強制底線）
- **最小字級與對比度底線（`1920×1080` 畫布基準，禁止過小或過淡文字）**：
  - 內文／清單／表格內容：`>= 18px`（常規 `18px–22px`）；淺底卡片內文使用 `#27272a`，深底卡片內文使用 `#e4e4e7`，禁止過淡灰色造成遠距閱讀吃力。
  - 卡片標題／次標題：`>= 22px`。
  - 標籤、徽章、註記（`.badge`、`.card-kicker`、`.section-tag` 等）：`>= 15px`；**嚴禁在 `.slide` 內任何元素出現 `< 15px` 的字級**。
- **頁尾保護與溢位防治**：
  - `.slide-body` 必須設定 `min-height: 0; overflow: hidden;`，防止較高內容在 Flexbox `flex: 1` 下撐開高度，將 `.slide-footer`（頁碼與導覽列）擠出 `1080px` 畫布。
  - 4 卡片流程或高密度頁面應以緊湊內距與清晰階層控管總高，不得依賴截斷來掩蓋溢位。
- **合理留白與等高卡片平衡**：
  - 禁止為了撐滿 `100%` 高度而強行拉長文字稀疏的卡片（例如短文字卡片搭配過大 `flex` 造成下半部大片空白）；此類版面應改為依內容自然撐開（`height: auto; margin: auto 0;`）或固定適中高度。
  - 禁止在上下兩個關聯區塊間使用 `justify-content: space-between` 造成中間出現大片空洞（視覺分散）；應改用 `grid-template-rows: 1fr auto` 搭配固定 `gap`，並以一致的卡片框線統一視覺群組。
  - 覆寫既定版型時，CSS 選擇器必須與 HTML 實際類別名稱 100% 一致，避免 Grid 欄錯位產生大片空白欄。
- **禁止裝飾性英文與無意義填充文字**：
  - 簡報內容一律使用臺灣繁體中文，**非必要禁止使用英文裝飾**（如 `MOTIVATION`、`CUSTOMER`、`COMPETITOR`、`COMPANY`、`STEP 01`、`PHASE 01`、`ADMIN`、`STAFF` 等應改為中文或移除）。
  - 僅**封面副標題**、**通用方法論專有名詞**（如 `SWOT`）與**必要技術專有名詞**（如 `ERP`、`POS`、`AI`、`SaaS`、`JWT`、`SSE`、`API`、`PIN` 等）可使用英文。
  - 禁止加入與當頁核心資訊無關的裝飾性口號或填充標語。

### 2.6 多風格獨立排版與圖片構圖規範
- **風格獨立性**：同一專案若產出多套視覺風格（如簡潔純排版、插畫風格、真實攝影風格），各自必須有獨立的版面結構（如橫向 Bento、雙欄對比、上下分割等），禁止僅替換圖片而沿用完全相同的排版。
- **實景照片取景與遮罩**：
  - 實景人像或現場操作照必須依據主體位置設定 `object-position`（如 `focus-left`、`focus-pos`、`focus-counter`），嚴禁裁切人物頭部或核心動作。
  - 封面或卡片以實景照作為背景壓字時，必須加上漸層遮罩（Scrim）確保文字對比度。
  - 所有圖片與 SVG 資產必須完全本地化離線可用，禁止外部 URL。

### 2.7 完稿全頁驗收清單（每次交件前必做）
1. **語法與離線檢查**：所有 `slides.js` 通過 `node --check`；無外部資源依賴。
2. **純中文與裝飾文字掃描**：確認無裝飾性英文與無意義填充口號殘留。
3. **1920×1080 逐頁視覺驗收**（不可只抽檢單頁，需涵蓋所有頁面）：
   - 每頁底部頁碼（如 `01/10`～`10/10`）與導覽列是否 100% 完整顯示、未被擠出或截斷。
   - 是否存在字級過小（`< 15px`）或過淡難以辨識的內文。
   - 卡片內部、欄位之間、頁面上下是否出現不合理大片空白或視覺分散。
   - 照片人物構圖是否完整、無不當裁切。

### 2.8 視覺載體與色彩主題系統（雙軸分離）
- **嚴守單一載體原則**：每份簡報僅擇一載體貫穿全場——**簡潔模式**（純建築排版）、**插畫模式**（單一風格 SVG 向量插畫）或**真實模式**（紀實實景攝影），禁止將寫實照片與場景插畫混用於同一份簡報。
- **主題一鍵切換**：透過 `<body data-theme="...">` 套用色彩與質感變數（預設 `monochrome` 黑白現代；內建 `tech-blue`、`eco-green`、`warm-craft`、`obsidian-dark`、`scifi-hud`、`cyber-violet`、`crimson-luxe`）。完整色票表與 Canva 參考匯入規則見 [themes.md](./references/themes.md)。

### 2.9 輸出資料夾與檔案命名規範
- **根目錄永遠只保留單一 `ppt/`**：
  - 講稿與結構真實來源（SSOT）固定位於 `ppt/script.md` 與 `ppt/speech.md`。
  - **僅產出單一風格簡報時**：檔案直接放於 `ppt/`（`index.html`、`style.css`、`slides.js`、`fonts/`，真實模式另含 `images/`）。
  - **同專案產出多套載體／主題時**：各變體統一收進 **`ppt/<載體>-<主題>/`**（例如 `ppt/minimal-monochrome/`、`ppt/illustrated-monochrome/`、`ppt/real-monochrome/`、`ppt/minimal-scifi-hud/`），各子資料夾共用上層 `ppt/script.md` 與 `ppt/speech.md`。
  - **資料夾內標準檔名固定不變**：`index.html`、`style.css`、`slides.js`、`fonts/`、`images/`（真實模式專用，`s1.jpg`～`sN.jpg`）。
