# 🏗️ 金融量化交易系統 - 完整技術架構與分階段實施計畫

**目標**：構建一個穩定、實用、創新的量化交易系統  
**技術棧**：Rust（交易執行） + Python（世界模型） + Go（Agent） + GraphQL（API）  
**核心特點**：多技術協同、源碼級世界模型、消息面集成、Agent 決策框架

---

## 第一部分：整體系統架構

```
┌──────────────────────────────────────────────────────────────────────────────┐
│                        層 4：策略與決策層（Agent 層）                           │
│  ┌─────────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │  Analyzer Agent │  │ Trader Agent │  │ Risk Manager │  │ Sentiment    │  │
│  │  (市場分析)     │  │ (交易決策)   │  │ (風險控制)   │  │ Agent(輿情)  │  │
│  │   Go + LLM      │  │  Go + LLM    │  │  Go + LLM    │  │  Go + LLM    │  │
│  └─────────────────┘  └──────────────┘  └──────────────┘  └──────────────┘  │
│         ↓ 查詢世界模型預測、不確定性、情景模擬 ↓                            │
│  ┌─────────────────────────────────────────────────────────────────────────┐ │
│  │              Google ADK - Agentic Platform (Agent Orchestration)         │ │
│  │  負責：Agent 協作、決策流程、上下文管理、API 調用                        │ │
│  └─────────────────────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────────────────────┘
                    ↓ 調用 GraphQL API 獲取預測 & 執行交易 ↓
┌──────────────────────────────────────────────────────────────────────────────┐
│                 層 3：核心計算與 API 層（Rust + GraphQL）                       │
│  ┌────────────────────┐  ┌─────────────────────────────────────────────────┐ │
│  │  Rust 交易執行引擎  │  │         GraphQL API Server (Rust - Leptos)    │ │
│  │  ├─ 訂單管理系統    │  │  ├─ worldModelPredict()：世界模型預測接口     │ │
│  │  ├─ 風險管理引擎    │  │  ├─ getMarketState()：當前市場狀態           │ │
│  │  ├─ 連接性管理      │  │  ├─ getSentimentSignals()：輿情信號          │ │
│  │  ├─ 高精度計算      │  │  ├─ executeOrder()：下單接口                 │ │
│  │  └─ 日誌審計        │  │  ├─ getPortfolioState()：投組狀態            │ │
│  │  (性能、穩定)       │  │  └─ scenarioAnalysis()：情景分析              │ │
│  └────────────────────┘  └─────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────────────────────┘
                ↓ 調用世界模型 & 獲取數據源 ↓
┌──────────────────────────────────────────────────────────────────────────────┐
│               層 2：世界模型 & 數據處理層（Python 核心）                         │
│  ┌──────────────────────────────┐  ┌──────────────────────────────────────┐ │
│  │   市場+輿情金融世界模型       │  │     RAG 系統（消息面蒐集 & 檢索）     │ │
│  │  ┌─────────────────────────┐ │  │  ┌────────────────────────────────┐ │ │
│  │  │ 1. Encoder 層           │ │  │  │ 文檔提取：                     │ │ │
│  │  │  ├─ 市場特徵編碼         │ │  │  │ ├─ 新聞爬蟲（RSS/API）       │ │ │
│  │  │  └─ 輿情特徵編碼         │ │  │  │ ├─ Twitter/X 流爬取         │ │ │
│  │  ├─ 2. Dynamics 層（核心） │ │  │  │ ├─ PTT/Discord 抓取         │ │ │
│  │  │  ├─ TimesFM/FinCast    │ │  │  │ └─ 研報/財經新聞整合         │ │ │
│  │  │  └─ 狀態轉移預測        │ │  │  ├────────────────────────────────┤ │ │
│  │  ├─ 3. Decoder 層          │ │  │  │ 向量化 & 存儲：               │ │ │
│  │  │  ├─ 未來價格路徑         │ │  │  │ ├─ Embedding（sentence-bert）│ │ │
│  │  │  ├─ 波動率預測          │ │  │  │ ├─ Milvus/Pinecone 向量庫   │ │ │
│  │  │  └─ 風險指標            │ │  │  │ └─ Metadata 管理（時間、來源）│ │ │
│  │  └─────────────────────────┘ │  │  ├────────────────────────────────┤ │ │
│  │                              │  │  │ 檢索 & 增強：                 │ │ │
│  │  微調框架：                   │  │  │ ├─ BM25 + 向量混合檢索      │ │ │
│  │  ├─ LoRA 微調               │  │  │ ├─ 時間加權排序             │ │ │
│  │  ├─ 領域數據訓練             │  │  │ └─ LLM 生成交易摘要          │ │ │
│  │  └─ 領域適應                │  │  └────────────────────────────────┘ │ │
│  └──────────────────────────────┘  └──────────────────────────────────────┘ │
│                                                                              │
│  通信：FastAPI/gRPC 暴露世界模型預測接口 → Rust GraphQL 調用               │
└──────────────────────────────────────────────────────────────────────────────┘
                        ↓ 消費與管理 ↓
┌──────────────────────────────────────────────────────────────────────────────┐
│               層 1：數據源 & 基礎設施層                                         │
│  ┌──────────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐ │
│  │  市場數據源      │  │  輿情數據源  │  │ 消息隊列 MQ  │  │ 向量數據庫   │ │
│  │  ├─ yfinance    │  │  ├─ 新聞 API │  │  ├─ Kafka   │  │ ├─ Milvus  │ │
│  │  ├─ CoinGecko   │  │  ├─ Twitter │  │  ├─ RabbitMQ│  │ ├─ Pinecone│ │
│  │  ├─ Binance API │  │  ├─ PTT爬蟲 │  │  └─ Redis   │  │ └─ Weaviate│ │
│  │  └─ CCXT 統一層 │  │  └─ RSS     │  │             │  │             │ │
│  └──────────────────┘  └──────────────┘  └──────────────┘  └──────────────┘ │
│  ┌────────────────────┐  ┌──────────────────────────────────────────────────┐ │
│  │  時間序列數據庫    │  │  監控與日誌系統                                  │ │
│  │  ├─ InfluxDB      │  │  ├─ Prometheus（性能監控）                       │ │
│  │  ├─ TimescaleDB   │  │  ├─ ELK Stack（日誌分析）                       │ │
│  │  └─ QuestDB       │  │  └─ Jaeger（分佈式追蹤）                        │ │
│  └────────────────────┘  └──────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────────────────────┘
```

