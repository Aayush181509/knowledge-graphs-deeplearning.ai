"""Emergency Dispatch Tool — find nearest hospitals, rescue services, embassies."""

from __future__ import annotations

from langchain_core.tools import tool

from app.db.neo4j_client import get_neo4j


@tool
def find_nearest_hospital(area_id: str) -> list[dict]:
    """Find the nearest hospitals to a given area/location.

    Args:
        area_id: KG node ID of the area where the person is (e.g. 'A-KHUMBU', 'LDG-GRS').

    Returns hospitals sorted by proximity with contact info.
    """
    # Try pre-computed NEAREST_HOSPITAL edges first, then fall back to area-based lookup
    query = """
        MATCH (loc {id: $area_id})
        OPTIONAL MATCH (loc)-[:NEAREST_HOSPITAL]->(h1:Hospital)
        WITH loc, collect(DISTINCT h1) AS direct_hospitals
        OPTIONAL MATCH (loc)-[:LOCATED_IN|PART_OF*0..3]->(parent)
        WITH direct_hospitals, collect(DISTINCT parent) AS parents
        UNWIND CASE WHEN size(parents) = 0 THEN [NULL] ELSE parents END AS parent
        OPTIONAL MATCH (h2:Hospital)-[:LOCATED_IN]->(parent)
        WITH direct_hospitals, collect(DISTINCT h2) AS nearby_hospitals
        WITH direct_hospitals + nearby_hospitals AS all_hospitals
        UNWIND all_hospitals AS h
        WITH DISTINCT h
        WHERE h IS NOT NULL
        RETURN h.id AS id,
               h.name AS name,
               h.altitude_m AS altitude_m,
             h.contact AS contact,
               h.services AS services,
             h.open_24x7 AS emergency_24h,
               h.helipad AS helipad
        LIMIT 5
    """
    client = get_neo4j()
    results = client.read(query, {"area_id": area_id})
    if not results:
        return [{"warning": f"No hospitals found near {area_id}. Call Nepal emergency: 1144"}]
    return results


@tool
def find_rescue_services(area_id: str) -> list[dict]:
    """Find rescue services available near a location.

    Args:
        area_id: KG node ID of the location.
    """
    query = """
        MATCH (loc {id: $area_id})
        OPTIONAL MATCH (loc)-[:LOCATED_IN|PART_OF*0..3]->(parent)
        WITH collect(DISTINCT loc) + collect(DISTINCT parent) AS areas
        UNWIND areas AS area
         OPTIONAL MATCH (rs:RescueService)-[:COVERS_AREA]->(area)
         OPTIONAL MATCH (rs)-[:OPERATED_BY]->(op:HelicopterOperator)
         WITH DISTINCT rs, op
         WHERE rs IS NOT NULL
        RETURN rs.id AS id,
               rs.name AS name,
             rs.type AS type,
             rs.hub AS hub,
             rs.weather_dependent AS weather_dependent,
             op.name AS operator_name
        LIMIT 5
    """
    client = get_neo4j()
    results = client.read(query, {"area_id": area_id})
    if not results:
        # Fall back to all rescue services
        fallback = client.read(
            "MATCH (rs:RescueService) RETURN rs.id AS id, rs.name AS name, "
            "rs.type AS type, rs.hub AS hub LIMIT 5"
        )
        return fallback if fallback else [{"warning": "Call Nepal emergency: 1144"}]
    return results


@tool
def find_embassies(nationality: str = "") -> list[dict]:
    """Find embassies/consulates in Nepal.

    Args:
        nationality: Optional filter by nationality (e.g. 'American', 'British').
    """
    if nationality:
        query = """
            MATCH (e:Embassy)
            WHERE toLower(e.country) CONTAINS toLower($nationality)
               OR toLower(e.name) CONTAINS toLower($nationality)
            RETURN e.id AS id, e.name AS name, e.country AS country,
                     e.contact AS contact
        """
        client = get_neo4j()
        results = client.read(query, {"nationality": nationality})
        if results:
            return results

    # Return all embassies
    client = get_neo4j()
    return client.read(
        "MATCH (e:Embassy) RETURN e.id AS id, e.name AS name, "
        "e.country AS country, e.contact AS contact LIMIT 10"
    )


@tool
def emergency_assessment(
    location_id: str,
    condition: str,
) -> dict:
    """Full emergency assessment — hospitals, rescue, insurance, descent options.

    Args:
        location_id: KG node ID of current location.
        condition: Description of the emergency (e.g. 'AMS', 'HAPE', 'injury', 'theft').

    Returns a comprehensive emergency response plan.
    """
    client = get_neo4j()

    # 1. Nearest hospitals
    hospitals = find_nearest_hospital.invoke({"area_id": location_id})

    # 2. Rescue services
    rescue = find_rescue_services.invoke({"area_id": location_id})

    # 3. Location altitude (for altitude-related emergencies)
    loc_info = client.read(
        "MATCH (n {id: $id}) RETURN n.name AS name, n.altitude_m AS altitude_m",
        {"id": location_id},
    )

    # 4. Helicopter operators if severe
    heli = []
    if any(keyword in condition.lower() for keyword in ["hape", "hace", "severe", "helicopter", "evacuation"]):
        heli = client.read(
            "MATCH (h:HelicopterOperator) "
            "RETURN h.id AS id, h.name AS name, h.hub AS hub, "
            "h.rescue_capable AS rescue_capable LIMIT 3"
        )

    # 5. Insurance coverage check
    insurance = client.read(
        "MATCH (ip:InsuranceProvider) "
        "RETURN ip.id AS id, ip.name AS name, ip.country AS country, "
        "ip.covers_helo_to_m AS covers_helo_to_m, ip.covers_climb AS covers_climb "
        "ORDER BY ip.covers_helo_to_m DESC LIMIT 3"
    )

    return {
        "location": loc_info[0] if loc_info else {"id": location_id},
        "condition": condition,
        "hospitals": hospitals,
        "rescue_services": rescue,
        "helicopter_operators": heli,
        "insurance_options": insurance,
        "emergency_numbers": {
            "nepal_emergency": "1144",
            "tourist_police": "1145",
            "nepal_police": "100",
        },
    }
