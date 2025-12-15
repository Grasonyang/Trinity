# 快速開始指南：5 週內實現金融量化交易系統

## 第 1 週：環境搭建與 Rust API 框架（Week 1）

### 步驟 1.1：初始化項目結構
```bash
# 創建工作目錄
mkdir trading-system && cd trading-system
git init && git remote add origin <your-repo>

# 創建 Rust 項目
cargo new --name trading-api trading-api
cd trading-api

# 添加依賴
cargo add tokio --features full
cargo add async-graphql async-graphql-axum
cargo add axum
cargo add sqlx --features postgres,chrono,uuid
cargo add redis
cargo add serde serde_json
cargo add uuid --features v4
cargo add chrono --features serde
cargo add thiserror
cargo add log env_logger
```

### 步驟 1.2：Rust GraphQL 基礎架構
```rust
// src/main.rs
use axum::{
    http::StatusCode,
    routing::post,
    Json, Router,
};
use async_graphql::{
    Schema, EmptySubscription, EmptyMutation, Object,
};

#[derive(Clone)]
pub struct AppState {
    // 數據庫連接、Redis 等
}

#[Object]
impl Query {
    async fn hello(&self) -> String {
        "Welcome to Trading System".to_string()
    }

    async fn market_state(&self, symbol: String) -> MarketSnapshot {
        // 查詢市場狀態
        MarketSnapshot {
            symbol,
            price: 100.0,
            volume: 1000000,
            timestamp: chrono::Utc::now(),
        }
    }

    async fn world_model_predict(
        &self,
        market_features: Vec<f32>,
        sentiment_features: Vec<f32>,
    ) -> PredictionResult {
        // 調用 Python 世界模型
        // (第 2 週實現)
        PredictionResult {
            predicted_price: 101.5,
            confidence: 0.82,
            uncertainty: 0.15,
        }
    }
}

#[tokio::main]
async fn main() {
    let schema = Schema::build(Query, EmptyMutation, EmptySubscription)
        .finish();

    let app = Router::new()
        .route("/graphql", post(graphql_handler))
        .with_state(AppState { /* ... */ });

    axum::Server::bind(&"0.0.0.0:8001".parse().unwrap())
        .serve(app.into_make_service())
        .await
        .unwrap();
}

async fn graphql_handler(
    Json(payload): Json<async_graphql::http::GraphQLRequest>,
) -> impl axum::response::IntoResponse {
    // GraphQL 請求處理
}
```

### 步驟 1.3：Docker 環境配置
```dockerfile
# Dockerfile.rust
FROM rust:latest as builder
WORKDIR /app
COPY . .
RUN cargo build --release

FROM debian:bookworm-slim
COPY --from=builder /app/target/release/trading-api /usr/local/bin/
EXPOSE 8001
CMD ["trading-api"]
```

```yaml
# docker-compose.yml
version: '3.8'
services:
  postgres:
    image: postgres:15
    environment:
      POSTGRES_USER: trading
      POSTGRES_PASSWORD: securepass
      POSTGRES_DB: trading_db
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"

  rust-api:
    build:
      context: ./trading-api
      dockerfile: Dockerfile.rust
    ports:
      - "8001:8001"
    environment:
      DATABASE_URL: postgres://trading:securepass@postgres:5432/trading_db
      REDIS_URL: redis://redis:6379
    depends_on:
      - postgres
      - redis

  python-world-model:
    build:
      context: ./world-model
      dockerfile: Dockerfile.python
    ports:
      - "8000:8000"
    environment:
      MODEL_PATH: /models/world_model.pt
    depends_on:
      - redis

volumes:
  postgres_data:
```

### 第 1 週交付物 ✅
- [ ] 完成 Rust 項目骨架與 Docker 配置
- [ ] GraphQL schema 定義完成
- [ ] 可本地運行 `docker-compose up`
- [ ] PostgreSQL + Redis 正常連接

---

## 第 2 週：Python 世界模型（Week 2）

