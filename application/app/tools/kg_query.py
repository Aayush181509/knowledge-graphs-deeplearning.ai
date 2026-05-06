"""KG Query Tool — execute parameterized Cypher against the Nepal Tourism KG.

The LLM agent provides a natural-language *question*. This tool translates it
into a Cypher query via an LLM chain and returns structured results.
For well-known query patterns we use pre-built parameterized templates instead
of asking the LLM to generate arbitrary Cypher.
"""

from __future__ import annotations

from langchain_core.tools import tool
from langchain_openai import ChatOpenAI
from langchain_core.prompts import ChatPromptTemplate

from app.config import get_settings
from app.db.neo4j_client import get_neo4j

# ---------------------------------------------------------------------------
# Pre-built query templates (safe, parameterized)
# ---------------------------------------------------------------------------
QUERY_TEMPLATES: dict[str, str] = {
    "treks_by_difficulty": """
        MATCH (a:Activity)
        WHERE a.difficulty = $difficulty
        RETURN a.id AS id, a.name AS name, a.description AS description,
               a.difficulty AS difficulty, a.max_altitude_m AS max_altitude,
               a.duration_days AS duration
        ORDER BY a.max_altitude_m DESC
        LIMIT $limit
    """,
    "accommodations_in_area": """
        MATCH (acc)-[:LOCATED_IN]->(area)
        WHERE area.id = $area_id
          AND (acc:Hotel OR acc:Lodge OR acc:Homestay OR acc:Resort)
        RETURN acc.id AS id, acc.name AS name, labels(acc)[0] AS type,
               acc.price_usd_low AS price_low, acc.price_usd_high AS price_high,
               acc.star_rating AS stars
        ORDER BY acc.price_usd_low
    """,
    "restaurants_near": """
        MATCH (r:Restaurant)-[:LOCATED_IN]->(area)
        WHERE area.id = $area_id
        RETURN r.id AS id, r.name AS name, r.cuisine AS cuisine,
               r.rating AS rating, r.price_range AS price_range,
               r.dietary_options AS dietary
    """,
    "route_between": """
        MATCH path = shortestPath(
            (a {id: $from_id})-[:CONNECTS_TO|ROUTE_BETWEEN*..10]-(b {id: $to_id})
        )
        RETURN [n IN nodes(path) | n.id] AS stops,
               [r IN relationships(path) | type(r)] AS edges,
               length(path) AS hops
    """,
    "safety_near": """
        MATCH (h:Hospital)-[:LOCATED_IN]->(area)
        WHERE area.id = $area_id
        RETURN h.id AS id, h.name AS name, h.services AS services,
               h.altitude_m AS altitude, h.phone AS phone
    """,
    "activities_in_area": """
        MATCH (a:Activity)-[:LOCATED_IN|AVAILABLE_AT]->(loc)
        WHERE loc.id = $area_id
        RETURN a.id AS id, a.name AS name, a.description AS description,
               a.difficulty AS difficulty, a.duration_days AS duration
    """,
}

# ---------------------------------------------------------------------------
# LLM-generated Cypher (for freeform questions)
# ---------------------------------------------------------------------------
CYPHER_SYSTEM_PROMPT = """\
You are a Cypher query expert for a Nepal Tourism Neo4j knowledge graph.

Node labels: Country, Province, District, City, Area, POI, Hotel, Lodge,
Homestay, Resort, Restaurant, Cuisine, DietaryOption, Activity, Festival,
TravelAgency, Transportation, Airline, Airport, HelicopterOperator,
Hospital, RescueService, PoliceUnit, Embassy, Permit, Visa,
InsurancePolicy, InsuranceProvider, SIMProvider, ATM, MoneyExchange,
DigitalWallet, Season, RiskFactor, LifecycleStage, Tourist, Guide, Porter.

Relationship types: LOCATED_IN, PART_OF, CONNECTS_TO, ROUTE_BETWEEN,
OFFERS, SERVES_CUISINE, OPERATES_IN, REQUIRES, COVERS, NEAREST_HOSPITAL,
NEAREST_ATM, HAS_RISK, SEASON_FOR, VISITED, STAYED_AT, ATE_AT, DID_ACTIVITY.

Rules:
- Output ONLY the Cypher query, nothing else.
- Always use parameterized queries with $param syntax where possible.
- LIMIT results to 20 unless the user asks for more.
- Never use DETACH DELETE or any write operations.
- Use OPTIONAL MATCH when relationships might not exist.
"""


def _build_cypher_chain():
    s = get_settings()
    llm = ChatOpenAI(model=s.openai_model, temperature=0, api_key=s.openai_api_key)
    prompt = ChatPromptTemplate.from_messages([
        ("system", CYPHER_SYSTEM_PROMPT),
        ("human", "{question}"),
    ])
    return prompt | llm


@tool
def kg_query(question: str) -> list[dict]:
    """Query the Nepal Tourism Knowledge Graph using natural language.

    Translates the question into Cypher and returns structured results.
    Use this for structured/relational queries about places, routes,
    accommodations, activities, safety, permits, etc.
    """
    chain = _build_cypher_chain()
    response = chain.invoke({"question": question})
    cypher = response.content.strip().strip("`").strip()
    if cypher.lower().startswith("cypher"):
        cypher = cypher[6:].strip()

    client = get_neo4j()
    try:
        results = client.read(cypher)
        return results[:20]
    except Exception as e:
        # Return a structured tool error instead of raising, so agent execution can continue.
        return [{"error": f"kg_query_failed: {type(e).__name__}: {e}", "cypher": cypher}]


@tool
def kg_query_template(
    template_name: str,
    params: dict,
) -> list[dict]:
    """Execute a pre-built parameterized Cypher query template.

    Available templates:
    - treks_by_difficulty: params {difficulty, limit}
    - accommodations_in_area: params {area_id}
    - restaurants_near: params {area_id}
    - route_between: params {from_id, to_id}
    - safety_near: params {area_id}
    - activities_in_area: params {area_id}
    """
    template = QUERY_TEMPLATES.get(template_name)
    if not template:
        return [{"error": f"Unknown template: {template_name}. Available: {list(QUERY_TEMPLATES.keys())}"}]

    if "limit" not in params:
        params["limit"] = 20

    client = get_neo4j()
    try:
        return client.read(template, params)
    except Exception as e:
        return [{"error": f"kg_query_template_failed: {type(e).__name__}: {e}", "template": template_name}]
