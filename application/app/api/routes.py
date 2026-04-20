from fastapi import APIRouter

from app.db.neo4j_client import get_neo4j

router = APIRouter()


@router.get("/health")
def health():
    neo4j_ok = get_neo4j().verify_connectivity()
    nodes = get_neo4j().node_count() if neo4j_ok else 0
    rels = get_neo4j().relationship_count() if neo4j_ok else 0

    return {
        "status": "ok",
        "neo4j": {
            "connected": neo4j_ok,
            "nodes": nodes,
            "relationships": rels,
        },
    }
