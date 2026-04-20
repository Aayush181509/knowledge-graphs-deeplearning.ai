// =============================================================
// 06_analytical_queries.cypher — Ready-to-run dashboard / business queries
// Each block is a standalone query. Run individually in Neo4j Browser
// or extract what you need.
// =============================================================

// ---------- Q1: Count entities by label ----------
MATCH (n)
UNWIND labels(n) AS label
RETURN label, count(DISTINCT n) AS nodeCount
ORDER BY nodeCount DESC;


// ---------- Q2: Entire geographic hierarchy as a tree ----------
MATCH path=(np:Country)<-[:PART_OF*]-(:POI)
RETURN path LIMIT 25;


// ---------- Q3: Top 5 highest-altitude POIs ----------
MATCH (p:POI)
WHERE p.altitude_m IS NOT NULL
RETURN p.name, p.category, p.altitude_m
ORDER BY p.altitude_m DESC
LIMIT 5;


// ---------- Q4: All trekking activities with permits required ----------
MATCH (a:Activity {category:'Trekking'})<-[:REQUIRED_FOR]-(p:Permit)
RETURN a.name AS trek, a.difficulty, a.max_altitude_m,
       collect(DISTINCT p.name) AS permits
ORDER BY a.max_altitude_m DESC;


// ---------- Q5: Activities covered by a given insurance provider ----------
// Returns what SafetyWing (INS-SW) policies cover
MATCH (ip:InsuranceProvider {id:'INS-SW'})-[:COVERS]->(a:Activity)
RETURN ip.name AS insurer, a.name AS activity, a.category,
       a.max_altitude_m AS max_alt, a.difficulty
ORDER BY a.max_altitude_m DESC;


// ---------- Q6: Activities NOT covered by a tourist's policy (gap analysis) ----------
MATCH (t:Tourist {id:'T-SARAH'})-[:HOLDS]->(pol:InsurancePolicy)-[:ISSUED_BY]->(ip:InsuranceProvider)
MATCH (t)-[:PARTICIPATES_IN]->(a:Activity)
WHERE NOT (ip)-[:COVERS]->(a)
RETURN t.name, a.name, a.max_altitude_m, pol.altitude_limit_m;


// ---------- Q7: Nearest hospitals (geospatial) to Manang (Annapurna) ----------
WITH point({latitude:28.6670, longitude:84.0167}) AS manang
MATCH (h:Hospital)
WHERE h.coords IS NOT NULL
WITH h, round(point.distance(h.coords, manang)/1000.0, 1) AS dist_km
RETURN h.name, h.services, h.helipad, dist_km
ORDER BY dist_km ASC
LIMIT 5;


// ---------- Q8: Helicopter rescue operators that can reach the Khumbu ----------
MATCH (rs:RescueService {type:'HelicopterRescue'})-[:COVERS_AREA]->(a:Area {id:'A-KHMB'})
MATCH (rs)-[:OPERATED_BY]->(op:HelicopterOperator)
RETURN rs.name, op.name, op.fleet, rs.radius_km
ORDER BY op.fleet DESC;


// ---------- Q9: Activities per season (demand forecasting) ----------
MATCH (a:Activity)-[:BEST_DURING]->(s:Season)
RETURN s.name AS season, s.months, count(a) AS activities,
       collect(a.name)[0..5] AS sample
ORDER BY s.id;


// ---------- Q10: Family-friendly itinerary (difficulty Easy, no high altitude) ----------
MATCH (a:Activity)
WHERE a.difficulty = 'Easy'
  AND (a.max_altitude_m IS NULL OR a.max_altitude_m <= 2500)
OPTIONAL MATCH (a)-[:LOCATED_IN]->(loc)
RETURN a.name, a.category, coalesce(loc.name,'?') AS location,
       a.price_usd
ORDER BY a.price_usd;


// ---------- Q11: Vegan-friendly restaurants near Lakeside Pokhara ----------
MATCH (r:Restaurant)-[:LOCATED_IN]->(a:Area {id:'A-LKSD'}),
      (r)-[:SUPPORTS]->(d:DietaryOption {id:'DT-VGN'})
RETURN r.name, r.rating, r.price_range
ORDER BY r.rating DESC;


