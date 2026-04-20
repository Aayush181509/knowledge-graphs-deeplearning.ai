import chromadb
from chromadb.config import Settings as ChromaSettings

from app.config import get_settings

COLLECTIONS = [
    "places",
    "activities",
    "accommodations",
    "services",
    "safety",
]

_chroma_client: chromadb.ClientAPI | None = None


def get_chroma() -> chromadb.ClientAPI:
    global _chroma_client
    if _chroma_client is None:
        s = get_settings()
        _chroma_client = chromadb.PersistentClient(
            path=s.chroma_persist_dir,
            settings=ChromaSettings(anonymized_telemetry=False),
        )
    return _chroma_client


def ensure_collections() -> dict[str, chromadb.Collection]:
    """Create all collections if they don't exist and return them."""
    client = get_chroma()
    return {
        name: client.get_or_create_collection(
            name=name,
            metadata={"hnsw:space": "cosine"},
        )
        for name in COLLECTIONS
    }


def get_collection(name: str) -> chromadb.Collection:
    client = get_chroma()
    return client.get_or_create_collection(
        name=name,
        metadata={"hnsw:space": "cosine"},
    )
