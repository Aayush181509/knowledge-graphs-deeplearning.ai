"""Weather Tool — weather info from KG seasonal data + optional external API."""

from __future__ import annotations

from langchain_core.tools import tool

from app.db.neo4j_client import get_neo4j


@tool
def get_weather_info(area_id: str, month: str = "") -> list[dict]:
    """Get seasonal weather and climate information for a location.

    Uses the KG's Season and RiskFactor nodes to provide weather context.
    For real-time weather, this could be extended with an external API.

    Args:
        area_id: KG node ID of the area/city (e.g. 'C-KTM', 'A-KHUMBU').
        month: Optional month name (e.g. 'October', 'March').
    """
    # Seasons are linked through activities via BEST_DURING, not directly to locations.
    query = """
        MATCH (loc {id: $area_id})<-[:LOCATED_IN]-(a:Activity)-[:BEST_DURING]->(s:Season)
        OPTIONAL MATCH (a)-[:HAS_RISK]->(r:RiskFactor)
        WITH s, collect(DISTINCT a.name) AS suitable_activities, collect(DISTINCT r) AS collected_risks
        RETURN s.id AS season_id,
               s.name AS season,
               s.months AS months,
               suitable_activities,
               [risk IN collected_risks WHERE risk IS NOT NULL | {
                   risk: risk.name,
                   severity: risk.severity,
                   season: risk.season,
                   altitude_threshold_m: risk.altitude_threshold_m
               }] AS risks
        ORDER BY s.name
    """
    client = get_neo4j()
    results = client.read(query, {"area_id": area_id})

    # If a month is specified, filter to matching seasons
    if month and results:
        month_lower = month.lower()
        filtered = [
            r for r in results
            if r.get("months") and month_lower in str(r["months"]).lower()
        ]
        if filtered:
            return filtered

    return results if results else [{"info": f"No seasonal data found for {area_id}"}]


@tool
def get_altitude_risks(altitude_m: int) -> list[dict]:
    """Get altitude-related health risks for a given elevation.

    Args:
        altitude_m: Altitude in meters.

    Returns risk factors and recommendations.
    """
    query = """
        MATCH (r:RiskFactor)
                WHERE r.altitude_threshold_m IS NOT NULL
                    AND r.altitude_threshold_m <= $altitude
        RETURN r.id AS id,
               r.name AS name,
               r.severity AS severity,
                             r.season AS season,
                             r.altitude_threshold_m AS threshold_m
                ORDER BY r.altitude_threshold_m DESC
    """
    client = get_neo4j()
    results = client.read(query, {"altitude": altitude_m})
    if not results:
        if altitude_m < 2500:
            return [{"info": "Low altitude — minimal altitude-related risk."}]
        return [{"info": f"No specific risk data for {altitude_m}m, but exercise caution above 3500m."}]
    return results
