---
name: unity-dev
description: >-
  當專案為 Unity（偵測到 Assets/ 或 ProjectSettings/）並進行 C# 腳本撰寫、
  MonoBehaviour 架構設計、Zero-GC 效能優化或 Unity 資產版控時使用。
---

# Unity 遊戲引擎特化規範 Skill

適用 Unity 6+ 與 C# 遊戲架構。繼承全域 `AGENTS.md` 核心底線；註解底線見 `AGENTS.md` §5，完整 S～E 分級見 `comment-audit` Skill。

## 0. 硬性禁令與資產規則

- **禁止執行 `嚴格專案最佳化`**：規則定義於 `code-optimize` Skill，偵測到本專案為 Unity 時就地阻斷（避免 GUID 斷裂造成 Prefab、Scene 出現 Missing Reference）。
- **`.meta` 同步**：資產或腳本的新增、移動、改名、刪除，必須同步處理對應 `.meta`；禁止遺漏或竄改 GUID。
- **資產格式**：保留原生格式（PNG、TGA、EXR、WAV、MP3 等），不擅自轉檔，尊重 Importer 設定。
- **目錄**：順應既有資產分類與 Assembly Definition（asmdef），不強制重組目錄。

## 1. 命名（Microsoft C# 慣例）

| 元素 | 風格 | 範例 |
| :--- | :--- | :--- |
| 類別、結構、列舉 | `PascalCase` | `GameManager` |
| 介面 | `I` + `PascalCase` | `IInteractable` |
| 方法 | `PascalCase`，動詞開頭 | `UpdateScore(int value)` |
| 屬性 | `PascalCase` | `public int Health { get; private set; }` |
| 私有欄位（含 Inspector 序列化） | `_camelCase` | `private int _score;`、`[SerializeField] private TextMeshProUGUI _scoreText;` |
| 區域變數、參數 | `camelCase` | `int damageAmount` |
| 常數、`static readonly` | `PascalCase` | `private const int MaxLives = 3;` |
| 事件 | `PascalCase`，動詞過去式；觸發方法加 `On` 前綴 | `public event Action<int> ScoreChanged;` → `OnScoreChanged()` |
| 布林 | 以 `is` / `has` / `can` 開頭 | `_isPaused` |

- 檔名 `PascalCase.cs`，且與 MonoBehaviour 衍生類別名稱完全一致，否則掛載會失效。
- 禁止以 `public` 欄位取代 `[SerializeField] private`，不得破壞封裝。

## 2. 類別內成員順序

覆寫 `AGENTS.md` §3 的 CRUD 順序：欄位 → 屬性 → Unity 生命週期（`Awake`、`OnEnable`、`Start`、`Update`、`FixedUpdate`、`LateUpdate`、`OnDisable`、`OnDestroy`）→ 公開方法 → 私有輔助方法。

## 3. Inspector 與註解

- 使用 `[Header("...")]`、`[Space]` 分組 Inspector 欄位。
- 每個 `.cs` 檔案頂部（類別上方）用 `/// <summary>` 寫責任、聯動（依賴哪些場景物件、Prefab 或腳本）、邊界；**每個方法**（含 private、Unity 生命週期方法、事件處理）都用 `/// <summary>` 寫具體意義；`[SerializeField]` 欄位用 `[Tooltip("...")]` 說明用途與單位。
- 網路連線、帳號、存檔加密等資安相關腳本屬 S 級，逐步寫流程與每個安全設定的理由。
- **UI 一致性**：同一種互動（對話框、按鈕、確認、存檔提示）全專案只用同一個共用 Prefab 與腳本，新增前先找既有的，沒有就做成共用元件後全專案一起改用。

## 4. 效能與記憶體（Zero-GC）

- 禁止在 `Update`、`FixedUpdate`、`LateUpdate` 等高頻週期內使用 `new`、字串拼接、LINQ。
- 子彈、特效、音效等高頻生成與銷毀物件，必須使用物件池（Object Pooling），禁止頻繁 `Instantiate` / `Destroy`。
- `GetComponent`、`Find*`、`Camera.main` 的結果在 `Awake` / `Start` 快取，禁止在高頻週期重複呼叫。

## 5. 版控

- `.meta` 檔必須入版控；專案設定 Asset Serialization 為 Force Text、Version Control 為 Visible Meta Files。
- `.gitignore` 必須排除 `Library/`、`Temp/`、`Obj/`、`Logs/`、`UserSettings/`、`Builds/`。
- 大型二進位資產（貼圖、音訊、模型）建議使用 Git LFS，是否啟用由人類決定。

## 6. MCP

分析場景階層、Prefab 依賴、Broken References 或 Assembly 依賴且環境具備 Unity MCP 時，主動建議啟用。