---

## 第二部分：技術棧詳細分解

### 🦀 **層 3a：Rust 交易執行層（核心穩定性保障）**

**責任**：
- 高性能訂單管理
- 風險實時計算
- 交易邏輯執行
- 延遲敏感操作

**技術選型**：
```
leptos           → GraphQL Server（Web 框架 + UI）
tokio            → 異步運行時（支持高並發）
sqlx             → 類型安全的 DB 驅動
redis-rs         → 緩存與狀態管理
serde/bincode    → 高效序列化
uuid             → 訂單 ID 生成
chrono           → 高精度時間
```

**核心模塊設計**：
```
src/
├── trading/
│   ├── order.rs          # 訂單結構、驗證、狀態機
│   ├── portfolio.rs       # 投組管理、頭寸計算
│   ├── risk.rs           # VaR、回撤、槓桿控制
│   └── execution.rs      # 實際下單邏輯
├── api/
│   ├── graphql.rs        # GraphQL schema 與 resolvers
│   └── grpc.rs           # gRPC 接口（可選，與 Go Agent 通信）
├── storage/
│   ├── models.rs         # 數據庫模型
│   └── queries.rs        # SQL 查詢
└── config/
    └── settings.rs       # 配置管理
```

**關鍵特性**：
- ✅ 無 runtime GC 自動停頓 → 低延遲
- ✅ 內存安全（編譯時借用檢查）
- ✅ 類型系統強（減少運行時錯誤）
- ✅ 並發原語豐富（Tokio，無數據競爭）

---

### 🐍 **層 2a：Python 世界模型層（創新核心）**

**責任**：
- 市場狀態表示與預測
- 輿情特徵整合
- 時間序列模型訓練
- 情景模擬