### 步驟 2.1：項目初始化
```bash
cd ..
mkdir world-model && cd world-model
python -m venv venv
source venv/bin/activate

pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu118
pip install fastapi uvicorn pydantic sqlalchemy psycopg2-binary redis
pip install transformers huggingface-hub
pip install pandas numpy scikit-learn
pip install jupyter notebook
```

### 步驟 2.2：世界模型核心實現
```python
# world-model/src/model.py
import torch
import torch.nn as nn
from typing import Tuple, Dict
from dataclasses import dataclass

@dataclass
class PredictionOutput:
    price_forecast: torch.Tensor
    volatility: torch.Tensor
    var_95: torch.Tensor
    uncertainty: torch.Tensor

class MarketSentimentEncoder(nn.Module):
    """編碼市場與輿情特徵"""
    def __init__(self, market_dim: int, sentiment_dim: int, latent_dim: int):
        super().__init__()
        self.market_encoder = nn.Sequential(
            nn.Linear(market_dim, 128),
            nn.BatchNorm1d(128),
            nn.ReLU(),
            nn.Dropout(0.2),
            nn.Linear(128, latent_dim // 2),
        )
        self.sentiment_encoder = nn.Sequential(
            nn.Linear(sentiment_dim, 64),
            nn.BatchNorm1d(64),
            nn.ReLU(),
            nn.Dropout(0.2),
            nn.Linear(64, latent_dim // 2),
        )

    def forward(self, market: torch.Tensor, sentiment: torch.Tensor) -> torch.Tensor:
        m = self.market_encoder(market)
        s = self.sentiment_encoder(sentiment)
        return torch.cat([m, s], dim=-1)


class TransformerDynamics(nn.Module):
    """預測狀態轉移（使用輕量 Transformer）"""
    def __init__(self, latent_dim: int, num_layers: int = 2):
        super().__init__()
        encoder_layer = nn.TransformerEncoderLayer(
            d_model=latent_dim,
            nhead=4,
            dim_feedforward=256,
            batch_first=True,
            dropout=0.1,
        )
        self.transformer = nn.TransformerEncoder(encoder_layer, num_layers=num_layers)
        self.head = nn.Linear(latent_dim, latent_dim)

    def forward(self, z_seq: torch.Tensor) -> torch.Tensor:
        # z_seq: (batch, seq_len, latent_dim)
        out = self.transformer(z_seq)
        # 取最後時間步預測下一步
        z_next = self.head(out[:, -1, :])
        return z_next


class PriceDecoder(nn.Module):
    """解碼為價格預測與不確定性"""
    def __init__(self, latent_dim: int):
        super().__init__()
        self.mean_head = nn.Sequential(
            nn.Linear(latent_dim, 128),
            nn.ReLU(),
            nn.Linear(128, 1),  # 預測漲跌幅
        )
        self.var_head = nn.Sequential(
            nn.Linear(latent_dim, 128),
            nn.ReLU(),
            nn.Linear(128, 1),  # 預測方差
            nn.Softplus(),  # 保證正數
        )

    def forward(self, z: torch.Tensor) -> PredictionOutput:
        mean = self.mean_head(z)
        var = self.var_head(z)
        
        return PredictionOutput(
            price_forecast=mean,
            volatility=torch.sqrt(var),
            var_95=1.96 * torch.sqrt(var),  # 95% VaR
            uncertainty=var,
        )


class WorldModel(nn.Module):
    """完整世界模型"""
    def __init__(self, market_dim: int = 10, sentiment_dim: int = 5, latent_dim: int = 32):
        super().__init__()
        self.encoder = MarketSentimentEncoder(market_dim, sentiment_dim, latent_dim)
        self.dynamics = TransformerDynamics(latent_dim)
        self.decoder = PriceDecoder(latent_dim)

    def forward(
        self,
        market_seq: torch.Tensor,  # (batch, seq_len, market_dim)
        sentiment_seq: torch.Tensor,  # (batch, seq_len, sentiment_dim)
    ) -> PredictionOutput:
        # 編碼
        z_seq = self.encoder(
            market_seq.view(-1, market_seq.shape[-1]),
            sentiment_seq.view(-1, sentiment_seq.shape[-1]),
        )
        z_seq = z_seq.view(market_seq.shape[0], market_seq.shape[1], -1)
        
        # 動力學
        z_next = self.dynamics(z_seq)
        
        # 解碼
        output = self.decoder(z_next)
        
        return output
```

