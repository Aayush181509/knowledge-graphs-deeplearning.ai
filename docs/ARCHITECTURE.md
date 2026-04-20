# 🏗️ HimalayanGuardian — Agentic Travel System Architecture

## System Overview

An AI-powered Nepal tourism assistant that combines a **Neo4j Knowledge Graph** (2,200+ nodes), **vector search** for semantic queries, **LangGraph** for agentic orchestration, and **FastAPI** as the serving layer.

```
┌─────────────────────────────────────────────────────────────────┐
│                         CLIENT LAYER                            │
│  Next.js / React UI  ·  Mobile App  ·  API Consumers           │
└───────────────┬─────────────────────────────┬───────────────────┘
                │  REST / WebSocket / SSE      │
┌───────────────▼─────────────────────────────▼───────────────────┐
│                      FastAPI  (Gateway)                         │
│  /chat  /trips/plan  /search  /emergency  /health              │
│  Auth middleware · Rate limiting · Session management           │
└───────────────┬─────────────────────────────────────────────────┘
                │
┌───────────────▼─────────────────────────────────────────────────┐
│                LangGraph  Agent Orchestrator                    │
│                                                                 │
│  ┌─────────┐  ┌──────────┐  ┌───────────┐  ┌───────────────┐  │
│  │ Router  │→ │ Planner  │→ │ Executor  │→ │ Synthesizer   │  │
│  │  Agent  │  │  Agent   │  │  Agent    │  │    Agent      │  │
│  └────┬────┘  └────┬─────┘  └─────┬─────┘  └───────────────┘  │
│       │            │              │                              │
│       │     ┌──────▼──────────────▼──────────┐                  │
│       │     │         TOOL LAYER             │                  │
│       │     │                                │                  │
│       │     │  ┌─────────┐ ┌─────────────┐   │                  │
│       │     │  │ KG Query│ │Vector Search│   │                  │
│       │     │  │  Tool   │ │   Tool      │   │                  │
│       │     │  └────┬────┘ └──────┬──────┘   │                  │
│       │     │  ┌────┴────┐ ┌──────┴──────┐   │                  │
│       │     │  │ SQLite  │ │  Weather    │   │                  │
│       │     │  │  Tool   │ │  API Tool   │   │                  │
│       │     │  └─────────┘ └─────────────┘   │                  │
│       │     │  ┌─────────┐ ┌─────────────┐   │                  │
│       │     │  │ Permit  │ │  Emergency  │   │                  │
│       │     │  │ Checker │ │  Dispatch   │   │                  │
│       │     │  └─────────┘ └─────────────┘   │                  │
│       │     └────────────────────────────────┘                  │
│       │                                                         │
└───────┼─────────────────────────────────────────────────────────┘
        │
┌───────▼─────────────────────────────────────────────────────────┐
│                      DATA LAYER                                 │
│                                                                 │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────────┐  │
│  │   Neo4j      │  │ ChromaDB /   │  │     SQLite           │  │
│  │ Knowledge    │  │ Qdrant       │  │  (User sessions,     │  │
│  │   Graph      │  │ (Vectors)    │  │   bookings, chat     │  │
│  │              │  │              │  │   history, feedback)  │  │
│  │ 2,200+ nodes │  │ ~3,000 docs  │  │                      │  │
│  │ 8,500+ rels  │  │ embeddings   │  │                      │  │
│  └──────────────┘  └──────────────┘  └──────────────────────┘  │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## Project Structure

```
application/
├── pyproject.toml                 # Python deps (uv / poetry)
├── .env.example                   # Template for env vars
├── alembic.ini                    # DB migrations (optional)
│
├── app/
│   ├── main.py                    # FastAPI app entry point
│   ├── config.py                  # Settings (pydantic-settings)
│   │
│   ├── api/                       # FastAPI route layer
│   │   ├── __init__.py
│   │   ├── chat.py                # POST /chat  (streaming)
│   │   ├── trips.py               # POST /trips/plan, GET /trips/{id}
│   │   ├── search.py              # GET  /search?q=...
│   │   ├── emergency.py           # POST /emergency
│   │   └── health.py              # GET  /health
│   │
│   ├── agents/                    # LangGraph agent definitions
│   │   ├── __init__.py
│   │   ├── state.py               # Shared agent state (TypedDict)
│   │   ├── router.py              # Intent classifier → route to specialist
│   │   ├── planner.py             # Trip planning agent
│   │   ├── search_agent.py        # Knowledge retrieval agent
│   │   ├── emergency_agent.py     # Emergency/safety agent
│   │   └── graph.py               # LangGraph compilation (StateGraph)
│   │
│   ├── tools/                     # LangChain tools (called by agents)
│   │   ├── __init__.py
│   │   ├── kg_query.py            # Neo4j Cypher query tool
│   │   ├── vector_search.py       # Semantic search over embeddings
│   │   ├── sqlite_tool.py         # User data / booking queries
│   │   ├── permit_checker.py      # Permit requirement logic
│   │   ├── weather.py             # Weather API integration
│   │   └── emergency_dispatch.py  # Nearest hospital/rescue lookup
│   │
│   ├── db/                        # Database layer
│   │   ├── __init__.py
│   │   ├── neo4j_client.py        # Neo4j driver wrapper
│   │   ├── vector_store.py        # ChromaDB / Qdrant client
│   │   ├── sqlite_models.py       # SQLAlchemy models
│   │   └── sqlite_db.py           # SQLite session factory
│   │
│   ├── services/                  # Business logic (non-agent)
│   │   ├── __init__.py
│   │   ├── embeddings.py          # Generate & store embeddings
│   │   └── itinerary.py           # Itinerary assembly from KG paths
│   │
│   └── schemas/                   # Pydantic request/response models
│       ├── __init__.py
│       ├── chat.py
│       ├── trip.py
│       └── search.py
│
├── scripts/
│   ├── seed_neo4j.py              # Load all cyphers/*.cypher into Neo4j
│   ├── build_vectors.py           # Extract KG nodes → embed → store
│   └── init_sqlite.py             # Create SQLite tables
│
└── tests/
    ├── test_tools.py
    ├── test_agents.py
    └── test_api.py