**技術選型**：
```
PyTorch              → 深度學習框架（動態圖）
huggingface_hub      → FinCast/TimesFM/Kronos 模型加載
transformers         → 預訓練模型微調工具
fastapi              → 高性能 API（暴露預測接口）
pydantic             → 數據驗證
sqlalchemy           → ORM
```

**核心模塊設計**：
```
src/
├── world_model/
│   ├── encoder.py        # 市場+輿情 state encoder
│   ├── dynamics.py       # TimesFM/FinCast backbone
│   ├── decoder.py        # 價格/波動率解碼器
│   ├── training.py       # 微調邏輯
│   └── inference.py      # 推理服務
├── features/
│   ├── market_features.py  # OHLCV、技術指標
│   ├── sentiment_features.py # 情緒分數、主題向量
│   └── feature_store.py   # 特徵管理
├── rag/
│   ├── news_crawler.py   # 新聞爬蟲（RSS、API）
│   ├── embedding.py      # 向量化
│   ├── vector_db.py      # Milvus 連接
│   └── retriever.py      # RAG 檢索邏輯
├── api/
│   └── server.py         # FastAPI 端點
└── config/
    └── settings.py
```

**預測接口示例**（FastAPI）：
```python
@app.post("/predict")
async def predict(request: PredictionRequest):
    """
    輸入：過去 T 天的 (market_features, sentiment_features)
    輸出：未來 H 步的價格分佈、波動率、VaR
    """
    z_seq = encoder(request.market, request.sentiment)
    z_next = dynamics(z_seq)
    pred = decoder(z_next)
    return {
        "price_forecast": pred.price,
        "volatility": pred.volatility,
        "var_95": pred.var,
        "uncertainty": pred.uncertainty
    }
```

---

### 🔵 **層 3b & 4：Go Agent 層 + Google ADK（決策大腦）**

**責任**：
- 多 Agent 協作
- 實時決策生成
- 自適應策略
- API 編排

**技術選型**：
```
google-cloud-go      → Google ADK SDK
gin                  → Web 框架
sqlc                 → 類型安全 SQL
protobuf             → 與 Rust gRPC 通信
logger/zap           → 結構化日誌
```

**Agent 架構**：
```
agents/
├── market_analyzer.go      # 市場狀態分析 Agent
├── sentiment_analyzer.go   # 輿情解析 Agent
├── risk_manager.go         # 風險評估 Agent
├── trader.go               # 交易決策 Agent
├── orchestrator.go         # Agent 協調層（Google ADK）
└── tool/
    ├── world_model_client.go  # 調用 Python 世界模型
    ├── market_data_fetcher.go # 市場數據獲取
    └── rag_retriever.go       # 調用 RAG 系統
```

**Google ADK 用法示例**：
```go
// 定義工具（Tools）
tools := []string{
    "world_model_predict",     // 調用世界模型
    "fetch_market_data",       // 獲取市場數據
    "retrieve_sentiment_news", // RAG 檢索新聞
    "execute_trade",           // 下單
    "get_risk_metrics",        // 風控指標
}

// 創建 Agent
agent := adkClient.CreateAgent(&pb.AgentConfig{
    Name: "TradingAgent",
    Tools: tools,
    SystemPrompt: "你是一個金融交易決策 Agent...",
})

// Agent 自主決策流程
decision := agent.Run(context.Background(), &pb.AgentInput{
    UserQuery: "根據當前市場和新聞，給出交易建議",
    History: conversationHistory,
})
```

---

### 🔀 **層 2b：RAG 系統（消息面集成）**

**責任**：
- 實時新聞爬取
- 輿情向量化
- 檢索增強生成
- 市場信號提取

**工作流**：
```
新聞源（RSS/API/爬蟲）
    ↓ [每天 / 每小時 定時更新]
爬蟲 & 清洗（news_crawler.py）
    ↓
文本向量化（Sentence-BERT）
    ↓
存儲到 Milvus/Pinecone（with metadata：時間、來源）
    ↓ [查詢時]
BM25 + 向量混合檢索
    ↓
時間加權排序（最新消息優先）
    ↓
LLM 摘要與交易信號提取（用 GPT-4 或本地 LLM）
    ↓
返回給 Agent 與世界模型
```

