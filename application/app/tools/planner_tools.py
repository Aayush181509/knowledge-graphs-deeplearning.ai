"""Planner Tools — activity discovery, accommodation, transport, and area info."""

from __future__ import annotations

from functools import lru_cache

from langchain_core.tools import tool
from langchain_openai import OpenAIEmbeddings

from app.config import get_settings
from app.db.neo4j_client import get_neo4j
from app.db.vector_store import get_collection

_DIFFICULTY_MAP: dict[str, list[str]] = {
    "low":       ["Easy"],
    "easy":      ["Easy"],
    "moderate":  ["Easy", "Moderate"],
    "high":      ["Moderate", "Strenuous"],
    "strenuous": ["Strenuous"],
}


@lru_cache(maxsize=1)
def _get_embeddings() -> OpenAIEmbeddings:
    s = get_settings()
    return OpenAIEmbeddings(model="text-embedding-3-small", openai_api_key=s.openai_api_key)


@tool
def find_activities_by_interest(
    interests: list[str],
    fitness: str = "moderate",
    top_k: int = 25,
) -> list[dict]:
    """Find Nepal activities that match the user's interests and fitness level.

    Combines ChromaDB vector search (semantic relevance) with a Neo4j join
    (difficulty filter, altitude, price, permit requirements, best seasons).

    Args:
        interests: Interest keywords, e.g. ['trekking', 'culture', 'photography'].
        fitness: User fitness level — 'low', 'moderate', or 'high'.
        top_k: Maximum candidate activities to return (capped at 25).
    """
    embeddings = _get_embeddings()
    query_emb = embeddings.embed_query(" ".join(interests))

    col = get_collection("activities")
    vec = col.query(
        query_embeddings=[query_emb],
        n_results=min(top_k, 25),
        include=["documents", "metadatas", "distances"],
    )
    candidate_ids: list[str] = vec["ids"][0] if vec["ids"] else []

    allowed = _DIFFICULTY_MAP.get(fitness.lower(), ["Easy", "Moderate"])
    neo4j = get_neo4j()

    if candidate_ids:
        rows = neo4j.read(
            """
            MATCH (a:Activity)
            WHERE a.id IN $ids AND a.difficulty IN $difficulties
            OPTIONAL MATCH (a)-[:LOCATED_IN]->(area)
            OPTIONAL MATCH (a)-[:BEST_DURING]->(s:Season)
            OPTIONAL MATCH (p:Permit)-[:REQUIRED_FOR]->(a)
            RETURN a.id AS id,
                   a.name AS name,
                   a.description AS description,
                   a.difficulty AS difficulty,
                   coalesce(a.duration_days, 1) AS duration_days,
                   coalesce(a.max_altitude_m, 0) AS max_altitude_m,
                   coalesce(a.price_usd, 0) AS price_usd,
                   area.id AS area_id,
                   area.name AS area_name,
                   collect(DISTINCT s.name) AS best_seasons,
                   collect(DISTINCT p.name) AS permits_required
            ORDER BY a.max_altitude_m DESC
            """,
            {"ids": candidate_ids, "difficulties": allowed},
        )
    else:
        rows = neo4j.read(
            """
            MATCH (a:Activity)
            WHERE a.difficulty IN $difficulties
            OPTIONAL MATCH (a)-[:LOCATED_IN]->(area)
            OPTIONAL MATCH (a)-[:BEST_DURING]->(s:Season)
            RETURN a.id AS id, a.name AS name, a.description AS description,
                   a.difficulty AS difficulty,
                   coalesce(a.duration_days, 1) AS duration_days,
                   coalesce(a.max_altitude_m, 0) AS max_altitude_m,
                   coalesce(a.price_usd, 0) AS price_usd,
                   area.id AS area_id, area.name AS area_name,
                   collect(DISTINCT s.name) AS best_seasons,
                   [] AS permits_required
            LIMIT $top_k
            """,
            {"difficulties": allowed, "top_k": top_k},
        )

    return rows


