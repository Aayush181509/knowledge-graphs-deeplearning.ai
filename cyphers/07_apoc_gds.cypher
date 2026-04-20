// =============================================================
// 07_apoc_gds.cypher — APOC + Graph Data Science examples
// Requires:
//   - APOC Core plugin installed
//   - Graph Data Science (gds) library installed  (optional blocks)
// All blocks are read-only except where noted with // WRITES
// =============================================================

// ---------- A1: Verify plugin availability ----------
CALL apoc.help('apoc') YIELD name RETURN count(name) AS apoc_procedures;
CALL gds.version() YIELD gdsVersion RETURN gdsVersion;


// ---------- A2: Meta-graph of the entire schema ----------
CALL apoc.meta.graph() YIELD nodes, relationships
RETURN nodes, relationships;


// ---------- A3: Describe a node neighborhood (helpful for debugging) ----------
MATCH (t:Tourist {id:'T-SARAH'})
CALL apoc.path.subgraphNodes(t, {maxLevel:3}) YIELD node
RETURN DISTINCT labels(node)[0] AS label, count(node) AS reached
ORDER BY reached DESC;


// ---------- A4: Full-text search (tourist-facing type-ahead) ----------
CALL db.index.fulltext.queryNodes('ft_locations', 'everest') YIELD node, score
RETURN node.name, labels(node)[0] AS type, score ORDER BY score DESC LIMIT 10;

CALL db.index.fulltext.queryNodes('ft_activities', 'paragliding OR yoga') YIELD node, score
RETURN node.name, node.category, score ORDER BY score DESC;


// ---------- A5: apoc.periodic.iterate example (bulk update pattern) ----------
// Example: set a derived 'risk_tier' on every activity without blocking
CALL apoc.periodic.iterate(
  "MATCH (a:Activity) WHERE a.max_altitude_m IS NOT NULL RETURN a",
  "SET a.risk_tier =
    CASE
      WHEN a.max_altitude_m >= 5500 THEN 'EXTREME'
      WHEN a.max_altitude_m >= 4000 THEN 'HIGH'
      WHEN a.max_altitude_m >= 2500 THEN 'MODERATE'
      ELSE 'LOW' END",
  {batchSize:200, parallel:false}
) YIELD batches, total RETURN batches, total;


// ---------- G1: Project a graph for GDS algorithms ----------
// Undirected projection of Tourist ↔ Activity ↔ POI (and Area) for centrality
// Drop existing projection if present (safe — ignores error if not present)
CALL gds.graph.drop('tourism_graph', false) YIELD graphName RETURN graphName;

CALL gds.graph.project(
  'tourism_graph',
  ['Tourist','Activity','POI','Area','Lodge','Hotel','Resort','Restaurant','RescueService','Hospital','Permit','InsuranceProvider'],
  {
    PARTICIPATES_IN:  {orientation:'UNDIRECTED'},
    VISITS:           {orientation:'UNDIRECTED'},
    LOCATED_IN:       {orientation:'UNDIRECTED'},
    STAYS_AT:         {orientation:'UNDIRECTED'},
    COVERS:           {orientation:'UNDIRECTED'},
    COVERS_AREA:      {orientation:'UNDIRECTED'},
    REQUIRED_FOR:     {orientation:'UNDIRECTED'}
  }
) YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;


// ---------- G2: PageRank — which POIs are most central to the ecosystem? ----------
CALL gds.pageRank.stream('tourism_graph')
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS n, score
WHERE 'POI' IN labels(n)
RETURN n.name AS poi, n.category, round(score, 3) AS pagerank
ORDER BY pagerank DESC LIMIT 15;


// ---------- G3: Louvain community detection ----------
CALL gds.louvain.stream('tourism_graph')
YIELD nodeId, communityId
WITH gds.util.asNode(nodeId) AS n, communityId
WHERE 'Activity' IN labels(n) OR 'POI' IN labels(n)
RETURN communityId, count(n) AS members,
       collect(n.name)[0..10] AS sample_nodes
ORDER BY members DESC LIMIT 10;


// ---------- G4: Similarity — find tourists with similar interests ----------
// Node similarity via shared activities/POIs
CALL gds.nodeSimilarity.stream('tourism_graph')
YIELD node1, node2, similarity
WITH gds.util.asNode(node1) AS a, gds.util.asNode(node2) AS b, similarity
WHERE 'Tourist' IN labels(a) AND 'Tourist' IN labels(b)
  AND a.id < b.id
RETURN a.name AS tourist_a, b.name AS tourist_b, round(similarity, 3) AS sim
ORDER BY sim DESC LIMIT 10;


// ---------- G5: Shortest path through trekking POIs (Dijkstra on euclidean dist) ----------
// Build a geo graph of POIs with haversine-ish distance
MATCH (p1:POI)-[:PART_OF*1..3]->(a:Area {id:'A-KHMB'}), (p2:POI)-[:PART_OF*1..3]->(a)
WHERE p1.altitude_m IS NOT NULL AND p2.altitude_m IS NOT NULL AND p1 <> p2
WITH p1, p2, point.distance(p1.coords, p2.coords)/1000.0 AS km
MERGE (p1)-[r:GEO_CONNECTED]->(p2)
SET r.distance_km = km;
// Then run (requires gds.graph.project on GEO_CONNECTED):
// CALL gds.shortestPath.dijkstra.stream(...) ...


// ---------- Cleanup of helper projections ----------
// CALL gds.graph.drop('tourism_graph') YIELD graphName RETURN graphName;

// ---------- Additional APOC: export a subgraph to JSON ----------
// (Writes to $NEO4J_HOME/import/ — requires apoc.export.file.enabled=true)
// CALL apoc.export.json.query(
//   "MATCH (t:Tourist {id:'T-SARAH'})-[r*..2]-(n) RETURN t,r,n",
//   "sarah_subgraph.json",
//   {}
// );

RETURN "apoc + gds examples loaded" AS status;
