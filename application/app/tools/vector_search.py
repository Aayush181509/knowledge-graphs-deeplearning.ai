"""Vector Search Tool — semantic similarity search over embedded KG nodes."""

from __future__ import annotations

from langchain_core.tools import tool
from langchain_openai import OpenAIEmbeddings

from app.config import get_settings
from app.db.vector_store import get_collection, COLLECTIONS


def _get_embeddings() -> OpenAIEmbeddings:
    s = get_settings()
    return OpenAIEmbeddings(
        model="text-embedding-3-small",
        openai_api_key=s.openai_api_key,
    )


@tool
def vector_search(
    query: str,
    collection_name: str = "places",
    top_k: int = 5,
) -> list[dict]:
    """Search for places, activities, accommodations, services, or safety info
    using natural language semantic similarity.

    Args:
        query: Natural language search query.
        collection_name: One of: places, activities, accommodations, services, safety.
        top_k: Number of results to return (default 5).

    Returns list of matches with id, text, metadata, and similarity score.
    """
    if collection_name not in COLLECTIONS:
        return [{"error": f"Unknown collection '{collection_name}'. Use one of: {COLLECTIONS}"}]

    embeddings = _get_embeddings()
    query_embedding = embeddings.embed_query(query)

    col = get_collection(collection_name)
    results = col.query(
        query_embeddings=[query_embedding],
        n_results=min(top_k, 20),
        include=["documents", "metadatas", "distances"],
    )

    items = []
    if results and results["ids"] and results["ids"][0]:
        for i, doc_id in enumerate(results["ids"][0]):
            items.append({
                "id": doc_id,
                "text": results["documents"][0][i] if results["documents"] else "",
                "metadata": results["metadatas"][0][i] if results["metadatas"] else {},
                "distance": results["distances"][0][i] if results["distances"] else None,
            })
    return items