```

---

## Component Deep-Dives

### 1. FastAPI Gateway (`app/api/`)

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/chat` | POST (streaming) | Main conversational interface. Streams LangGraph agent responses via SSE |
| `/trips/plan` | POST | Generate full itinerary given preferences (days, budget, style) |
| `/trips/{id}` | GET | Retrieve saved trip from SQLite |
| `/search` | GET | Hybrid search: vector similarity + KG structured query |
| `/emergency` | POST | Given location + condition → nearest hospital, rescue, embassy |
| `/health` | GET | System health: Neo4j ping, vector DB ping, LLM ping |

**Key middleware:**
- CORS (for frontend)
- Rate limiting (per-IP or per-API-key)
- Request logging with correlation IDs

### 2. LangGraph Agent Orchestrator (`app/agents/`)

```
                    ┌──────────┐
            ┌──────►│ Planner  │──────┐
            │       │  Agent   │      │
            │       └──────────┘      │
┌────────┐  │       ┌──────────┐      │    ┌──────────────┐
│ Router ├──┼──────►│ Search   │──────┼───►│ Synthesizer  │
│ Agent  │  │       │  Agent   │      │    │    Agent     │
└────────┘  │       └──────────┘      │    └──────────────┘
            │       ┌──────────┐      │
            └──────►│Emergency │──────┘
                    │  Agent   │
                    └──────────┘
```

#### Agent State (shared across all nodes):

```python
class TravelState(TypedDict):
    messages: Annotated[list[AnyMessage], add_messages]
    # User context
    user_id: str
    preferences: dict           # budget, style, dietary, fitness
    current_location: str       # Area or City ID
    trip_dates: dict            # start, end, days
    # Agent working memory
    intent: str                 # classified intent
    kg_results: list[dict]      # structured results from Neo4j
    vector_results: list[str]   # semantic search results
    itinerary: list[dict]       # planned trip steps
    alerts: list[str]           # weather, safety, permit warnings
    # Control
    next_agent: str             # routing decision
```

#### Router Agent
- **LLM call** with system prompt classifying intent into: `plan_trip`, `search_info`, `emergency`, `general_chat`
- Routes to the appropriate specialist agent
- Falls back to general chat for casual conversation

#### Planner Agent
Multi-step trip planning:
1. **Gather preferences** — days, budget, travel style, dietary, fitness level
2. **KG path search** — Find routes via `[:CONNECTS_TO]`, `[:ROUTE_BETWEEN]`
3. **Constraint check** — Permits needed? Season open? Weather OK? Altitude risk?
4. **Fill accommodations** — Match hotels/lodges along route by budget tier
5. **Add activities** — Select activities by location + travel style
6. **Insurance check** — Required coverage for planned activities
7. **Output structured itinerary** — Day-by-day plan with cost estimate

#### Search Agent
Hybrid retrieval:
1. **Vector search** — Semantic similarity over embeddings (natural language about places, activities)
2. **KG structured query** — Cypher for precise relationships (e.g., "restaurants near Boudhanath that serve vegetarian food")
3. **Merge & rank** — Combine both result sets, deduplicate, rank by relevance

