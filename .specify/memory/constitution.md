<!-- 
Sync Impact Report:
- Version: 0.1.0 (Initial) → 1.0.0 (MINOR bump: comprehensive governance framework established for multi-stack financial trading system)
- New Principles Added: 
  1. Multi-Stack Architecture Separation (Rust API + Python Models + Go Agents)
  2. Class-First Object-Oriented Design
  3. Function Documentation Standards (@description, @param, @return)
  4. Function Complexity Limit (20-30 lines max)
  5. Observability & Structured Logging
  6. Testing Discipline (TDD)
  7. Versioning & Breaking Changes
- Templates Updated: plan-template.md, spec-template.md, tasks-template.md
- Ratification Date: 2025-06-15 (inferred from project inception)
- Last Amended: 2025-12-15
-->

# Trinity 金融量化交易系統 Constitution

Trinity 是一個多技術協同的量化交易系統，集成 Rust（交易執行）、Python（世界模型）、Go（Agent 決策）技術棧。本 Constitution 明確架構分層、代碼質量標準、與治理流程。

---

## Core Principles

### I. Multi-Stack Architecture Separation

**不可協商的要求**：
- Rust 層（`xxx-api`）：GraphQL API 伺服器、訂單管理、風險計算
- Python 層（`xxx-model`）：世界模型、特徵提取、RAG 系統  
- Go 層（`xxx-agent`）：Agent 協調、決策流程、LLM 集成
- 前端層（`xxx-page`）：Web UI、即時儀表板、用戶交互
- 部署層（`xxx-deploy`）：Docker、Kubernetes、基礎設施程式碼

**分隔原則**：
- 每層獨立開發、測試、發布週期
- 層與層之間通過明確的協議通訊（GraphQL、gRPC、REST）
- 避免跨層直接依賴；使用適配層解耦

**理由**：多技術棧共存需要清晰邊界，防止相互污染與複雜度爆炸。按層分隔便於團隊並行開發、獨立部署、故障隔離。

---

### II. Class-First Object-Oriented Design

**不可協商的要求**：
- 所有業務邏輯必須封裝在類（Class）中
- 禁止全局函數與程序式代碼；需要工具函數時置於專用 Utility 類
- 類應單一職責；複雜類需拆分
- 構造函數明確依賴注入；避免隱藏耦合

**各層實現指南**：
- **Rust**：使用 `impl` 块、trait 組織方法；優先 Struct + impl 而非 fn
- **Python**：使用 `class` 定義業務對象；採用 dataclass 或 Pydantic Model
- **Go**：使用 receiver 方法；receiver 應是指針型，便於狀態修改

**理由**：類化架構提高代碼可維護性、可測性、重用性；便於依賴注入與解耦測試。

---

### III. Function Documentation Standards (JSDoc/DocString)

**不可協商的要求**：
- **@description**：函數單行簡述（用詞精確，無歧義）
- **@param**：每個參數類型、含義、默認值（若有）
- **@return**：返回類型、含義、異常情況
- **@example**：對複雜函數提供使用案例（可選但推薦）

**範例**（Rust）：
```rust
/// @description 計算投資組合風險加權價值 (Risk-Weighted Portfolio Value)
/// @param portfolio - 投資組合對象，包含持倉清單
/// @param confidence_level - 置信度（0.95 或 0.99）
/// @return 風險加權價值（浮點數），負表示風險溢價
fn calculate_portfolio_var(&self, portfolio: &Portfolio, confidence_level: f64) -> f64
```

**範例**（Python）：
```python
def calculate_portfolio_var(self, portfolio: Portfolio, confidence_level: float) -> float:
    """
    @description 計算投資組合風險加權價值
    @param portfolio: 投資組合對象
    @param confidence_level: 置信度 (0.95 或 0.99)
    @return: 風險加權價值（浮點數）
    """
```

**理由**：文檔規範確保代碼自說明，減少溝通成本；協助新加入者快速上手。

---

### IV. Function Complexity Limit (20–30 Lines)

**不可協商的要求**：
- 單一函數不應超過 20–30 行代碼（不計註解與空行）
- 超過此限時，必須拆分為更小的輔助函數
- 複雜邏輯應提取為 private/internal helper；保持公共 API 簡潔
- 巢狀迴圈/條件超過 2 層深度時，應抽象為命名良好的函數

