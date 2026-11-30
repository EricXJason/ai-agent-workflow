# 簡潔黑白風格（預設風格）

## 1. 色彩系統（Pure Monochrome）
全場僅使用純白、冷調 Zinc 灰階與純黑曜，**禁止引入任何彩色**：

| Token | 色碼 | 用途 |
| :--- | :--- | :--- |
| `--bg` | `#ffffff` | 簡報畫布主底色與一般卡片底色 |
| `--surface` / `--surface-alt` | `#fafafa` / `#f4f4f5` | 淺灰紙感區隔、次要徽章、表格偶數列 |
| `--border` | `#e4e4e7` | 卡片與表格細邊框 |
| `--ink-subtle` | `#71717a` | 次要註解、目錄箭頭、封面分隔符 |
| `--ink-muted` | `#52525b` | Kicker 英文副標、次要說明文字 |
| `--ink-body` | `#3f3f46` | 一般內文與條列文字 |
| `--ink-2` | `#18181b` | 深灰標題與目錄編號底色 |
| `--ink` | `#09090b` | **唯一最高焦點**：主標題、純黑曜強調卡、頁首邊條、強調底線 |
| `--obsidian-grad` | `linear-gradient(135deg, #18181b 0%, #09090b 100%)` | 重點收斂卡、目錄 Demo 卡、結束頁主視覺帶 |

## 2. 字體與字重階層
- **Web Font 與字型堆疊**：於 `<head>` 引入 Google Fonts **`Inter`**（`400..900`，負責英文、數字與 `tabular-nums` 等寬對齊）＋ **`Noto Sans TC`**（`400;500;700;900`，負責跨平台一致的繁體中文筆畫），並保留 `"PingFang TC", "Microsoft JhengHei", sans-serif` 作為離線備援。
- **一般內文 / 條列**：`font-weight: 400`，色階 `#3f3f46` 或 `#52525b`。
- **卡片與區塊標題**：`font-weight: 700`～`800`。
- **重點關鍵詞強化**：`<strong>`（`font-weight: 800; color: #09090b;`；深黑卡片內為 `#ffffff`）或 `.hl-key`（`font-weight: 800` + `border-bottom: 2.5px solid #09090b`）。
- **主封面 / Q&A / 結束頁主標題**：`font-weight: 800`～`900`。

## 3. 灰階遞進與對比階層（禁止大片死白）
全簡報**嚴禁**出現「多張純白 `.card` 配單一張 `.card.dark`」的單調對比；多卡並列或順序／層級頁面必須主動善用 `style.css` 內建的 **5 階灰階遞進系統**（`.tier-1` ～ `.tier-5`）做出視覺權重與閱讀順序：
- `.tier-1`（`#ffffff`）：純白輔助卡／早期節點
- `.tier-2`（`#fafafa`）：淺灰紙感底座／次要背景群組
- `.tier-3`（`#f4f4f5` + `#d4d4d8` 邊框）：冷灰質感卡／主要內容承載區
- `.tier-4`（`#3f3f46` → `#27272a` 白字）：深灰次重點卡
- `.tier-5`（`#09090b` 純黑曜白字）：**最高焦點主卡**（如主力技術、核心結論）
- **流程協作頁（橫縱分層＋非常規區隔）**：
  - 階段之間使用顯眼橫向 **`→`** 箭頭標示大階段推進。
  - 卡片內部步驟使用「左側迷你編號圓點＋垂直細線連接」的 Vertical Stepper 表示執行順序（禁止在文字行間放孤立 `↓` 符號）。
  - 非常規／異常觸發項目（如異常停售、顧客退貨）必須抽離常規步驟流，獨立置於卡片底部的虛線框（`.flow-exception`）標示「非常規｜異常觸發」。

## 4. 圖示規範（無框化、語意聚焦）
- 統一使用頁面頂部內嵌單色 SVG `<symbol>`（`stroke-width: 2`，顏色繼承 `currentColor`）。
- 僅置於卡片／區塊標題正前方（`.title-with-ic` + `.title-ic`，尺寸 `24px–26px`），**禁止**外加方形或圓形底框（禁止 `.icon-box`），**禁止**孤立放在卡片角落或邊緣。
- **Q&A 頁面禁止放置任何圖示**。
- **Header Brand Logo**：使用專案真實系統 Logo（或簡潔幾何標誌），置於左上角；內頁預設點擊跳回目錄（`href="#slide-2" title="回到目錄"`），僅當簡報無目錄頁時才跳回封面（`href="#slide-1" title="回到封面"`）。