// ---------- Q12: Full itinerary of a tourist ----------
MATCH (t:Tourist {id:'T-SARAH'})
OPTIONAL MATCH (t)-[:HOLDS]->(p:Permit)
OPTIONAL MATCH (t)-[:HOLDS]->(v:Visa)
OPTIONAL MATCH (t)-[:PARTICIPATES_IN]->(a:Activity)
OPTIONAL MATCH (t)-[:STAYS_AT]->(s)
OPTIONAL MATCH (t)-[:HIRES]->(g)
RETURN t.name AS tourist,
       collect(DISTINCT v.name) AS visas,
       collect(DISTINCT p.name) AS permits,
       collect(DISTINCT a.name) AS activities,
       collect(DISTINCT labels(s)[0] + ': ' + s.name) AS accommodation,
       collect(DISTINCT g.name) AS hires;


// ---------- Q13: Permit revenue (USD equivalent estimate, 133 NPR≈1 USD) ----------
MATCH (t:Tourist)-[:HOLDS]->(p:Permit)
WITH p,
     coalesce(p.cost_usd, 0) + coalesce(p.cost_npr, 0)/133.0 AS permit_usd,
     count(t) AS tourists_held
RETURN p.name, p.region, permit_usd, tourists_held,
       round(permit_usd * tourists_held, 2) AS total_usd
ORDER BY total_usd DESC;


// ---------- Q14: Risk profile — activities that trigger multiple high-altitude risks ----------
MATCH (a:Activity)-[:HAS_RISK]->(r:RiskFactor)
WHERE r.severity IN ['Severe','Critical']
WITH a, collect(DISTINCT r.name) AS severe_risks, count(DISTINCT r) AS risk_count
WHERE risk_count >= 3
RETURN a.name, a.difficulty, a.max_altitude_m, risk_count, severe_risks
ORDER BY risk_count DESC, a.max_altitude_m DESC;


// ---------- Q15: Tourists currently on a trek (30-day snapshot) ----------
WITH date('2026-04-10') AS today
MATCH (t:Tourist)-[pi:PARTICIPATES_IN]->(a:Activity {category:'Trekking'})
WHERE pi.start_date <= today AND pi.start_date + duration({days:a.duration_days}) >= today
RETURN t.name, a.name, pi.start_date,
       pi.start_date + duration({days:a.duration_days}) AS expected_end;


// ---------- Q16: Festival calendar with location ----------
MATCH (f:Festival)-[:OCCURS_DURING]->(s:Season)
OPTIONAL MATCH (f)-[:CELEBRATED_AT]->(loc)
RETURN f.name, f.month, s.name AS season, f.religion,
       coalesce(loc.name,'Nationwide') AS location
ORDER BY s.id, f.name;


// ---------- Q17: Accommodations within budget along a trek route ----------
// Budget USD 10-35, Khumbu lodges
MATCH (l:Lodge)-[:LOCATED_IN]->(:Area {id:'A-KHMB'})
WHERE l.price_usd_low <= 35
RETURN l.name, l.altitude_m, l.price_usd_low, l.price_usd_high,
       l.has_wifi, l.has_oxygen
ORDER BY l.altitude_m;


// ---------- Q18: Which SIM provider is best for each trekking region? ----------
// Currently a single coverage_pct; extend to per-region coverage edges in prod
MATCH (sim:SIMProvider)
MATCH (a:Area) WHERE a.id IN ['A-KHMB','A-ANAP','A-LANG','A-UMST','A-DOLP']
RETURN a.name AS region, sim.name, sim.coverage_pct,
       CASE WHEN a.id IN ['A-UMST','A-DOLP'] AND sim.id='SIM-NTC' THEN 'Recommended'
            WHEN a.id IN ['A-KHMB','A-ANAP','A-LANG'] THEN 'Either works'
            ELSE 'Limited' END AS recommendation;


// ---------- Q19: Entities tagged to each lifecycle stage ----------
MATCH (s:LifecycleStage)<-[:RELEVANT_TO_STAGE]-(n)
RETURN s.seq, s.name, count(n) AS entity_count,
       collect(DISTINCT labels(n)[0])[0..6] AS sample_labels
ORDER BY s.seq;


// ---------- Q20: End-to-end emergency chain for Maria ----------
MATCH path = (t:Tourist {id:'T-MARIA'})-[:DEVELOPS]->(c:Condition)
              <-[:DIAGNOSES]-(aid:Hospital),
             (t)-[:EVACUATED_BY]->(rs:RescueService)-[:OPERATED_BY]->(op:HelicopterOperator),
             (t)-[:ADMITTED_TO]->(hosp:Hospital),
             (t)-[:FILES]->(claim:InsuranceClaim)-[:CLAIMED_AGAINST]->(pol:InsurancePolicy)
RETURN t.name AS tourist, c.name AS condition,
       aid.name AS diagnosed_at, rs.name AS rescue, op.name AS chopper_operator,
       hosp.name AS admitted_to, claim.amount_usd AS claim_amount,
       claim.status AS claim_status;