**反例（不推薦）**：
```rust
fn execute_order(&mut self, order: Order) -> Result<()> {
    // 驗證訂單
    if order.quantity <= 0 { /* ... 5 行 */ }
    
    // 檢查風險
    let portfolio_var = /* ... 8 行風險計算 */;
    
    // 檢查餘額
    if self.balance < order.cost { /* ... 4 行 */ }
    
    // 執行交易
    /* ... 10 行執行邏輯 */
}  // 總計 > 30 行
```

**正例（推薦）**：
```rust
fn execute_order(&mut self, order: Order) -> Result<()> {
    self.validate_order(&order)?;
    self.check_risk_limits(&order)?;
    self.check_balance(&order)?;
    self.commit_transaction(&order)?;
    Ok(())
}
```

**理由**：短函數易測試、易理解、易維護；促進代碼重用與認知負荷最小化。

---

### V. Observability & Structured Logging

**不可協商的要求**：
- 關鍵操作必須記日誌：交易執行、風險突破、模型預測變動
- 日誌層級區分：DEBUG（開發）、INFO（正常流程）、WARN（異常但可恢復）、ERROR（致命）
- 日誌必須結構化（JSON），包含 timestamp、service、level、message、context
- 敏感信息（API 密鑰、完整帳號）禁止記日誌

**範例**（JSON 日誌）：
```json
{
  "timestamp": "2025-12-15T10:30:45.123Z",
  "service": "trading-api",
  "level": "INFO",
  "message": "Order executed successfully",
  "order_id": "ORD-12345",
  "symbol": "BTC-USD",
  "quantity": 0.5,
  "price": 42500,
  "duration_ms": 245
}
```

**理由**：結構化日誌便於監控、告警、故障排查；支持分佈式追蹤與性能分析。

---

### VI. Testing Discipline (TDD 光譜)

**不可協商的要求**：
- 新功能必須先寫測試（TDD）；測試失敗 → 實現 → 測試通過
- 單元測試覆蓋：業務邏輯、邊界情況、錯誤處理
- 集成測試覆蓋：跨層 API 呼叫、資料庫事務、消息隊列流程
- 每次提交 PR 前：`cargo test`（Rust）、`pytest`（Python）、`go test`（Go）必須全部通過

**各層測試要求**：
- **Rust**：unit + integration + benchmark（對性能敏感代碼）
- **Python**：unit + integration + property-based testing（數值模型）
- **Go**：unit + integration + mock 外部服務（LLM、APIs）

**理由**：測試驅動設計確保代碼品質、降低迴歸風險、加速反覆運算。

---

### VII. Versioning & Breaking Changes

**不可協商的要求**：
- 採用 SEMVER（MAJOR.MINOR.PATCH）：
  - **MAJOR**：破壞性 API 變更、重大架構調整、資料格式不相容
  - **MINOR**：新功能、非破壞性增強、新 Agent 集成
  - **PATCH**：緩衝修復、文檔更新、效能最佳化
- 破壞性變更前必須發佈一個 MINOR 版本，並標記舊 API 為 deprecated
- 每個層獨立版本控制；版本號在部署時明確記錄

**釋出流程**：
1. 開發分支合併到 `main` 時記錄變更日誌（CHANGELOG.md）
2. 標記 Git tag：`v1.2.3`
3. 更新相關層的 version 文件（Cargo.toml、setup.py、go.mod）
4. CI/CD 自動構建、測試、發佈至鏡像倉庫

**理由**：版本控制透明度便於追蹤變更、支援多版本共存、協助消費端升級規劃。

---

## Architecture & Technology Stack

### Multi-Layer Deployment Model

```
┌─────────────────┐
│  Layer 4: Agents (xxx-agent, Go)
│  Agent 決策、LLM 集成、工作流協調
└─────────────────┘
        ↓ GraphQL API call
┌─────────────────┐
│  Layer 3: API (xxx-api, Rust)
│  交易執行、風險計算、訂單管理
└─────────────────┘
        ↓ gRPC/FastAPI
┌─────────────────┐
│  Layer 2: Models (xxx-model, Python)
│  世界模型、RAG、特徵提取、預測
└─────────────────┘
        ↓ ETL
┌─────────────────┐
│  Layer 1: Data (xxx-deploy infrastructure)
│  Kafka、Redis、時序數據庫、向量庫
└─────────────────┘
```

### 技術棧選型

