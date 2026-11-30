# ai-agent-workflow

個人跨專案 AI 協作工程工作流中央倉庫（Private）。

- **目前版本**：`v1.0.0`（詳見 `VERSION`）
- **適用工具**：Antigravity（Gemini）、Claude Code、OpenAI Codex

## 使用方式

### 1. 在新專案導入
```bash
~/Documents/ai-agent-workflow/install.sh "<目標專案路徑>" --all
# 僅前端：--front ｜ 僅後端：--back ｜ 僅核心：不加旗標
```

### 2. 更新既有專案
```bash
git -C ~/Documents/ai-agent-workflow pull
~/Documents/ai-agent-workflow/install.sh "<目標專案路徑>" --update
```

> **安全隔離原則**：所有規則與 Skills 的修改一律在本倉庫完成並推上 GitHub，業務專案僅單向拉取，且透過 `.gitignore` 排除，絕不污染業務專案的 Git 歷史。