**技術選型**：
```
langchain          → RAG 框架
milvus             → 向量數據庫（開源、高效）
sentence-transformers → Embedding 模型
news APIs:
  - NewsAPI
  - Finnhub
  - AlphaVantage
爬蟲:
  - feedparser      → RSS 解析
  - tweepy          → Twitter API
  - PTT 爬蟲        → 自己寫簡單爬蟲
```

---

## 第三部分：分階段實施計畫

### **階段 0：前期準備（第 1-2 週）**

**任務**：
- [ ] 環境搭建（Rust、Python、Go 工具鏈）
- [ ] GitHub repo 初始化（分支策略、CI/CD）
- [ ] 數據源集成測試（yfinance、新聞 API）
- [ ] 系統設計文檔完成

**交付物**：
- Docker Compose 配置文件（包括 Postgres、Redis、Milvus）
- README 和開發指南

---

### **階段 1：Rust GraphQL API 框架搭建（第 2-3 週）**

**目標**：建立高性能 API 層，支持世界模型查詢與交易執行

**任務**：
- [ ] **Leptos + GraphQL 基礎**
  ```
  cargo new trading-api --template leptos
  cargo add async-graphql async-graphql-axum tokio
  ```
  
- [ ] **定義 GraphQL Schema**
  ```graphql
  type Query {
    worldModelPredict(
      marketFeatures: [Float!]!
      sentimentFeatures: [Float!]!
      horizon: Int!
    ): PredictionResult!
    
    marketState(symbol: String!): MarketSnapshot!
    sentimentSignals(symbol: String!): SentimentAnalysis!
    portfolioState: Portfolio!
  }
  
  type Mutation {
    executeOrder(symbol: String!, quantity: Float!, price: Float!): OrderResult!
    cancelOrder(orderId: String!): Boolean!
  }
  ```

- [ ] **實現訂單管理系統**
  ```rust
  pub struct Order {
      id: Uuid,
      symbol: String,
      quantity: f64,
      price: f64,
      status: OrderStatus,
      created_at: DateTime<Utc>,
  }
  
  impl Order {
      pub fn validate(&self) -> Result<()> {
          if self.quantity <= 0.0 { return Err("Invalid quantity"); }
          // ...
          Ok(())
      }
  }
  ```

- [ ] **連接 Python 世界模型**（HTTP 客戶端）
  ```rust
  pub async fn call_world_model(
      market_features: Vec<f64>,
      sentiment_features: Vec<f64>,
  ) -> Result<Prediction> {
      let client = reqwest::Client::new();
      let response = client
          .post("http://localhost:8000/predict")
          .json(&json!({
              "market": market_features,
              "sentiment": sentiment_features,
          }))
          .send()
          .await?;
      // 解析結果
  }
  ```

**交付物**：
- GraphQL 服務啟動，可被客戶端查詢
- 訂單存儲在 PostgreSQL
- 與 Python API 的集成測試通過

---

### **階段 2：Python 世界模型實現（第 3-5 週）**

**目標**：實現市場+輿情世界模型，提供實時預測

**任務**：
- [ ] **Encoder 設計與實現**
  ```python
  class MarketSentimentEncoder(nn.Module):
      def __init__(self, market_dim, sentiment_dim, latent_dim):
          super().__init__()
          self.market_encoder = nn.Sequential(
              nn.Linear(market_dim, 128),
              nn.ReLU(),
              nn.Linear(128, latent_dim // 2)
          )
          self.sentiment_encoder = nn.Sequential(
              nn.Linear(sentiment_dim, 64),
              nn.ReLU(),
              nn.Linear(64, latent_dim // 2)
          )
      
      def forward(self, market, sentiment):
          m = self.market_encoder(market)
          s = self.sentiment_encoder(sentiment)
          return torch.cat([m, s], dim=-1)
  ```

- [ ] **Dynamics 模型集成**
  - 選擇 TimesFM / FinCast / Kronos 其一（推薦 TimesFM 易用）
  - 或自實現輕量 Transformer / GRU