#### Emergency Agent
Fast-path decision tree:
1. **Classify severity** — AMS mild / HAPE / injury / theft / lost documents
2. **Nearest facility lookup** — Pre-computed `[:NEAREST_HOSPITAL]` edges from KG
3. **Communication resources** — Phone numbers, satellite phone locations
4. **Insurance verification** — Check if tourist's policy covers the situation
5. **Evacuation protocol** — Helicopter availability, weather window check

### 3. Tool Layer (`app/tools/`)

| Tool | Backend | What It Does |
|------|---------|-------------- |
| `kg_query` | Neo4j | Executes parameterized Cypher queries. Agent provides intent, tool builds safe Cypher. Uses `GraphCypherQAChain` or direct parameterized queries. |
| `vector_search` | ChromaDB/Qdrant | Semantic search over embedded node descriptions. Returns top-K similar items. |
| `sqlite_tool` | SQLite | CRUD for user sessions, saved trips, chat history. Agent reads past context. |
| `permit_checker` | Neo4j | Given activity + nationality → required permits, costs, where to obtain. Follows `[:REQUIRES]` edges. |
| `weather_tool` | External API | Current/forecast weather for location. Cross-references `WeatherCondition` nodes for impact analysis. |
| `emergency_dispatch` | Neo4j | Given (location, condition) → nearest hospital + rescue service + embassy. Uses pre-computed `[:NEAREST_HOSPITAL]` / `[:NEAREST_ATM]` edges. |

### 4. Data Layer

#### 4a. Neo4j Knowledge Graph (Primary)
- **What's stored:** The entire tourism ontology — geography, accommodations, activities, permits, transport, safety, cultural rules, seasonal data, tourist journeys
- **Access pattern:** Parameterized Cypher via the Neo4j Python driver
- **Key indexes used:**
  - Full-text: `ft_locations`, `ft_providers`, `ft_activities`, `ft_safety`
  - Point: Geospatial queries on `Location`, `POI`, `Hospital`
  - B-tree: All `id` properties

#### 4b. Vector Store (Semantic)
- **Engine:** ChromaDB (dev/local) or Qdrant (production)
- **What's embedded:** Concatenated text representations of KG nodes:
  ```
  "Everest Base Camp Trek (ACT-EBC): 14-day trek to the base of the world's
   highest mountain. Difficulty: Challenging. Max altitude: 5,364m. Best season:
   Oct-Nov, Mar-May. Requires: TIMS + SNP permits. Guide mandatory."
  ```
- **Embedding model:** `text-embedding-3-small` (OpenAI) or a local model
- **Collections:** `places`, `activities`, `accommodations`, `services`, `safety`
- **Use case:** When user asks vague/natural language questions that don't map to structured Cypher

#### 4c. SQLite (User/Session Data)
- **Why SQLite:** Lightweight, zero-config, sufficient for single-server dev. Swap to PostgreSQL later.
- **Tables:**

```sql
-- User sessions
CREATE TABLE users (
    id          TEXT PRIMARY KEY,    -- UUID
    name        TEXT,
    nationality TEXT,
    preferences JSON,               -- {budget, style, dietary, fitness}
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Chat history (per session)
CREATE TABLE chat_history (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id     TEXT REFERENCES users(id),
    session_id  TEXT,
    role        TEXT,                -- 'user' | 'assistant' | 'tool'
    content     TEXT,
    metadata    JSON,               -- tool calls, sources, etc.
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Saved itineraries
CREATE TABLE trips (
    id          TEXT PRIMARY KEY,    -- UUID
    user_id     TEXT REFERENCES users(id),
    title       TEXT,
    days        INTEGER,
    budget_usd  REAL,
    itinerary   JSON,               -- Full day-by-day plan
    status      TEXT DEFAULT 'draft', -- draft | confirmed | completed
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP
);

-- User feedback / ratings
CREATE TABLE feedback (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id     TEXT REFERENCES users(id),
    entity_id   TEXT,               -- KG node ID (H-DWK, R-KGN, etc.)
    entity_type TEXT,               -- Hotel, Restaurant, Activity...
    rating      INTEGER CHECK(rating BETWEEN 1 AND 5),
    comment     TEXT,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

---

## Key Flows

### Flow 1: "Plan a 10-day trek for me"

```
User → /chat → Router(intent=plan_trip) → Planner Agent
  │
  ├─ Tool: kg_query("lifecycle stages for trekking")
  ├─ Tool: kg_query("treks fitting 10 days + moderate difficulty")
  ├─ Tool: permit_checker("ACT-EBC", nationality="Australian")
  ├─ Tool: vector_search("best 10-day trek October moderate")
  ├─ Tool: weather_tool("Khumbu", "October")
  ├─ Tool: kg_query("lodges along EBC route sorted by altitude")
  ├─ Tool: kg_query("nearest hospitals along EBC")
  │
  └─ Synthesizer → Structured itinerary JSON → Stream to user