### 步驟 2.3：FastAPI 推理服務
```python
# world-model/src/api.py
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from typing import List
import torch
from model import WorldModel
import logging

app = FastAPI(title="World Model API")
logger = logging.getLogger(__name__)

# 全局模型
model = None

class PredictionRequest(BaseModel):
    market_features: List[List[float]]  # (seq_len, market_dim)
    sentiment_features: List[List[float]]  # (seq_len, sentiment_dim)

class PredictionResponse(BaseModel):
    price_forecast: float
    volatility: float
    var_95: float
    uncertainty: float

@app.on_event("startup")
async def load_model():
    global model
    logger.info("Loading world model...")
    model = WorldModel(market_dim=10, sentiment_dim=5, latent_dim=32)
    # 載入預訓練權重（如果有）
    try:
        checkpoint = torch.load("/models/world_model.pt", map_location="cpu")
        model.load_state_dict(checkpoint["model_state"])
        logger.info("Model loaded successfully")
    except FileNotFoundError:
        logger.warning("No checkpoint found, using random weights")

@app.post("/predict", response_model=PredictionResponse)
async def predict(req: PredictionRequest):
    try:
        market = torch.tensor(req.market_features, dtype=torch.float32)
        sentiment = torch.tensor(req.sentiment_features, dtype=torch.float32)
        
        # 添加 batch 維度
        market = market.unsqueeze(0)  # (1, seq_len, market_dim)
        sentiment = sentiment.unsqueeze(0)  # (1, seq_len, sentiment_dim)
        
        with torch.no_grad():
            output = model(market, sentiment)
        
        return PredictionResponse(
            price_forecast=float(output.price_forecast.item()),
            volatility=float(output.volatility.item()),
            var_95=float(output.var_95.item()),
            uncertainty=float(output.uncertainty.item()),
        )
    except Exception as e:
        logger.error(f"Prediction error: {e}")
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/health")
async def health():
    return {"status": "healthy", "model_loaded": model is not None}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000, log_level="info")
```

### 步驟 2.4：Dockerfile
```dockerfile
# world-model/Dockerfile.python
FROM python:3.11-slim

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY src/ ./src/
EXPOSE 8000

CMD ["python", "-m", "uvicorn", "src.api:app", "--host", "0.0.0.0", "--port", "8000"]
```

### 第 2 週交付物 ✅
- [ ] Python 環境完整配置
- [ ] WorldModel 類正常訓練
- [ ] FastAPI 服務可被 Rust 層調用
- [ ] 簡單的預測測試通過

---

## 第 3 週：Rust ↔ Python 集成 + 簡單 RAG（Week 3）

### 步驟 3.1：Rust 調用 Python API
```rust
// trading-api/src/world_model_client.rs
use reqwest::Client;
use serde::{Deserialize, Serialize};

#[derive(Serialize)]
pub struct PredictionRequest {
    pub market_features: Vec<Vec<f32>>,
    pub sentiment_features: Vec<Vec<f32>>,
}

#[derive(Deserialize)]
pub struct PredictionResponse {
    pub price_forecast: f32,
    pub volatility: f32,
    pub var_95: f32,
    pub uncertainty: f32,
}

pub struct WorldModelClient {
    client: Client,
    base_url: String,
}

impl WorldModelClient {
    pub fn new(base_url: String) -> Self {
        Self {
            client: Client::new(),
            base_url,
        }
    }

    pub async fn predict(
        &self,
        market_features: Vec<Vec<f32>>,
        sentiment_features: Vec<Vec<f32>>,
    ) -> Result<PredictionResponse, Box<dyn std::error::Error>> {
        let response = self
            .client
            .post(format!("{}/predict", self.base_url))
            .json(&PredictionRequest {
                market_features,
                sentiment_features,
            })
            .send()
            .await?;

        let prediction = response.json::<PredictionResponse>().await?;
        Ok(prediction)
    }
}
```