@tool
def find_accommodation_in_area(
    area_id: str,
    max_price_per_night: float = 80.0,
    style: str = "balanced",
) -> list[dict]:
    """Find accommodation options in a Nepal area within a nightly budget.

    Args:
        area_id: KG area or city ID, e.g. 'A-KHMB', 'CT-KTM', 'A-ANAP'.
        max_price_per_night: Maximum nightly rate in USD.
        style: Travel style — 'budget', 'balanced', 'comfort', 'luxury'.
    """
    neo4j = get_neo4j()
    # Traverse up to 2 hops so hotels in sub-areas (e.g. A-THAM inside CT-KTM) are found
    rows = neo4j.read(
        """
        MATCH (acc)-[:LOCATED_IN]->(loc)-[:LOCATED_IN|PART_OF*0..2]->(target {id: $area_id})
        WHERE (acc:Hotel OR acc:Lodge OR acc:Guesthouse OR acc:Homestay OR acc:Resort)
          AND (acc.price_usd_low IS NULL OR acc.price_usd_low <= $max_price)
        WITH DISTINCT acc
        RETURN acc.id AS id,
               acc.name AS name,
               labels(acc)[0] AS type,
               coalesce(acc.price_usd_low, 0) AS price_low,
               coalesce(acc.price_usd_high, acc.price_usd_low, 0) AS price_high,
               coalesce(acc.star_rating, 0) AS stars
        ORDER BY price_low ASC
        LIMIT 5
        """,
        {"area_id": area_id, "max_price": max_price_per_night},
    )
    if not rows:
        return [{"info": f"No accommodation found near {area_id} under ${max_price_per_night}/night"}]
    return rows


@tool
def find_transport_between(from_id: str, to_id: str) -> list[dict]:
    """Find transport options between two Nepal locations.

    Checks both road transport (buses/shuttles with ROUTE_BETWEEN) and
    scheduled flights (FlightRoute with DEPARTS_FROM / ARRIVES_AT airports).

    Args:
        from_id: Departure location KG ID (city or area).
        to_id: Destination location KG ID (city or area).
    """
    neo4j = get_neo4j()

    bus = neo4j.read(
        """
        MATCH (t:Transportation)-[:ROUTE_BETWEEN]->(a),
              (t)-[:ROUTE_BETWEEN]->(b)
        WHERE a.id = $from_id AND b.id = $to_id
        RETURN t.id AS id, t.name AS name, t.type AS type,
               null AS duration_min, null AS price_usd
        LIMIT 3
        """,
        {"from_id": from_id, "to_id": to_id},
    )

    flights = neo4j.read(
        """
        MATCH (f:FlightRoute)-[:DEPARTS_FROM]->(dep)-[:LOCATED_IN|SERVES]->(from_loc),
              (f)-[:ARRIVES_AT]->(arr)-[:LOCATED_IN|SERVES]->(to_loc)
        WHERE from_loc.id = $from_id AND to_loc.id = $to_id
        RETURN f.id AS id, 'Flight' AS name, 'Flight' AS type,
               f.duration_min AS duration_min, null AS price_usd
        LIMIT 3
        """,
        {"from_id": from_id, "to_id": to_id},
    )

    results = bus + flights
    if not results:
        return [{"info": f"No direct transport found from {from_id} to {to_id}. "
                         "Consider private vehicle hire or local agents."}]
    return results


@tool
def get_area_info(area_id: str) -> dict:
    """Get planning-relevant details about a Nepal area or city.

    Returns altitude, suitable seasons, and sample activities.

    Args:
        area_id: KG area or city node ID.
    """
    neo4j = get_neo4j()
    rows = neo4j.read(
        """
        MATCH (n {id: $id})
        OPTIONAL MATCH (n)<-[:LOCATED_IN]-(a:Activity)-[:BEST_DURING]->(s:Season)
        RETURN n.id AS id,
               n.name AS name,
               labels(n)[0] AS label,
               coalesce(n.altitude_m, 0) AS altitude_m,
               collect(DISTINCT s.name) AS suitable_seasons
        """,
        {"id": area_id},
    )
    return rows[0] if rows else {"id": area_id, "error": "Area not found"}
