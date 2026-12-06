# Mermaid 範本（HUD 與 neutral 兩種風格）

以下 §1、§2 為 **HUD 風格**；§3 為 **neutral 風格**。同一專案只選一種。

## 1. Flowchart 範本

````markdown
```mermaid
%%{init: {
  'theme': 'dark',
  'themeVariables': {
    'darkMode': true,
    'background': '#030712',
    'primaryColor': '#0b0f19',
    'primaryTextColor': '#f8fafc',
    'primaryBorderColor': '#00f0ff',
    'lineColor': '#00f0ff',
    'textColor': '#f8fafc',
    'edgeLabelBackground': '#0b0f19',
    'tertiaryColor': '#0b0f19'
  },
  'themeCSS': '.edgeLabel, .edgeLabel rect, .edgeLabel span, .labelBkg { background: #0b0f19 !important; background-color: #0b0f19 !important; fill: #0b0f19 !important; border: 1px solid #1e293b !important; } .edgeLabel, .edgeLabel span { color: #38bdf8 !important; fill: #38bdf8 !important; font-weight: 600 !important; font-size: 11px !important; } .cluster rect { stroke: #00f0ff !important; stroke-width: 1.5px !important; stroke-dasharray: 4 2 !important; fill: #060a14 !important; rx: 4px !important; ry: 4px !important; } .cluster text, .cluster span.nodeLabel { fill: #00f0ff !important; color: #00f0ff !important; font-weight: 700 !important; font-size: 13px !important; } rect, .node rect, rect.actor { rx: 2px !important; ry: 2px !important; }',
  'flowchart': { 'curve': 'linear' }
}}%%
flowchart LR
    classDef hudCard fill:#0b0f19,stroke:#00f0ff,stroke-width:1.5px,color:#f8fafc,rx:2px,ry:2px;
    A["起點步驟"]:::hudCard -->|"連線說明"| B["終點步驟"]:::hudCard
```
````

## 2. ERD 範本

````markdown
```mermaid
%%{init: {
  'theme': 'dark',
  'themeVariables': {
    'darkMode': true,
    'background': '#030712',
    'primaryColor': '#0b0f19',
    'primaryTextColor': '#f8fafc',
    'primaryBorderColor': '#00f0ff',
    'lineColor': '#00f0ff',
    'textColor': '#f8fafc',
    'attributeBackgroundColorOdd': '#060a14',
    'attributeBackgroundColorEven': '#0b0f19'
  },
  'themeCSS': '.er.relationshipLabelBox { fill: none !important; stroke: none !important; display: none !important; } .er.relationshipLabel { fill: #ffffff !important; color: #ffffff !important; } rect, .node rect, rect.actor { rx: 0px !important; ry: 0px !important; }'
}}%%
erDiagram
    TABLE_A ||--o{ TABLE_B : "關係說明"
```
````

## 3. neutral 風格範本

使用 Mermaid 內建的 `neutral` 主題，不指定背景色，在 GitHub 淺色與深色主題下都能閱讀。

````markdown
```mermaid
%%{init: { 'theme': 'neutral', 'flowchart': { 'curve': 'linear' } }}%%
flowchart LR
    A["起點步驟"] -->|"連線說明"| B["終點步驟"]
```
````

````markdown
```mermaid
%%{init: { 'theme': 'neutral' }}%%
erDiagram
    TABLE_A ||--o{ TABLE_B : "關係說明"
```
````