- [ ] **訓練管道**
  ```python
  def train_world_model(
      train_loader,
      val_loader,
      epochs=100,
  ):
      model = WorldModel(...)
      optimizer = torch.optim.AdamW(model.parameters())
      
      for epoch in range(epochs):
          for batch in train_loader:
              loss = model(batch)
              loss.backward()
              optimizer.step()
          
          val_loss = evaluate(model, val_loader)
          logger.info(f"Epoch {epoch}: val_loss={val_loss}")
  ```

- [ ] **FastAPI 推理服務**
  ```python
  @app.post("/predict")
  async def predict(request: PredictionRequest):
      with torch.no_grad():
          z_seq = encoder(request.market, request.sentiment)
          z_next = dynamics(z_seq)
          output = decoder(z_next)
      
      return {
          "price_forecast": output.price.tolist(),
          "volatility": float(output.volatility),
          "uncertainty": float(output.uncertainty),
      }
  ```

**交付物**：
- 訓練完成的模型檢查點
- FastAPI 服務運行，接受 Rust 的查詢
- 預測質量評估（MAE、方向準確率等）

---

### **階段 3：RAG 系統集成（第 5-7 週）**

**目標**：實現消息面蒐集與檢索

**任務**：
- [ ] **新聞爬蟲**
  ```python
  class NewsCrawler:
      def __init__(self):
          self.news_apis = [NewsAPI(), Finnhub(), ...]
      
      async def fetch_daily(self):
          news_list = []
          for api in self.news_apis:
              items = await api.fetch_today()
              news_list.extend(items)
          return news_list
  ```

- [ ] **向量化與存儲**
  ```python
  async def vectorize_and_store(news_items):
      embeddings = model.encode([n.text for n in news_items])
      
      for news, emb in zip(news_items, embeddings):
          milvus_client.insert(
              news_id=news.id,
              vector=emb,
              metadata={
                  "title": news.title,
                  "source": news.source,
                  "timestamp": news.published_at,
              }
          )
  ```

- [ ] **檢索接口**
  ```python
  def retrieve_relevant_news(
      symbol: str,
      query: str,
      top_k: int = 5,
  ) -> List[NewsItem]:
      # 混合檢索：BM25 + 向量
      bm25_results = bm25_index.search(query, top_k)
      vector_results = milvus_client.search(encode(query), top_k)
      
      # 合併與排序
      combined = merge_and_rank_by_time(bm25_results, vector_results)
      return combined[:top_k]
  ```

**交付物**：
- 日均 500+ 條新聞抓取與存儲
- 檢索延遲 < 100ms
- 情緒打分集成

---

### **階段 4：Go Agent 框架實現（第 7-9 週）**

**目標**：多 Agent 協作決策

**任務**：
- [ ] **基礎 Agent 框架**
  ```go
  type Agent struct {
      Name string
      Role string // "analyzer", "trader", "risk_manager"
      LLM  *openai.Client
      Tools map[string]ToolFunc
  }
  
  func (a *Agent) Execute(ctx context.Context, input string) (string, error) {
      // Agent 自主推理與工具調用
      // 使用 Google ADK 進行協作
  }
  ```

- [ ] **Google ADK 集成**
  ```go
  import "cloud.google.com/go/genai"
  
  client, _ := genai.NewClient(ctx, "your-project-id")
  agent := client.Agent(...)
  agent.RegisterTools([]string{
      "world_model_predict",
      "fetch_market_data",
      "execute_trade",
  })
  ```

- [ ] **Agent 協調邏輯**
  ```go
  func (orch *Orchestrator) RunTradingCycle(ctx context.Context) error {
      // 1. Market Analyzer 分析市場
      mktAnalysis := orch.agents["market_analyzer"].Run(...)
      
      // 2. Sentiment Analyzer 分析輿情
      sentimentAnalysis := orch.agents["sentiment_analyzer"].Run(...)
      
      // 3. Risk Manager 評估風險
      riskAssessment := orch.agents["risk_manager"].Run(...)
      
      // 4. Trader 決策並下單
      decision := orch.agents["trader"].Run(
          ctx,
          fmt.Sprintf(
              "市場:%s, 輿情:%s, 風險:%s, 給出交易決策",
              mktAnalysis, sentimentAnalysis, riskAssessment,
          ),
      )
      
      return orch.executeDecision(ctx, decision)
  }
  ```