```

### Flow 2: "I have altitude sickness at Gorak Shep"

```
User → /emergency → Router(intent=emergency) → Emergency Agent
  │
  ├─ Tool: emergency_dispatch(location="LDG-GRS", condition="AMS")
  │   → Returns: HRA-PHE (Pheriche, 4371m, 4h walk down)
  │   → Returns: HSP-CIWEC (helicopter evac option)
  │   → Returns: RSC-HRA (rescue coordination)
  ├─ Tool: kg_query("insurance coverage for helicopter rescue")
  │
  └─ Immediate response: "Descend to Pheriche HRA immediately. 
     Contact rescue at 1144. Your insurance covers helicopter evac."
```

### Flow 3: "What's the best restaurant near Boudhanath for a vegetarian?"

```
User → /chat → Router(intent=search_info) → Search Agent
  │
  ├─ Tool: kg_query("""
  │    MATCH (r:Restaurant)-[:LOCATED_IN]->(a:Area {id:'A-BOUD'})
  │    WHERE 'Vegetarian' IN r.dietary_options
  │    RETURN r
  │  """)
  ├─ Tool: vector_search("vegetarian restaurant Boudhanath cozy authentic")
  │
  └─ Merged results → "Here are 3 options near Boudhanath..."
```

---

## Tech Stack

| Layer | Technology | Why |
|-------|-----------|-----|
| **LLM** | OpenAI GPT-4o / GPT-4o-mini | Best tool-calling, structured output |
| **Agent Framework** | LangGraph 0.3+ | Stateful multi-agent graphs, human-in-the-loop, streaming |
| **LLM Framework** | LangChain 0.3+ | Tools, chains, prompt templates, Neo4j integration |
| **API** | FastAPI | Async, streaming SSE, auto-docs, Pydantic validation |
| **Knowledge Graph** | Neo4j 5.x | Native graph DB, Cypher, full-text + geospatial indexes |
| **Vector DB** | ChromaDB (dev) → Qdrant (prod) | Embedding storage + ANN search |
| **Relational DB** | SQLite (dev) → PostgreSQL (prod) | User sessions, trips, chat history |
| **Embeddings** | OpenAI text-embedding-3-small | 1536-dim, good cost/quality ratio |
| **Python** | 3.11+ | Type hints, async support |
| **Package Manager** | uv | Fast, lockfile-based |

---

## Dependencies

```toml
[project]
name = "himalayan-guardian"
version = "0.1.0"
requires-python = ">=3.11"

dependencies = [
    # LLM & Agents
    "langchain>=0.3",
    "langchain-openai>=0.3",
    "langchain-community>=0.3",
    "langgraph>=0.3",

    # API
    "fastapi>=0.115",
    "uvicorn[standard]>=0.30",
    "sse-starlette>=2.0",         # Server-sent events for streaming

    # Databases
    "neo4j>=5.20",                 # Neo4j Python driver
    "chromadb>=0.5",               # Vector store (dev)
    "sqlalchemy>=2.0",             # SQLite ORM

    # Utilities
    "pydantic>=2.0",
    "pydantic-settings>=2.0",
    "python-dotenv>=1.0",
    "httpx>=0.27",                 # Async HTTP client (weather API)
]

[project.optional-dependencies]
dev = [
    "pytest>=8.0",
    "pytest-asyncio>=0.24",
    "ruff>=0.5",
]
```

---

## Environment Variables

```env
# LLM
OPENAI_API_KEY=sk-...
OPENAI_MODEL=gpt-4o-mini          # Default model for agents

# Neo4j
NEO4J_URI=bolt://localhost:7687
NEO4J_USERNAME=neo4j
NEO4J_PASSWORD=...
NEO4J_DATABASE=neo4j

# Vector DB
CHROMA_PERSIST_DIR=./data/chroma   # Local ChromaDB storage
# QDRANT_URL=http://localhost:6333  # For production

# SQLite
SQLITE_URL=sqlite:///./data/himalayan_guardian.db

