from neo4j import GraphDatabase
from typing import Any

from app.config import get_settings


class Neo4jClient:
    """Thin wrapper around the Neo4j Python driver."""

    def __init__(self) -> None:
        s = get_settings()
        self._driver = GraphDatabase.driver(
            s.neo4j_uri, auth=(s.neo4j_username, s.neo4j_password)
        )
        self._database = s.neo4j_database

    # -- lifecycle --
    def close(self) -> None:
        self._driver.close()

    def verify_connectivity(self) -> bool:
        try:
            self._driver.verify_connectivity()
            return True
        except Exception:
            return False

    # -- query helpers --
    def read(
        self, query: str, params: dict[str, Any] | None = None
    ) -> list[dict[str, Any]]:
        with self._driver.session(database=self._database) as session:
            result = session.run(query, params or {})
            return [record.data() for record in result]

    def write(
        self, query: str, params: dict[str, Any] | None = None
    ) -> list[dict[str, Any]]:
        with self._driver.session(database=self._database) as session:
            result = session.run(query, params or {})
            return [record.data() for record in result]

    def execute_cypher_file(self, path: str) -> int:
        """Execute a .cypher file, splitting on semicolons.

        Returns the number of statements executed.
        """
        with open(path) as f:
            raw = f.read()

        statements = [
            s.strip()
            for s in raw.split(";")
            if s.strip() and not s.strip().startswith("//")
        ]

        with self._driver.session(database=self._database) as session:
            for stmt in statements:
                session.run(stmt)

        return len(statements)

    # -- convenience --
    def node_count(self) -> int:
        rows = self.read("MATCH (n) RETURN count(n) AS cnt")
        return rows[0]["cnt"] if rows else 0

    def relationship_count(self) -> int:
        rows = self.read("MATCH ()-[r]->() RETURN count(r) AS cnt")
        return rows[0]["cnt"] if rows else 0


# Singleton
_client: Neo4jClient | None = None


def get_neo4j() -> Neo4jClient:
    global _client
    if _client is None:
        _client = Neo4jClient()
    return _client