### 步驟 3.2：簡單 RAG 實現
```python
# world-model/src/rag_simple.py
import feedparser
from typing import List
from datetime import datetime, timedelta
import logging

logger = logging.getLogger(__name__)

class SimpleRAG:
    """最小化 RAG 實現"""
    
    def __init__(self, news_feeds: List[str]):
        self.news_feeds = news_feeds  # RSS feed URLs
        self.news_cache = []

    async def fetch_daily_news(self):
        """抓取每日新聞"""
        self.news_cache = []
        for feed_url in self.news_feeds:
            try:
                feed = feedparser.parse(feed_url)
                for entry in feed.entries[:5]:  # 每個源抓 5 條
                    self.news_cache.append({
                        "title": entry.title,
                        "summary": entry.summary[:200],
                        "link": entry.link,
                        "published": datetime.now(),
                    })
            except Exception as e:
                logger.error(f"Failed to fetch {feed_url}: {e}")
        
        return self.news_cache

    def extract_sentiment_score(self, text: str) -> float:
        """簡單情緒打分（0-1）"""
        # 最小化版本：詞頻分析
        positive_words = ["rise", "gain", "profit", "bull", "strong", "up"]
        negative_words = ["fall", "loss", "bear", "weak", "down", "decline"]
        
        text_lower = text.lower()
        pos_count = sum(text_lower.count(w) for w in positive_words)
        neg_count = sum(text_lower.count(w) for w in negative_words)
        
        total = pos_count + neg_count
        if total == 0:
            return 0.5
        
        return pos_count / total

    async def retrieve_relevant_news(self, symbol: str, top_k: int = 5) -> List[dict]:
        """檢索相關新聞"""
        # 簡單實現：按 symbol 出現次數排序
        relevant = []
        for news in self.news_cache:
            if symbol.upper() in news["title"].upper():
                sentiment = self.extract_sentiment_score(news["summary"])
                news["sentiment_score"] = sentiment
                relevant.append(news)
        
        # 按情緒分數排序
        relevant.sort(key=lambda x: abs(x["sentiment_score"] - 0.5), reverse=True)
        return relevant[:top_k]

# FastAPI 集成
@app.get("/news/{symbol}")
async def get_sentiment_news(symbol: str):
    rag = SimpleRAG([
        "http://feeds.bloomberg.com/markets/news.rss",
        "http://feeds.finance.yahoo.com/rss/2.0/headline.rss",
    ])
    await rag.fetch_daily_news()
    news = await rag.retrieve_relevant_news(symbol)
    return {"news": news, "count": len(news)}
```

### 第 3 週交付物 ✅
- [ ] Rust GraphQL 能調用 Python 預測接口
- [ ] 簡單 RAG 系統正常抓取新聞
- [ ] 情緒打分功能可用
- [ ] 端到端測試通過

---

## 第 4 週：Go Agent 框架（Week 4）

### 步驟 4.1：Go 項目初始化
```bash
cd ..
mkdir trading-agents && cd trading-agents
go mod init github.com/yourorg/trading-agents
go get github.com/gin-gonic/gin
go get cloud.google.com/go/genai
go get github.com/openai/openai-go
```

### 步驟 4.2：簡單 Agent 框架
```go
// trading-agents/agent/base.go
package agent

import (
	"context"
	"fmt"
	"log"
)

type Tool func(ctx context.Context, input string) (string, error)

type Agent struct {
	Name  string
	Role  string
	Tools map[string]Tool
	LLM   LLMClient
}

type LLMClient interface {
	Reason(ctx context.Context, prompt string) (string, error)
}

func (a *Agent) Run(ctx context.Context, input string) (string, error) {
	prompt := fmt.Sprintf(
		"You are a %s Agent named %s.\nTask: %s\nAvailable tools: %v\nRespond with action or result.",
		a.Role, a.Name, input, getToolNames(a.Tools),
	)

	reasoning, err := a.LLM.Reason(ctx, prompt)
	if err != nil {
		return "", err
	}

	log.Printf("Agent %s reasoning: %s\n", a.Name, reasoning)
	return reasoning, nil
}

func getToolNames(tools map[string]Tool) []string {
	names := make([]string, 0, len(tools))
	for name := range tools {
		names = append(names, name)
	}
	return names
}
```