| 層級 | 組件 | 技術 | 目的 |
|------|------|------|------|
| Agent | 決策框架 | Go + Google ADK | Agent 協調、LLM 集成 |
| API | GraphQL | Rust (Leptos/Async-GraphQL) | 高性能 API、類型安全 |
| API | 數據庫驅動 | SQLx (Postgres) | 異步、類型安全查詢 |
| Model | 世界模型 | Python (PyTorch/JAX) | 複雜數值計算、模型訓練 |
| Model | 特徵提取 | Python (Pandas, NumPy) | 市場+輿情特徵 |
| Model | RAG | Python (LangChain) | 消息面檢索、增強生成 |
| Data | 消息隊列 | Kafka/RabbitMQ | 非同步事件流 |
| Data | 緩存 | Redis | 會話、速率限制、狀態 |
| Data | 時序 DB | InfluxDB/TimescaleDB | OHLCV、指標存儲 |
| Data | 向量庫 | Milvus/Pinecone | 輿情 Embedding 檢索 |
| Deploy | 容器化 | Docker + Docker Compose | 本地開發 |
| Deploy | 編排 | Kubernetes | 生產部署 |
| Frontend | UI | React/Vue (xxx-page) | 交互式儀表板 |

---

## Code Quality & Audit Standards

### Repository Structure

每層須遵守統一的目錄結構：

```
trinity-system/
├── xxx-api/            # Rust GraphQL API 層
│   ├── src/
│   │   ├── main.rs
│   │   ├── domain/     # 業務邏輯 (Order, Portfolio 等 Class)
│   │   ├── service/    # 服務層 (OrderService, RiskService 等)
│   │   ├── adapter/    # 適配層 (DB, Cache, External APIs)
│   │   ├── graphql/    # GraphQL resolvers
│   │   └── util/       # Utility 函數 (Trait implementations)
│   ├── tests/
│   └── Cargo.toml
│
├── xxx-model/          # Python 模型層
│   ├── src/
│   │   ├── models/     # 世界模型、RAG
│   │   ├── features/   # 特徵提取
│   │   ├── services/   # FastAPI 服務
│   │   └── utils/      # 工具函數
│   ├── tests/
│   └── setup.py
│
├── xxx-agent/          # Go Agent 層
│   ├── internal/       # 內部邏輯
│   ├── pkg/            # 公共包
│   ├── tests/
│   └── go.mod
│
├── xxx-page/           # React/Vue 前端
│   ├── src/
│   │   ├── components/
│   │   ├── pages/
│   │   ├── hooks/
│   │   └── utils/
│   ├── tests/
│   └── package.json
│
└── xxx-deploy/         # 部署配置
    ├── docker-compose.yml
    ├── k8s/
    ├── scripts/
    └── terraform/
```

### 代碼審查檢清單

每個 PR 須檢查：

- [ ] **遵守分層**：是否混用了不同層的邏輯？
- [ ] **類化設計**：業務邏輯都包裝在類中？
- [ ] **文檔規範**：所有公共方法都有 @description、@param、@return？
- [ ] **函數長度**：是否有超過 30 行的函數？
- [ ] **測試覆蓋**：新代碼對應的測試是否充分？
- [ ] **日誌記錄**：關鍵操作是否有結構化日誌？
- [ ] **無 TODOs**：程式碼中是否遺留了 TODO 註解（應完成或建立 Issue）？
- [ ] **型別安全**：是否善用靜態型別檢查（Rust、TypeScript）？

---

## Governance

### 決策與修訂流程

1. **提議**：在 GitHub Issues 中提交架構變更建議，標籤 `constitution-amendment`
2. **討論**：團隊討論 7 天，審視對既有代碼的影響
3. **通過**：取得至少 2 名 Maintainer 同意
4. **遷移計畫**：若涉及破壞性變更，須發佈過渡版本 (MINOR)
5. **更新記錄**：修改此文檔，記錄變更版本號與日期

### 合規檢查

- **每次合併**：自動執行檢查工具（linter、格式化、型別檢查）
- **每周回顧**：Team Lead 抽樣審查代碼是否遵守 Principles
- **季度審計**：檢視版本控制、測試覆蓋率、效能指標

### 豁免流程

若某個需求無法完全遵守本 Constitution，須：
1. 在 PR 中明確說明豁免理由
2. 取得 2+ Maintainers 核准
3. 在 CHANGELOG 中記錄豁免決定
4. 建立 Follow-up Issue 追蹤未來改進

---

**Version**: 1.0.0 | **Ratified**: 2025-06-15 | **Last Amended**: 2025-12-15