# LangSmith (optional, for tracing)
LANGSMITH_API_KEY=...
LANGSMITH_PROJECT=himalayan-guardian
LANGSMITH_TRACING=true
```

---

## Build Sequence (Implementation Order)

### Phase A: Foundation (Week 1)
1. **Project scaffold** — `pyproject.toml`, directory structure, config
2. **Neo4j client** — Connect, run Cypher, health check
3. **SQLite setup** — Models, migrations, session factory
4. **Seed script** — Load all 19 cypher files into Neo4j
5. **Basic FastAPI** — `/health` endpoint, CORS, error handling

### Phase B: Tools (Week 2)
6. **KG Query tool** — Parameterized Cypher execution with schema-aware prompting
7. **Vector store setup** — Extract KG node descriptions → embed → store in ChromaDB
8. **Vector search tool** — Semantic search with collection filtering
9. **SQLite tool** — Chat history read/write
10. **Permit checker tool** — Activity → permits → nationality rules

### Phase C: Agents (Week 3)
11. **Agent state** — Define `TravelState` TypedDict
12. **Router agent** — Intent classification
13. **Search agent** — Hybrid KG + vector retrieval
14. **Planner agent** — Multi-step trip planning with tool calls
15. **Emergency agent** — Fast-path safety lookups
16. **Graph compilation** — Wire agents into LangGraph `StateGraph`

### Phase D: API Integration (Week 4)
17. **Chat endpoint** — Streaming SSE via LangGraph `.astream()`
18. **Trip endpoints** — Plan, save, retrieve itineraries
19. **Search endpoint** — Direct hybrid search (non-conversational)
20. **Emergency endpoint** — Low-latency safety queries

### Phase E: Polish (Week 5+)
21. **Chat history** — Load past conversations for context continuity
22. **Human-in-the-loop** — Confirm itinerary before saving (LangGraph interrupt)
23. **Feedback loop** — Ratings stored in SQLite, influence future recommendations
24. **Testing** — Unit tests for tools, integration tests for agents
25. **Deployment** — Docker compose (Neo4j + app + ChromaDB)

---

## Key Design Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| **KG as primary, vectors as secondary** | Neo4j first, vector for fuzzy | KG has structured relationships (permits, routes, safety chains). Vector search handles vague "best place for sunrise" queries. |
| **LangGraph over plain chains** | StateGraph with routing | Multi-turn, stateful, agent specialization. Can add human-in-the-loop checkpoints. |
| **Parameterized Cypher over text2cypher** | Build Cypher templates | More reliable than LLM-generated Cypher. Use `GraphCypherQAChain` as fallback for novel queries. |
| **SQLite for now** | Will swap to Postgres | Zero-config dev. Same SQLAlchemy models work with both. |
| **ChromaDB for dev** | Will swap to Qdrant | In-process, no separate server needed for dev. |
| **SSE streaming** | `sse-starlette` | Real-time token streaming to frontend. Better UX than polling. |
| **No frontend in this repo** | API-first | Frontend can be Next.js, mobile, or CLI. Decoupled. |

---

## Vector Embedding Strategy

### What gets embedded (from KG nodes):

| Collection | Source Nodes | Text Template |
|------------|-------------|---------------|
| `places` | POI, City, Area, NationalPark, Lake, Peak, Pass | `"{name} ({type}): {description}. Location: {city}, {district}. Altitude: {altitude_m}m."` |
| `activities` | Activity, Festival, Trek, Event | `"{name}: {description}. Duration: {duration_days} days. Difficulty: {difficulty}. Best season: {best_season}. Cost: ${price_usd}."` |
| `accommodations` | Hotel, Lodge, Resort, Homestay, Hostel, Campsite | `"{name} ({type}, {star_rating}★): {city}. Price: ${price_range_usd}/night. Amenities: {amenities}."` |
| `services` | Restaurant, Cafe, TravelAgency, Transport, SpaWellness | `"{name}: {type} in {city}. {description}."` |
| `safety` | Hospital, Rescue, Police, Embassy, Pharmacy | `"{name}: {type} in {city}. Services: {services}. 24/7: {is_24x7}. Helipad: {has_helipad}."` |

### Embedding pipeline (`scripts/build_vectors.py`):
1. Query Neo4j for all nodes of each type
2. Format into text using templates above
3. Generate embeddings via OpenAI API
4. Store in ChromaDB with metadata (node ID, type, location)

---

## Future Extensions

- **Real-time data feeds** — Flight status, road conditions via webhooks
- **Multi-language support** — Nepali, Hindi, Chinese, Japanese, Korean prompts
- **Recommendation engine** — Collaborative filtering from feedback data
- **Offline mode** — Downloadable KG subset for areas without connectivity
- **WhatsApp/Telegram bot** — Channel adapters on top of the same FastAPI