### 步驟 4.3：多 Agent 協調
```go
// trading-agents/orchestrator/orchestrator.go
package orchestrator

import (
	"context"
	"fmt"
	"github.com/yourorg/trading-agents/agent"
)

type Orchestrator struct {
	agents map[string]*agent.Agent
}

func NewOrchestrator() *Orchestrator {
	return &Orchestrator{
		agents: make(map[string]*agent.Agent),
	}
}

func (orch *Orchestrator) RegisterAgent(name string, ag *agent.Agent) {
	orch.agents[name] = ag
}

func (orch *Orchestrator) RunTradingCycle(ctx context.Context) (string, error) {
	// 1. 市場分析
	mktAnalysis, err := orch.agents["market_analyzer"].Run(ctx, "分析當前市場狀態")
	if err != nil {
		return "", err
	}
	fmt.Printf("Market Analysis: %s\n", mktAnalysis)

	// 2. 情緒分析
	sentimentAnalysis, err := orch.agents["sentiment_analyzer"].Run(ctx, "分析最近新聞情緒")
	if err != nil {
		return "", err
	}
	fmt.Printf("Sentiment Analysis: %s\n", sentimentAnalysis)

	// 3. 風險評估
	riskAssessment, err := orch.agents["risk_manager"].Run(ctx, "評估當前風險")
	if err != nil {
		return "", err
	}
	fmt.Printf("Risk Assessment: %s\n", riskAssessment)

	// 4. 交易決策
	decision, err := orch.agents["trader"].Run(
		ctx,
		fmt.Sprintf("基於以下信息做交易決策:\n市場:%s\n情緒:%s\n風險:%s",
			mktAnalysis, sentimentAnalysis, riskAssessment),
	)
	if err != nil {
		return "", err
	}

	return decision, nil
}
```

### 步驟 4.4：Gin API 服務器
```go
// trading-agents/server/main.go
package main

import (
	"context"
	"github.com/gin-gonic/gin"
	"github.com/yourorg/trading-agents/orchestrator"
	"net/http"
)

func main() {
	r := gin.Default()
	orch := orchestrator.NewOrchestrator()

	r.POST("/trading-cycle", func(c *gin.Context) {
		decision, err := orch.RunTradingCycle(context.Background())
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
			return
		}
		c.JSON(http.StatusOK, gin.H{"decision": decision})
	})

	r.Run(":8002")
}
```

### 第 4 週交付物 ✅
- [ ] Go Agent 框架可編譯運行
- [ ] 多 Agent 協調邏輯實現
- [ ] REST API 端點可調用
- [ ] 決策流程自動化

---

## 第 5 週：系統集成與回測（Week 5）

### 步驟 5.1：回測框架
```python
# world-model/src/backtest.py
import pandas as pd
import numpy as np
from typing import List, Callable
import asyncio
from datetime import datetime, timedelta

class Backtester:
    def __init__(self, initial_capital: float = 100000):
        self.initial_capital = initial_capital
        self.portfolio_value = initial_capital
        self.trades = []

    async def backtest(
        self,
        data: pd.DataFrame,  # 包含 OHLCV 和情緒分數
        strategy: Callable,
    ) -> dict:
        """運行回測"""
        pnl = []
        for idx, row in data.iterrows():
            decision = await strategy(row)
            
            if decision["action"] == "buy":
                self.execute_buy(row, decision)
            elif decision["action"] == "sell":
                self.execute_sell(row, decision)
            
            pnl.append(self.portfolio_value)

        returns = pd.Series(pnl).pct_change()
        return {
            "total_return": (self.portfolio_value - self.initial_capital) / self.initial_capital,
            "sharpe_ratio": returns.mean() / returns.std() * np.sqrt(252),
            "max_drawdown": (np.maximum.accumulate(pnl) - pnl).max() / self.initial_capital,
            "trades": len(self.trades),
            "win_rate": len([t for t in self.trades if t["pnl"] > 0]) / max(1, len(self.trades)),
        }

    def execute_buy(self, row, decision):
        quantity = (self.portfolio_value * decision["allocation"]) / row["Close"]
        self.trades.append({
            "action": "buy",
            "price": row["Close"],
            "quantity": quantity,
            "date": row.name,
        })

    def execute_sell(self, row, decision):
        if self.trades:
            last_trade = self.trades[-1]
            pnl = (row["Close"] - last_trade["price"]) * last_trade["quantity"]
            self.portfolio_value += pnl
            last_trade["pnl"] = pnl

# 使用示例
async def main():
    data = pd.read_csv("historical_data.csv", index_col="Date", parse_dates=True)
    
    async def strategy(row):
        # 簡單策略：世界模型預測 > 0.5 時買入
        return {
            "action": "buy" if row["world_model_pred"] > 0.5 else "sell",
            "allocation": 0.1,  # 每次用 10% 的資本
        }
    
    backtester = Backtester()
    results = await backtester.backtest(data, strategy)
    print(results)
```