## 5. 頁面骨架與建築感設計線條
- **全域建築基準線**：每頁 `.slide::before` 於左右 `108px` 處繪製極淡垂直貫穿細線（`1px solid rgba(9, 9, 11, 0.055)`）。
- **四角點陣裝飾**：`300px × 190px` 圓點矩陣（`22px` 間距、`opacity: 0.48`）；封面中央加 `780px` 圓形漸層淡出光暈（`.cover-halo`）。
- **封面頁**：主副標下方配漸淡幾何水平線（`.cover-rule`），底部資訊區上緣加 `1px` 分割線對齊 `108px` 基準線；**嚴禁**額外添加裝飾性英文標語或副標。
- **Header（`height: 210px`）**：左側 Brand Logo 與系統名稱；右側單元標籤與貼齊右緣的純黑裝飾條（`.right-edge-bar`，`36px × 96px`）；底部 `::after` 繪製「左段 `56px` 純黑起點＋右段 `1px` 細灰線」。
- **Body（`padding: 28px 114px`）**：採 `justify-content: center;` 垂直置中於安全區，並**依每頁敘述目的靈活選用版面結構**（禁止全場死板套用同一款圓角方框）：
  - **市場／競品／定位比較（如 3C）**：採 **2+1 顧問聚焦排版**（左、中無外框極簡對比欄，右欄以純黑曜卡片收斂核心定位）。
  - **權限／帳號架構**：採 **上方權限光譜 ＋ 底部高對比安全機制橫帶**（避免三欄直卡底下空白）。
  - **策略象限分析（如 SWOT）**：採 **無外框十字座標象限矩陣**（中央十字準心＋線條切分四象限）。
  - **未來發展／規劃**：採 **雙軌時間軸路線圖**（`PHASE 01 → PHASE 02` 階段推進，終點採純黑曜節點）。
  - **模組總覽清單**：等高分群標頭搭配純白列表，核心項目僅用左側 `5px` 黑線＋真實系統 Icon＋細黑框標籤強調，禁止整塊塗黑破壞分群層次。
- **Footer（`height: 108px`）**：`1.5px` 對稱分段線（左 `56px` 純黑＋右灰線）下方三欄對齊 `◀ 上一頁`、`01/NN`、`下一頁 ▶`（封面、概述、目錄、結束頁不顯示）。
- **系統概述頁**：上方 `.bracket-card` 配左上與右下 `56px × 56px`、`8px` 粗實線 L 型取景框放精煉摘要；下方配灰階遞進橫向核心作業鏈（`.chain-wrap`）與底部虛線雙向追溯軸（`.trace-box`），只留精簡核心詞，不加冗餘括號解釋。
- **目錄頁**：雙欄清單卡片，中央加 `1px` 垂直中軸細線（`.agenda-grid::before`）；實機 Demo 項目以純黑曜底白字（`.is-demo`）作為唯一焦點。
- **Q&A 頁**：`.qa-box` 固定 `width: 1300px; height: 540px; margin: auto;` 水平垂直置中，不放任何 icon，標題下方僅加 `72px` 短黑線。
- **結束頁**：全寬純黑曜橫帶（`.closing-band`，`height: 480px`）上下加極淡白線框，完全水平垂直置中對稱布局，標題下方配 `72px` 短白線居中收束。

## 6. 強制 HTML 標準骨架（嚴禁自創結構）
生成 `index.html` 時，**封面、內頁頁首、內頁頁尾、結束頁**必須 100% 依以下 DOM 骨架輸出，確保 `style.css` 樣式完整生效：

### 6.1 封面（必備 `<header class="slide-header">` ＋ 四角點陣 ＋ `.cover-bottom`）
```html
<section class="slide active" id="slide-1" data-tr="fade" data-dur="0.6" data-notes="【15 秒】...">
  <div class="cover-halo"></div>
  <div class="dots-tl"></div>
  <div class="dots-tr"></div>
  <div class="dots-bl"></div>
  <div class="dots-br"></div>
  <header class="slide-header">
    <a href="#slide-1" class="brand-link"><svg class="brand-logo"><use href="#ic-brand"/></svg><span class="brand-name">簡報主品牌名</span></a>
    <div class="header-right"><span class="section-tag">專題報告 / 面試簡報</span><div class="right-edge-bar"></div></div>
  </header>
  <div class="cover-center">
    <h1 class="cover-title">主標題</h1>
    <p class="cover-sub">副標題</p>
    <div class="cover-rule"></div>
  </div>
  <div class="cover-bottom">
    <div>
      <div class="cover-keywords">關鍵詞1<span class="sep">/</span>關鍵詞2</div>
      <div class="cover-author">作者或應徵單位</div>
    </div>
    <div class="cover-date">日期</div>
  </div>
</section>
```

### 6.2 內頁頁尾（必備 `.footer-divider` ＋ `.footer-nav` ＋ `.footer-btn`）
```html
<footer class="slide-footer">
  <div class="footer-divider"></div>
  <div class="footer-nav">
    <a href="#slide-2" class="footer-btn footer-prev">◀ 上一頁</a>
    <span class="footer-page">03/12</span>
    <a href="#slide-4" class="footer-btn footer-next">下一頁 ▶</a>
  </div>
</footer>
```

### 6.3 結束頁（四角點陣 ＋ `.closing-wrap > .closing-band`，無頁尾）
```html
<section class="slide" id="slide-12" data-tr="fade" data-dur="0.6" data-notes="【0 秒】...">
  <div class="dots-tl"></div><div class="dots-tr"></div><div class="dots-bl"></div><div class="dots-br"></div>
  <div class="closing-wrap">
    <div class="closing-band">
      <h2 class="closing-title">報告結束｜Q &amp; A</h2>
      <div class="closing-rule"></div>
      <p class="closing-sub">感謝聆聽，歡迎提問與指教</p>
      <div class="closing-author">報告人姓名</div>
    </div>
  </div>
</section>
```