**交付物**：
- 4 個 Agent（Analyzer、Sentiment、Risk、Trader）正常運行
- 決策流程自動化，延遲 < 2 秒
- 決策審計日誌完整

---

### **階段 5：系統集成與回測（第 9-10 週）**

**目標**：全系統聯動，進行歷史回測驗證

**任務**：
- [ ] **端到端集成測試**
  ```
  User Query (Go Agent)
    → Google ADK Orchestrator
    → Call World Model (Python)
    → Fetch Sentiment (RAG)
    → Risk Calculation (Rust)
    → Execute Order (Rust)
    → Return Decision
  ```

- [ ] **回測框架**
  ```python
  def backtest(
      start_date: str,
      end_date: str,
      strategy: Callable,
  ):
      results = []
      for date in date_range(start_date, end_date):
          decision = strategy(market_state[date])
          outcome = execute(decision, prices[date])
          results.append(outcome)
      
      return evaluate(results)  # 計算 Sharpe、MDD 等
  ```

- [ ] **對比實驗**
  - Baseline：無世界模型（傳統技術分析）
  - Baseline：無 RAG（僅市場數據）
  - 實驗組：完整系統

**交付物**：
- 回測結果與對比分析
- 性能指標（收益率、Sharpe、MDD、勝率）
- 詳細的決策審計日誌

---

## 第四部分：關鍵問題解答

### **Q1：是否需要 RAG？**

**答**：✅ **需要，且關鍵**

- **為什麼**：
  - 消息面是市場短期波動的重要驅動力
  - 傳統時序模型無法捕捉「黑天鵝」事件
  - RAG 提供實時上下文，提升 Agent 決策質量

- **如何實現**（最小化版）：
  1. 抓取 RSS（新聞源）+ Twitter API
  2. 用 Sentence-BERT 向量化
  3. 簡單 faiss 向量搜索（不用 Milvus）
  4. LLM 提取交易信號

- **成本**：可接受（開源方案全免費）

---

### **Q2：源碼級世界模型如何實現？**

**答**：**在 Python 層實現，通過 FastAPI 暴露**

```python
# 源碼級設計 = 能看到完整的模型邏輯與狀態轉移
class WorldModel:
    def __init__(self):
        self.encoder = MarketSentimentEncoder(...)  # 可看、可修改
        self.dynamics = TransformerDynamics(...)     # 可看、可修改
        self.decoder = PriceDecoder(...)             # 可看、可修改
    
    def forward(self, market_seq, sentiment_seq):
        z = self.encoder(market_seq, sentiment_seq)      # 源碼級透明
        z_next = self.dynamics(z)                        # 狀態轉移可視化
        pred = self.decoder(z_next)                      # 預測結果可解釋
        return pred

# Rust 只負責調用，不涉及模型邏輯
// Rust: 高性能執行層
async fn call_world_model(...) {
    let pred = python_api.predict(...).await?;
    // 使用結果，不修改邏輯
}
```

---

### **Q3：Rust + Python + Go 如何協調？**

**答**：**分層 + API 邊界清晰**

```
層 4（決策）：Go Agent → Google ADK
   ↓↓↓ 決策指令（決定買/賣/風控）
層 3（API）：Rust GraphQL → 統一查詢接口
   ↓↓↓ 預測查詢 / 下單指令
層 2（計算）：Python World Model + RAG
   ↓↓↓ 數據與結果
層 1（數據）：DB、MQ、向量庫
```

**通信協議**：
- Rust ↔ Python：HTTP/REST（FastAPI）
- Rust ↔ Go：gRPC（可選，低延遲）
- Rust ↔ DB：PostgreSQL 驅動
- Python ↔ Vector DB：Python SDK

---

### **Q4：系統穩定性如何保證？**

**答**：**多層次設計**

