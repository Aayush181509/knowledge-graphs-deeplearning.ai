"""Build vector embeddings from Neo4j KG nodes into ChromaDB.

Usage:
    cd application
    python -m scripts.build_vectors                 # all collections
    python -m scripts.build_vectors places safety   # specific collections
"""

import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent))

from app.db.neo4j_client import get_neo4j
from app.services.embeddings import build_embeddings


def main() -> None:
    import argparse

    parser = argparse.ArgumentParser(description="Build vector embeddings from KG")
    parser.add_argument("collections", nargs="*", default=None, help="Collection names to build")
    args = parser.parse_args()

    client = get_neo4j()
    if not client.verify_connectivity():
        print("ERROR: Cannot connect to Neo4j.")
        sys.exit(1)

    print(f"Neo4j connected. Nodes: {client.node_count()}")
    targets = args.collections or None
    print(f"Building embeddings for: {targets or 'all collections'}")

    stats = build_embeddings(targets)
    for name, count in stats.items():
        print(f"  {name}: {count} documents embedded")

    print("Done.")


if __name__ == "__main__":
    main()
