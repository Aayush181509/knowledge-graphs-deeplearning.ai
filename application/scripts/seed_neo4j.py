"""Seed the Neo4j database with all cypher files from the cyphers/ directory.

Usage:
    cd application
    python -m scripts.seed_neo4j            # load all .cypher files (01-19)
    python -m scripts.seed_neo4j --reset    # wipe graph first, then load
"""

import argparse
import pathlib
import sys

# Allow running as `python -m scripts.seed_neo4j` from application/
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent))

from app.db.neo4j_client import get_neo4j

CYPHER_DIR = pathlib.Path(__file__).resolve().parent.parent.parent / "cyphers"

# Files to skip during seed (analytics / GDS queries, and the reset script)
SKIP_PREFIXES = ("06_", "07_", "99_")


def main() -> None:
    parser = argparse.ArgumentParser(description="Seed Neo4j from cypher files")
    parser.add_argument("--reset", action="store_true", help="Run 99_reset.cypher first")
    args = parser.parse_args()

    client = get_neo4j()

    if not client.verify_connectivity():
        print("ERROR: Cannot connect to Neo4j. Check NEO4J_URI / credentials.")
        sys.exit(1)

    if args.reset:
        reset_file = CYPHER_DIR / "99_reset.cypher"
        if reset_file.exists():
            print(f"  RESET: {reset_file.name}")
            client.execute_cypher_file(str(reset_file))

    # Sort to ensure execution order (01, 02, ... 19)
    files = sorted(CYPHER_DIR.glob("*.cypher"))

    loaded = 0
    for f in files:
        if any(f.name.startswith(p) for p in SKIP_PREFIXES):
            continue
        print(f"  Loading {f.name} ...", end=" ", flush=True)
        try:
            n = client.execute_cypher_file(str(f))
            print(f"({n} statements)")
            loaded += 1
        except Exception as exc:
            print(f"FAILED: {exc}")

    nodes = client.node_count()
    rels = client.relationship_count()
    print(f"\nDone. Loaded {loaded} files.  Nodes: {nodes}  Relationships: {rels}")


if __name__ == "__main__":
    main()
