"""Embeddings service — extract KG nodes, embed, and store in ChromaDB."""

from __future__ import annotations

from langchain_openai import OpenAIEmbeddings

from app.config import get_settings
from app.db.neo4j_client import get_neo4j
from app.db.vector_store import get_collection

# Maps collection name → (Cypher query, text-builder function)
EXTRACTION_QUERIES: dict[str, tuple[str, callable]] = {}


def _text_from_record(record: dict, fields: list[str]) -> str:
    """Build a text string from selected record fields."""
    parts = []
    for f in fields:
        v = record.get(f)
        if v:
            parts.append(f"{f}: {v}" if f != "name" else str(v))
    return ". ".join(parts)


# --- Collection extractors ---

PLACES_QUERY = """
    MATCH (n)
    WHERE n:City OR n:Area OR n:POI OR n:District
    OPTIONAL MATCH (n)-[:PART_OF]->(parent)
    RETURN n.id AS id, n.name AS name, n.description AS description,
           n.altitude_m AS altitude_m, n.name_local AS name_local,
           labels(n)[0] AS type, parent.name AS parent_name
"""

ACTIVITIES_QUERY = """
    MATCH (a:Activity)
    OPTIONAL MATCH (a)-[:LOCATED_IN|AVAILABLE_AT]->(loc)
    RETURN a.id AS id, a.name AS name, a.description AS description,
           a.difficulty AS difficulty, a.max_altitude_m AS max_altitude_m,
           a.duration_days AS duration_days, a.tags AS tags,
           collect(DISTINCT loc.name) AS locations
"""

ACCOMMODATIONS_QUERY = """
    MATCH (acc)
    WHERE acc:Hotel OR acc:Lodge OR acc:Homestay OR acc:Resort
    OPTIONAL MATCH (acc)-[:LOCATED_IN]->(loc)
    RETURN acc.id AS id, acc.name AS name, acc.description AS description,
           labels(acc)[0] AS type, acc.star_rating AS star_rating,
           acc.price_usd_low AS price_low, acc.price_usd_high AS price_high,
           acc.amenities AS amenities, loc.name AS location
"""

SERVICES_QUERY = """
    MATCH (s)
    WHERE s:TravelAgency OR s:Transportation OR s:Airline
       OR s:SIMProvider OR s:MoneyExchange OR s:ATM OR s:DigitalWallet
    RETURN s.id AS id, s.name AS name, s.description AS description,
           labels(s)[0] AS type, s.phone AS phone, s.services AS services
"""

SAFETY_QUERY = """
    MATCH (s)
    WHERE s:Hospital OR s:RescueService OR s:PoliceUnit OR s:Embassy
    OPTIONAL MATCH (s)-[:LOCATED_IN]->(loc)
    RETURN s.id AS id, s.name AS name, s.description AS description,
           labels(s)[0] AS type, s.phone AS phone, s.services AS services,
           s.altitude_m AS altitude_m, loc.name AS location
"""


def _build_place_text(r: dict) -> str:
    parts = [r.get("name", "")]
    if r.get("type"):
        parts[0] += f" ({r['type']})"
    if r.get("parent_name"):
        parts.append(f"Located in: {r['parent_name']}")
    if r.get("description"):
        parts.append(r["description"])
    if r.get("altitude_m"):
        parts.append(f"Altitude: {r['altitude_m']}m")
    return ". ".join(parts)


def _build_activity_text(r: dict) -> str:
    parts = [r.get("name", "")]
    if r.get("description"):
        parts.append(r["description"])
    if r.get("difficulty"):
        parts.append(f"Difficulty: {r['difficulty']}")
    if r.get("max_altitude_m"):
        parts.append(f"Max altitude: {r['max_altitude_m']}m")
    if r.get("duration_days"):
        parts.append(f"Duration: {r['duration_days']} days")
    if r.get("locations"):
        locs = [l for l in r["locations"] if l]
        if locs:
            parts.append(f"Locations: {', '.join(locs)}")
    return ". ".join(parts)


def _build_accommodation_text(r: dict) -> str:
    parts = [f"{r.get('name', '')} ({r.get('type', '')})"]
    if r.get("location"):
        parts.append(f"Location: {r['location']}")
    if r.get("description"):
        parts.append(r["description"])
    if r.get("star_rating"):
        parts.append(f"{r['star_rating']}-star")
    if r.get("price_low"):
        price_str = f"${r['price_low']}"
        if r.get("price_high"):
            price_str += f"-${r['price_high']}"
        parts.append(f"Price: {price_str}/night")
    return ". ".join(parts)


def _build_generic_text(r: dict) -> str:
    return _text_from_record(r, ["name", "type", "description", "services", "location", "phone"])


COLLECTION_CONFIG = {
    "places": (PLACES_QUERY, _build_place_text),
    "activities": (ACTIVITIES_QUERY, _build_activity_text),
    "accommodations": (ACCOMMODATIONS_QUERY, _build_accommodation_text),
    "services": (SERVICES_QUERY, _build_generic_text),
    "safety": (SAFETY_QUERY, _build_generic_text),
}


def build_embeddings(collection_names: list[str] | None = None) -> dict[str, int]:
    """Extract KG nodes, embed with OpenAI, store in ChromaDB.

    Args:
        collection_names: Which collections to build. None = all.

    Returns dict of collection_name → count of documents embedded.
    """
    s = get_settings()
    embeddings_model = OpenAIEmbeddings(
        model="text-embedding-3-small",
        openai_api_key=s.openai_api_key,
    )
    client = get_neo4j()
    targets = collection_names or list(COLLECTION_CONFIG.keys())
    stats = {}

    for name in targets:
        if name not in COLLECTION_CONFIG:
            continue

        query, text_builder = COLLECTION_CONFIG[name]
        records = client.read(query)
        if not records:
            stats[name] = 0
            continue

        ids = []
        documents = []
        metadatas = []

        for r in records:
            node_id = r.get("id")
            if not node_id:
                continue
            text = text_builder(r)
            if not text.strip():
                continue

            ids.append(node_id)
            documents.append(text)
            metadatas.append({k: str(v) for k, v in r.items() if v is not None and k != "id"})

        if not ids:
            stats[name] = 0
            continue

        # Embed in batches
        batch_size = 100
        col = get_collection(name)

        for i in range(0, len(ids), batch_size):
            batch_ids = ids[i : i + batch_size]
            batch_docs = documents[i : i + batch_size]
            batch_meta = metadatas[i : i + batch_size]
            batch_embeddings = embeddings_model.embed_documents(batch_docs)

            col.upsert(
                ids=batch_ids,
                documents=batch_docs,
                embeddings=batch_embeddings,
                metadatas=batch_meta,
            )

        stats[name] = len(ids)

    return stats
