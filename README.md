# Trinity 金融量化交易系統

Trinity 是一個多技術協同的量化交易系統，集成 Rust（交易執行）、Python（世界模型）、Go（Agent 決策）技術棧。

> **注意**：專案初期所有組件在同一個倉庫中。未來將按 Constitution 分層為：
> - `xxx-api` (Rust GraphQL)
> - `xxx-model` (Python ML)
> - `xxx-agent` (Go Agents)
> - `xxx-page` (Frontend)
> - `xxx-deploy` (Infrastructure)

## 📋 快速開始

### 前置條件

- Rust 1.75+
- Python 3.11+
- Go 1.21+
- Docker & Docker Compose
- Node.js 18+

### 專案結構

```
trinity-system/
├── src/                  # 統一開發目錄（初期）
│   ├── api/             # Rust GraphQL API 邏輯（未來 xxx-api）
│   ├── models/          # Python ML 模型（未來 xxx-model）
│   ├── agents/          # Go Agent 邏輯（未來 xxx-agent）
│   └── frontend/        # React/Vue UI（未來 xxx-page）
├── tests/               # 統一測試目錄
│   ├── unit/
│   ├── integration/
│   └── contract/
├── infra/               # 基礎設施配置（未來 xxx-deploy）
│   ├── docker-compose.yml
│   ├── k8s/
│   └── terraform/
├── docs/                # 文檔
├── scripts/             # 工具腳本
├── .specify/            # Speckit 配置與模板
└── specs/               # 功能規格文檔
```

## 🏗️ 架構原則

遵循 **Trinity Constitution v1.0.0**：

1. **多棧分層** - 各技術棧邊界清晰
2. **類化設計** - 所有業務邏輯在類中
3. **函數規範** - @description、@param、@return 必須
4. **複雜度限制** - 函數不超過 20-30 行
5. **測試驅動** - TDD 強制執行
6. **結構化日誌** - JSON 格式記錄
7. **版本管理** - SEMVER + 變更追蹤

詳見：[.specify/memory/constitution.md](./.specify/memory/constitution.md)

## 🚀 開發工作流

### 新功能規格

```bash
# 執行 speckit.specify 命令進行初始化
/speckit.specify "Add order management system for trading execution"
```

此命令將：
1. 提取短名稱（e.g., `order-management`）
2. 檢查現有分支編號
3. 建立特徵分支 `1-order-management`
4. 初始化 spec 文檔

### 規格詳細化

```bash
/speckit.clarify
```

互動式澄清模糊需求（最多 3 個問題）

### 實現規劃

```bash
/speckit.plan
```

生成：
- 技術研究 (research.md)
- 數據模型 (data-model.md)
- API 合約 (contracts/)
- 快速開始指南 (quickstart.md)

### 任務分解

```bash
/speckit.tasks
```

根據規格和計劃生成分層的任務列表

## 🔍 代碼審查檢清單

每個 PR 必須檢查（見 Constitution）：

- [ ] 遵守分層
- [ ] 類化設計
- [ ] 文檔規範
- [ ] 函數長度
- [ ] 測試覆蓋
- [ ] 日誌記錄
- [ ] 無 TODO
- [ ] 型別安全

## 📦 依賴管理

### Rust

```bash
cd src/api
cargo add [dependency]
```

### Python

```bash
cd src/models
pip install -r requirements.txt
# 或新增: pip install [package] && pip freeze > requirements.txt
```

### Go

```bash
cd src/agents
go get [module]
```

## 🧪 測試

```bash
# Rust
cargo test

# Python
pytest tests/

# Go
go test ./...

# 全部
./scripts/test-all.sh
```

## 📝 版本控制

採用 **SEMVER**：

```
v[MAJOR].[MINOR].[PATCH]
```

- **MAJOR**: 破壞性 API 變更
- **MINOR**: 新功能（向後相容）
- **PATCH**: 緩衝修復

查看 CHANGELOG.md 瞭解變更歷史。

## 🤝 貢獻

1. 新特徵從 `/speckit.specify` 開始
2. 遵守 Trinity Constitution v1.0.0
3. PR 時驗證代碼審查檢清單
4. 通過所有 CI 檢查

## 📚 參考

- [Constitution](./.specify/memory/constitution.md) - 治理與代碼標準
- [快速開始指南](./.docs/quick-start-guide.md) - 技術棧詳解
- [架構計劃](./.docs/trading-arch-plan.md) - 完整系統設計

## 📄 License

[待定]

---

**Version**: 0.1.0 | **Last Updated**: 2025-12-15
