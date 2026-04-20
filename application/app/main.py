from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.config import get_settings
from app.db.neo4j_client import get_neo4j
from app.db.sqlite_models import init_db
from app.db.vector_store import ensure_collections
from app.api.routes import router as api_router


@asynccontextmanager
async def lifespan(app: FastAPI):
    # Startup
    init_db()
    ensure_collections()
    yield
    # Shutdown
    get_neo4j().close()


app = FastAPI(
    title="Himalayan Guardian — Nepal Travel Agent",
    version="0.1.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(api_router)
