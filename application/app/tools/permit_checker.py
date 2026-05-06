"""Permit Checker Tool — lookup permit requirements from the KG."""

from __future__ import annotations

from langchain_core.tools import tool

from app.db.neo4j_client import get_neo4j


@tool
def check_permits(activity_id: str) -> list[dict]:
    """Check what permits are required for a given activity.

    Args:
        activity_id: The KG node ID of the activity (e.g. 'ACT-EBC', 'ACT-ABC').

    Returns list of required permits with cost, where to obtain, and validity.
    """
    query = """
         MATCH (p:Permit)-[:REQUIRED_FOR]->(a:Activity {id: $activity_id})
        RETURN p.id AS permit_id,
               p.name AS name,
             coalesce(p.cost_usd, p.cost_npr) AS cost,
             CASE WHEN p.cost_usd IS NOT NULL THEN 'USD' ELSE 'NPR' END AS cost_currency,
               p.issued_by AS issued_by,
             p.validity_days AS valid_days,
               p.region AS region,
             p.mandatory AS mandatory,
             p.guide_required AS guide_required
    """
    client = get_neo4j()
    results = client.read(query, {"activity_id": activity_id})
    if not results:
        return [{"info": f"No permit requirements found for {activity_id}"}]
    return results


@tool
def check_permits_for_area(area_id: str) -> list[dict]:
    """Check all permits required for activities in a given area.

    Args:
        area_id: The KG area/region node ID (e.g. 'A-KHUMBU', 'A-ANKA').

    Returns list of activities with their required permits.
    """
    query = """
        MATCH (a:Activity)-[:LOCATED_IN]->(loc {id: $area_id})
        OPTIONAL MATCH (p:Permit)-[:REQUIRED_FOR]->(a)
        RETURN a.id AS activity_id,
               a.name AS activity,
               [permit IN collect(DISTINCT p) WHERE permit IS NOT NULL | {
                   permit_id: permit.id,
                   name: permit.name,
                   cost: coalesce(permit.cost_usd, permit.cost_npr),
                   cost_currency: CASE WHEN permit.cost_usd IS NOT NULL THEN 'USD' ELSE 'NPR' END,
                   issued_by: permit.issued_by
               }] AS permits
    """
    client = get_neo4j()
    return client.read(query, {"area_id": area_id})


@tool
def check_visa_requirements(nationality: str) -> list[dict]:
    """Look up visa requirements for Nepal by nationality.

    Args:
        nationality: Traveler's nationality (e.g. 'Australian', 'American').
    """
    query = """
        MATCH (v:Visa)
        RETURN v.id AS visa_id,
               v.name AS name,
               v.validity_days AS duration_days,
               v.cost_usd AS cost_usd,
               v.note AS description
        ORDER BY v.validity_days
    """
    client = get_neo4j()
    return client.read(query)