| 層級 | 穩定性措施 |
|------|----------|
| **Rust層** | 類型系統 + 無 GC 暫停 + 借用檢查 |
| **API層** | 熔斷器、重試、超時、速率限制 |
| **Python層** | Model versioning、A/B 測試、gradual rollout |
| **Agent層** | 決策審計、人工干預、緊急止損 |
| **Infrastructure** | 冗餘、監控告警、自動回滾 |

---

### **Q5：應該從哪一步開始？**

**答**：**按優先級**

✅ **立即開始（第 1 週）**：
1. 搭建 Rust GraphQL API 框架
2. 集成 yfinance 數據
3. 簡單的訂單管理系統

✅ **第 2-3 週**：
4. Python 世界模型（先用預訓練 TimesFM）
5. FastAPI 推理服務

✅ **第 4-5 週**：
6. Go Agent 框架（可先用 OpenAI API，暫不用 Google ADK）
7. RAG 最小化版本

✅ **第 6+ 週**：
8. 完整 Google ADK 集成
9. 系統回測與優化

---

## 第五部分：完整代碼框架示例

### **Rust 訂單結構（核心）**
```rust
use chrono::{DateTime, Utc};
use uuid::Uuid;

#[derive(Debug, Clone)]
pub enum OrderStatus {
    Pending,
    Filled,
    PartiallyFilled,
    Cancelled,
    Error(String),
}

pub struct Order {
    pub id: Uuid,
    pub symbol: String,
    pub quantity: f64,
    pub price: f64,
    pub status: OrderStatus,
    pub created_at: DateTime<Utc>,
    pub world_model_signal: f64,  // 世界模型置信度
    pub risk_level: f64,           // 風險評分
}

impl Order {
    pub fn new(symbol: String, quantity: f64, price: f64) -> Self {
        Self {
            id: Uuid::new_v4(),
            symbol,
            quantity,
            price,
            status: OrderStatus::Pending,
            created_at: Utc::now(),
            world_model_signal: 0.0,
            risk_level: 0.0,
        }
    }

    pub fn validate(&self) -> Result<(), String> {
        if self.quantity <= 0.0 {
            return Err("Quantity must be positive".into());
        }
        if self.price <= 0.0 {
            return Err("Price must be positive".into());
        }
        // 風控檢查
        if self.risk_level > 0.8 {
            return Err("Risk level too high".into());
        }
        Ok(())
    }

    pub fn execute(&mut self) -> Result<(), String> {
        self.validate()?;
        // 實際下單邏輯
        self.status = OrderStatus::Filled;
        Ok(())
    }
}
```

### **Python 世界模型最小化版本**
```python
import torch
import torch.nn as nn
from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI()

# 簡單版世界模型
class WorldModel(nn.Module):
    def __init__(self, market_dim=10, sentiment_dim=5, latent_dim=32):
        super().__init__()
        self.encoder = nn.Sequential(
            nn.Linear(market_dim + sentiment_dim, 64),
            nn.ReLU(),
            nn.Linear(64, latent_dim)
        )
        self.dynamics = nn.LSTM(latent_dim, 64, batch_first=True)
        self.decoder = nn.Sequential(
            nn.Linear(64, 32),
            nn.ReLU(),
            nn.Linear(32, 1)  # 預測下一日漲跌
        )
    
    def forward(self, market, sentiment):
        x = torch.cat([market, sentiment], dim=-1)
        z = self.encoder(x)
        z = z.unsqueeze(1)  # (batch, 1, latent_dim)
        _, (h, _) = self.dynamics(z)
        pred = self.decoder(h.squeeze(0))
        return pred

model = WorldModel()

class PredictionRequest(BaseModel):
    market_features: list[float]
    sentiment_features: list[float]

@app.post("/predict")
async def predict(req: PredictionRequest):
    market = torch.tensor([req.market_features], dtype=torch.float32)
    sentiment = torch.tensor([req.sentiment_features], dtype=torch.float32)
    
    with torch.no_grad():
        pred = model(market, sentiment)
    
    return {
        "prediction": float(pred.item()),
        "timestamp": "2025-12-15",
    }
```

