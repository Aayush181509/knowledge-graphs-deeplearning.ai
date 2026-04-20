# Nepal Tourism Knowledge Graph — Neo4j 5.x Setup

Ready-to-run Cypher scripts. Execute in the numbered order below.

## File manifest

| # | File | Purpose | Lines |
|---|------|---------|------:|
| 01 | `01_schema.cypher` | Constraints, B-tree indexes, point indexes, full-text indexes | 100 |
| 02 | `02_geography.cypher` | Country → Province → District → City → Area → POI (with WGS-84 points) | 240 |
| 03 | `03_catalog.cypher` | All catalog entities: services, activities, permits, insurance, transport, safety, comms | 411 |
| 04 | `04_relationships.cypher` | Wires the catalog to geography + cross-domain edges (permits ↔ activities, insurance ↔ rescue, etc.) | 254 |
| 05 | `05_sample_journeys.cypher` | 5 realistic tourist journeys (Sarah/EBC, Tanaka/pilgrim, Smith/family, Lukas/nomad, Maria/HAPE evac) | 239 |
| 06 | `06_analytical_queries.cypher` | 20 ready-to-run business/dashboard queries | 180 |
| 07 | `07_apoc_gds.cypher` | APOC meta-graph + GDS PageRank, Louvain, NodeSimilarity | 125 |
| 99 | `99_reset.cypher` | Destructive reset (inert by default, uncomment to run) | 30 |

Total ~1,580 lines of Cypher.

## Expected load output

After running 01 → 05 you should see roughly:

| Label | Nodes |
|-------|------:|
| Location (supertype across levels) | ~75 |
| Activity | 29 |
| Permit | 13 |
| Accommodation (Hotel/Lodge/Resort/Homestay) | 19 |
| Restaurant | 10 |
| Hospital | 7 |
| RescueService | 5 |
| Tourist | 5 |
| **Total relationships** | ~400+ |

## Prerequisites

- **Neo4j 5.x** (5.3+ recommended for best support of modern Cypher features).
- Default DB name `neo4j` — adjust if yours differs.
- Files 01–06 are **vanilla Cypher only** (no plugins required).
- File 07 requires **APOC Core** + **Graph Data Science** library:
  - APOC ships with Neo4j Enterprise / Community — verify with `CALL apoc.help('apoc') YIELD name RETURN count(name);`
  - GDS needs to be installed separately (or use AuraDS).

## Execution — cypher-shell (recommended)

```bash
export NEO4J_URI="bolt://your-server:7687"
export NEO4J_USER="neo4j"
export NEO4J_PASSWORD="••••••••"

for f in 01_schema.cypher 02_geography.cypher 03_catalog.cypher \
         04_relationships.cypher 05_sample_journeys.cypher; do
  echo ">>> Running $f"
  cypher-shell -a "$NEO4J_URI" -u "$NEO4J_USER" -p "$NEO4J_PASSWORD" \
    -d neo4j --file "$f" --format plain
done
```

Files 06 and 07 are **query catalogs** — run individual blocks, not the whole file.

## Execution — Neo4j Browser

Open each file, paste into the command bar. Semicolons delimit statements; Browser will execute each in sequence.

## Verify the load

```cypher
// Count nodes by primary label
MATCH (n) UNWIND labels(n) AS l RETURN l, count(DISTINCT n) AS cnt ORDER BY cnt DESC;

// Count relationships by type
MATCH ()-[r]->() RETURN type(r) AS rel, count(r) AS cnt ORDER BY cnt DESC;

// Sample — show Sarah's full trek
MATCH (t:Tourist {id:'T-SARAH'})-[r]-(n)
RETURN t, r, n LIMIT 50;
```

## Design notes

### Multi-label pattern
Every geographic node (`Country`, `Province`, `District`, `City`, `Area`, `POI`) also carries the `:Location` label. This lets you query the whole hierarchy without UNION: `MATCH (l:Location)`.

Accommodations likewise carry `:Accommodation` as a supertype alongside `:Hotel` / `:Lodge` / `:Homestay` / `:Resort`.

### Temp-property cleanup pattern
`03_catalog.cypher` stores foreign-key references as `tmp_area_id`, `tmp_city_id`, etc. on the node itself. `04_relationships.cypher` resolves those into edges and removes the temp properties. This keeps each file self-contained and re-runnable.

### Geospatial
All node types that have coordinates store them as `point({latitude, longitude})` (WGS-84). A point index exists on `Location.coords`, `POI.coords`, and `Hospital.coords`. Use `point.distance(a.coords, b.coords)` — returns metres.

### Full-text indexes
Four composite full-text indexes are created for type-ahead and fuzzy search:
- `ft_locations` — Location/POI/City/Area names + aliases
- `ft_providers` — Hotels/restaurants/agencies
- `ft_activities` — Activities + festivals
- `ft_safety` — Hospitals/rescue/police/embassies

Query with `CALL db.index.fulltext.queryNodes('ft_activities', 'paragliding') YIELD node, score …`.

### Idempotency
Every data-insert uses `MERGE (n {id:...})` so re-running the scripts is safe (updates, never duplicates).

## Resetting

`99_reset.cypher` is inert by default (only a warning message runs). Uncomment one of the four options inside before running — they progress from safe (data only, keep schema) to nuclear (drop everything including constraints).

## Troubleshooting

- **`count { … }` subquery errors on older 5.x**: we've already avoided this — final summaries use `MATCH … WITH count(…)`.
- **APOC procedure not found**: check the DB has APOC core installed, or skip `07_apoc_gds.cypher`.
- **GDS not installed**: run blocks A1–A5 only; the G* blocks need the GDS plugin.
- **Constraint collision**: schema is idempotent (`IF NOT EXISTS`). If you still see a collision, check your DB already has a differently-named constraint on the same (label, property) pair.
- **Geo distance off**: `point.distance` returns metres for WGS-84; divide by 1000 for km.

## Next steps after load

Things we can layer on once the baseline is in:
- **Live data** feeds (weather → Airport edges, flight delays → Flight nodes).
- **Review & rating ingestion** from TripAdvisor / Google / Booking.
- **Vector embeddings** (Neo4j 5.11+ has `db.create.setVectorProperty`) for semantic search.
- **Real-time tourist state** (`CURRENTLY_AT` updated by GPS) feeding Safety Hub dashboards.
- **Sustainability layer** — carbon footprint per activity, green-certified accommodations.
