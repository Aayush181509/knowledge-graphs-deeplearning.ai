# neo4j_client.py
from neo4j import GraphDatabase
from typing import Any, Dict, List, Optional

class Neo4jClient:
    def __init__(self, uri: str, user: str, password: str):
        """
        uri examples:
        - "bolt://localhost:7687"                (no TLS, local / SSH tunnel)
        - "bolt+s://neo4j.himalayanguardian.com:7687"  (TLS via nginx stream)
        """
        self._driver = GraphDatabase.driver(uri, auth=(user, password))

    def close(self):
        self._driver.close()

    # -------- generic helper to run a read query --------
    def read(self, query: str, params: Optional[Dict[str, Any]] = None) -> List[Dict[str, Any]]:
        with self._driver.session() as session:
            result = session.run(query, params or {})
            return [record.data() for record in result]

    # -------- generic helper to run a write query --------
    def write(self, query: str, params: Optional[Dict[str, Any]] = None) -> List[Dict[str, Any]]:
        with self._driver.session() as session:
            result = session.run(query, params or {})
            return [record.data() for record in result]

    # -------- example: create a trek node --------
    def create_trek(self, code: str, name: str, days: int,
                    min_alt: int, max_alt: int, difficulty: str) -> Dict[str, Any]:
        query = """
        MERGE (t:Trek {code: $code})
        SET t.name = $name,
            t.days = $days,
            t.minAltitude = $min_alt,
            t.maxAltitude = $max_alt,
            t.difficulty = $difficulty,
            t.updatedAt = datetime()
        RETURN t AS trek
        """
        records = self.write(query, {
            "code": code,
            "name": name,
            "days": days,
            "min_alt": min_alt,
            "max_alt": max_alt,
            "difficulty": difficulty
        })
        return records[0]["trek"] if records else {}