### 步驟 5.2：完整系統測試
```python
# test_integration.py
import asyncio
import httpx
from datetime import datetime, timedelta

async def test_full_pipeline():
    """測試完整系統流程"""
    
    # 1. 構造輸入
    market_features = [[100.5, 1000000, 50, 0.02] * 5]  # 過去 5 日
    sentiment_features = [[0.6, 0.1, 0.3] * 5]
    
    # 2. 調用 Python 世界模型
    async with httpx.AsyncClient() as client:
        response = await client.post(
            "http://localhost:8000/predict",
            json={
                "market_features": market_features,
                "sentiment_features": sentiment_features,
            }
        )
        prediction = response.json()
        print(f"World Model Prediction: {prediction}")
    
    # 3. 調用 Go Agent 決策
    async with httpx.AsyncClient() as client:
        response = await client.post(
            "http://localhost:8002/trading-cycle",
        )
        decision = response.json()
        print(f"Agent Decision: {decision}")
    
    # 4. 提交到 Rust GraphQL
    async with httpx.AsyncClient() as client:
        response = await client.post(
            "http://localhost:8001/graphql",
            json={
                "query": """
                    mutation {
                        executeOrder(symbol: "AAPL", quantity: 10, price: 150.0) {
                            id
                            status
                        }
                    }
                """
            }
        )
        order = response.json()
        print(f"Order Result: {order}")

if __name__ == "__main__":
    asyncio.run(test_full_pipeline())
```

### 第 5 週交付物 ✅
- [ ] 回測框架完整
- [ ] 系統端到端測試通過
- [ ] 性能指標計算正確
- [ ] 完整的決策審計日誌

---

## 推薦資料與命令速查

### 常用 Docker 命令
```bash
# 啟動全部服務
docker-compose up -d

# 查看日誌
docker-compose logs -f rust-api
docker-compose logs -f python-world-model

# 停止服務
docker-compose down

# 重建容器
docker-compose build --no-cache
```

### GraphQL 查詢示例
```graphql
query {
  marketState(symbol: "AAPL") {
    price
    volume
    timestamp
  }
  worldModelPredict(
    marketFeatures: [100.5, 1000000, 50, 0.02, 100.2, 1100000, 51, 0.025]
    sentimentFeatures: [0.6, 0.1, 0.3, 0.65, 0.12, 0.28]
  ) {
    priceForecast
    confidence
    uncertainty
  }
}
```

### Python 測試
```bash
# 運行 FastAPI 服務
python src/api.py

# 測試 RAG
curl http://localhost:8000/news/AAPL

# 測試預測
curl -X POST http://localhost:8000/predict \
  -H "Content-Type: application/json" \
  -d '{
    "market_features": [[100, 1000, 50, 0.02]],
    "sentiment_features": [[0.6, 0.1, 0.3]]
  }'
```

### Rust 常用命令
```bash
cargo test
cargo clippy
cargo fmt
cargo build --release
```

---

**恭喜！按此計畫，5 週內你將完成一個功能完整的量化交易系統。**

下一步：根據實際進度，逐週調整與優化。祝開發順利！

