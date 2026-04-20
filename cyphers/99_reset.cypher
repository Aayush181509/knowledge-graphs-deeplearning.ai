// =============================================================
// 99_reset.cypher — DESTRUCTIVE: drops all data and schema
// EVERYTHING IS COMMENTED OUT BY DEFAULT.
// To use, uncomment the section you want.
// =============================================================

// ---- Option A: Delete data only, keep schema -----------------
// CALL apoc.periodic.iterate(
//   "MATCH (n) RETURN n",
//   "DETACH DELETE n",
//   {batchSize:1000, parallel:false}
// ) YIELD batches, total RETURN batches, total;

// ---- Option B: Delete data without APOC ----------------------
// MATCH (n) DETACH DELETE n;

// ---- Option C: Drop ALL constraints + indexes ----------------
// SHOW CONSTRAINTS YIELD name
// CALL apoc.cypher.doIt('DROP CONSTRAINT ' + name + ' IF EXISTS', {}) YIELD value
// RETURN count(*);
//
// SHOW INDEXES YIELD name
// CALL apoc.cypher.doIt('DROP INDEX '  + name + ' IF EXISTS', {}) YIELD value
// RETURN count(*);

// ---- Option D: Full nuclear reset (data + schema) -------------
// MATCH (n) DETACH DELETE n;
// CALL apoc.schema.assert({}, {});

RETURN "reset script — currently inert. Uncomment a section before running." AS warning;
