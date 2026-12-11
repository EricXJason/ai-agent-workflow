# Web 擷取與合成技術手冊

`demo-video` Skill 的實作細節。只在 Stage 2、Stage 3 動手寫腳本時讀取。

---

## 1. 為什麼不用螢幕錄影

Playwright `recordVideo` 只有約 25fps、720p 放大後模糊，也無法精準控制游標與口白時間。改用：

1. **擷取**：Playwright 以 `viewport 1280×720`、`deviceScaleFactor: 1.5` 截圖，得到原生 1920px 寬的 PNG。
2. **渲染**：Python Pillow 依時間軸逐幀裁切、貼游標，輸出 `rgb24` 原始像素，經管線送入 ffmpeg 編碼成 60fps。

---

## 2. 擷取（Playwright）

| 規則 | 做法 | 原因 |
| :--- | :--- | :--- |
| 關閉平滑捲動 | 載入後 `addStyleTag({ content: 'html, body { scroll-behavior: auto !important; }' })` | 避免座標量測時頁面還在滑動 |
| 長截圖前回頂端 | `scrollTo({ top: 0, behavior: 'instant' })` 後再 `screenshot({ fullPage: true })` | 否則固定導覽列會重複出現 |
| 固定導覽列 | 從頂端截圖裁出導覽列，渲染每幀時貼回 `(0, 0)` | 模擬真實 sticky 行為 |
| 座標一律記文件座標 | `box.y + window.scrollY` | 渲染時再依當下捲動量換算成畫面座標 |
| 開彈窗前先定位 | 先 `scrollTo` 到預定位置再點擊並截圖 | 彈窗前後背景不跳動 |
| 等待資料載入 | 等待具體元素（如表格第一列）而非固定秒數 | 避免截到「載入中」 |
| 帳密 | `process.env.DEMO_USER` 等環境變數 | 禁止寫死 |
| 不寫入正式資料 | 示範後按「取消」；必要時使用測試帳號資料 | 避免污染正式環境 |

每個狀態（點擊前、點擊後、輸入每個字後）各截一張，並把所有座標與捲動高度寫入 `.work/<scene>/meta.json`。

---

## 3. 渲染引擎（每幕一支腳本）

### 3.1 時間軸結構

```python
scroll_segments  # (t0, t1, y0, y1, 曲線)：每個時間點的捲動位置
img_switches     # (t, 圖檔)：何時切換底圖（點擊時間 + 0.04s）
cursor_moves     # (t0, t1, 起點, 終點)：游標移動
click_times      # 點擊時間：游標縮小回饋
active_ranges    # 游標可見區間：純捲動時不在區間內
```

### 3.2 單元對位（核心）

```python
def run_unit(name, audio_path, actions):
    t_start = cur_t
    aud = duration(audio_path)
    audio_clips.append((audio_path, t_start))   # 口白放在單元起點
    actions(aud)                                # 依口白長度安排動作
    act = cur_t - t_start
    if act < aud:
        hold(aud - act)                         # 提早做完就停留
    hold(0.28)                                  # 句間停頓
    timeline.append({"unit": name, "start": t_start, "end": t_start + aud})
    report(name, act - aud)                     # 寫入對位報表
```

- 對位報表規則：`act − aud ≤ +0.15s`（動作不可拖過口白），停留 `aud − act ≤ 2.5s`。
- `timeline.json` 由此直接輸出，字幕從它產生。

### 3.3 游標

- 黑色箭頭、白色粗邊框，約 28px（1.5 倍後約 42px），熱點設在箭頭尖端。
- 移動用 ease-in-out；點擊時縮小約 16%、持續 0.14 秒。
- 出現與消失各淡入淡出約 0.12 秒。

### 3.4 編碼指令

```bash
ffmpeg -y -f rawvideo -pix_fmt rgb24 -s 1920x1080 -r 60 -i - \
  -i scene_audio.mp3 -map 0:v -map 1:a \
  -c:v libx264 -preset medium -crf 16 -pix_fmt yuv420p \
  -c:a aac -ar 48000 -ac 2 -b:a 384k -t <總長> scene_NN.mp4
```

單元口白先用 `adelay` 放到各自起點再 `amix` 成整幕音軌。

---

## 4. 合成（Stage 3）

### 4.1 轉場時間

```text
start_0 = 0
start_k = start_(k-1) + dur_(k-1) − 0.45
總長   = start_last + dur_last
```

每幕開頭與結尾需各留至少 0.45 秒無口白，轉場才不會切到人聲。

### 4.2 音訊混音（防靜音）

所有輸入（各幕音軌與背景音樂）進入 `amix` 前，**先統一格式**：

```text
[i:a]aresample=48000,aformat=sample_fmts=fltp:channel_layouts=stereo,adelay=<ms>:all=1[ai]
[bgm]aresample=48000,aformat=sample_fmts=fltp:channel_layouts=stereo,volume=0.12[abgm]
[a0][a1]...[abgm]amix=inputs=N:duration=longest:normalize=0,afade=t=in:d=0.6,afade=t=out:st=<總長−1>:d=1[aout]
```

> 實測案例：未統一格式時，ffmpeg 9.1 輸出整段平均 −64.7 dB（幾乎無聲）；統一後為 −25.1 dB。合成後一定要跑 `volumedetect`。

### 4.3 字幕

- 讀 `timeline.json`，每個單元時間加上所在幕的 `start_k`。
- 單句過長時依標點拆成多條，時間依字數比例分配；每條建議 ≤ 22 字。

---

## 5. 已知陷阱

| 現象 | 原因 | 解法 |
| :--- | :--- | :--- |
| 影片模糊、卡頓 | 使用 `recordVideo` | 改截圖逐幀渲染 |
| 導覽列出現兩次 | 長截圖時頁面不在頂端 | 截圖前回頂端 |
| 彈窗背景位置不對 | 點擊前未固定捲動位置 | 先 `scrollTo` 再點 |
| 成片沒有聲音 | `amix` 輸入格式不一致 | §4.2 |
| Python 語法錯誤 | 環境為 Python 3.9，不支援 `X | Y` 型別寫法 | 改用 `Optional[...]` |
| 系統檔案選擇器找不到成品 | 成品放在隱藏目錄 | 複製到 `video/` |