### **Go Agent 協調器**
```go
package main

import (
	"context"
	"fmt"
)

type Agent struct {
	Name string
	Role string
}

type Orchestrator struct {
	agents map[string]*Agent
}

func (orch *Orchestrator) RunTradingCycle(ctx context.Context) error {
	// 1. 調用世界模型
	worldModelPred := orch.callWorldModel(ctx)
	fmt.Printf("World Model Prediction: %+v\n", worldModelPred)
	
	// 2. 檢索相關新聞
	news := orch.retrieverNews(ctx, "AAPL")
	fmt.Printf("Retrieved News: %d items\n", len(news))
	
	// 3. Agent 協作決策
	decision := orch.agents["trader"].Decide(
		ctx,
		worldModelPred,
		news,
	)
	
	// 4. 執行交易
	result := orch.executeOrder(ctx, decision)
	return result
}

func (orch *Orchestrator) callWorldModel(ctx context.Context) map[string]interface{} {
	// HTTP 調用 Python FastAPI
	// 返回預測結果
	return map[string]interface{}{
		"prediction": 0.65,
		"confidence": 0.82,
	}
}

func (orch *Orchestrator) retrieverNews(ctx context.Context, symbol string) []string {
	// RAG 檢索相關新聞
	return []string{"news 1", "news 2", "news 3"}
}
```

---

## 第六部分：評估指標與監控

### **模型質量指標**
```python
def evaluate_world_model(predictions, actuals):
    mae = mean_absolute_error(predictions, actuals)
    rmse = np.sqrt(mean_squared_error(predictions, actuals))
    
    # 方向準確率
    pred_dir = np.sign(predictions - actuals.shift(1))
    actual_dir = np.sign(actuals - actuals.shift(1))
    directional_accuracy = (pred_dir == actual_dir).mean()
    
    return {
        "mae": mae,
        "rmse": rmse,
        "directional_accuracy": directional_accuracy,
    }
```

### **交易系統指標**
```python
def evaluate_strategy(returns):
    total_return = (1 + returns).prod() - 1
    sharpe = returns.mean() / returns.std() * np.sqrt(252)
    max_dd = (returns.cumsum()).min()
    win_rate = (returns > 0).sum() / len(returns)
    
    return {
        "total_return": total_return,
        "sharpe_ratio": sharpe,
        "max_drawdown": max_dd,
        "win_rate": win_rate,
    }
```

### **系統監控**
```
Prometheus 指標：
- world_model_latency_ms（世界模型延遲）
- order_execution_latency_ms（下單延遲）
- agent_decision_time_ms（Agent 決策時間）
- prediction_accuracy（預測準確率）
- portfolio_value（投組價值）
- risk_level（當前風險等級）
```

---

## 第七部分：資源與支持

### **關鍵開源項目**
| 項目 | 用途 | 鏈接 |
|------|------|------|
| TimesFM | TS 基礎模型 | https://github.com/google-research/timesfm |
| FinCast | 金融 TS 模型 | https://github.com/salesforce/fincast |
| Kronos | K 線語言模型 | https://github.com/shiyu-coder/Kronos |
| Leptos | Rust Web 框架 | https://leptos.dev |
| FastAPI | Python API | https://fastapi.tiangolo.com |
| Google ADK | Agent 框架 | https://ai.google.dev |
| LangChain | RAG 框架 | https://python.langchain.com |
| Milvus | 向量 DB | https://milvus.io |

### **推薦論文與資源**
- FinCast: A Foundation Model for Financial Time-Series Forecasting (CIKM 2025)
- TimesFM: A Time Series Foundation Model (Google Research)
- Kronos: A Language Model for the Prediction of K-Line Sequences
- Multi-Agent Systems in Finance (Recent Surveys)

---

## 總結

你的架構已具備：
✅ **穩定性**：Rust 交易層  
✅ **創新性**：源碼級世界模型 + RAG 消息面  
✅ **實用性**：Agent 自動決策 + 完整回測  
✅ **可擴展性**：清晰的層級分工，易於維護

**建議立即開始**：第 1-2 週搭建 Rust GraphQL API + Python 簡單世界模型，驗證通路暢通後逐步深化。

---

*此計畫文檔可作為您的技術設計文檔，適合代碼審查與團隊協作。祝開發順利！*
