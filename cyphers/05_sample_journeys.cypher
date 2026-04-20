// =============================================================
// 05_sample_journeys.cypher — Five end-to-end tourist journeys
//   J1: Sarah Chen        — EBC trekker
//   J2: Mr. Tanaka        — Buddhist pilgrim
//   J3: Smith Family      — Cultural & wildlife tour
//   J4: Lukas Müller      — Digital nomad in Pokhara
//   J5: Maria González    — HAPE emergency evacuation
// All MERGE-based; safe to re-run.
// =============================================================

// =============================================================
// J1 — SARAH CHEN  (Australian / Backpacker / EBC Trek)
// =============================================================
MERGE (sarah:Tourist {id:'T-SARAH'})
SET  sarah.name='Sarah Chen', sarah.nationality='Australian', sarah.age=32,
     sarah.traveler_type='AdventureTourist', sarah.budget_tier='Mid-range',
     sarah.dietary_pref=['Vegetarian'], sarah.emergency_contact='+61-411-555-987',
     sarah.arrival_date=date('2026-04-05'), sarah.departure_date=date('2026-04-25');

// Pre-arrival
MATCH (sarah:Tourist {id:'T-SARAH'}), (v:Visa {id:'V-T30'})
MERGE (sarah)-[:HOLDS]->(v);

MERGE (ins:InsurancePolicy {id:'POL-SARAH-WN-2026'})
SET  ins.policy_no='WN-AU-99231', ins.altitude_limit_m=6000, ins.valid_from=date('2026-04-01'), ins.valid_to=date('2026-04-30');
MATCH (sarah:Tourist {id:'T-SARAH'}), (ip:InsuranceProvider {id:'INS-WN'}), (ins:InsurancePolicy {id:'POL-SARAH-WN-2026'})
MERGE (sarah)-[:HOLDS]->(ins)
MERGE (ins)-[:ISSUED_BY]->(ip);

MATCH (sarah:Tourist {id:'T-SARAH'}), (ta:TravelAgency {id:'TA-HG'})
MERGE (sarah)-[:BOOKS_WITH]->(ta);

// Permits held
MATCH (sarah:Tourist {id:'T-SARAH'}), (p:Permit) WHERE p.id IN ['PMT-TIMS','PMT-SNP','PMT-KPL']
MERGE (sarah)-[:HOLDS]->(p);

// Entry
MATCH (sarah:Tourist {id:'T-SARAH'}), (ap:Airport {id:'AIR-TIA'})
MERGE (sarah)-[:ARRIVES_AT {date:date('2026-04-05')}]->(ap);

// Transportation
MATCH (sarah:Tourist {id:'T-SARAH'}), (al:Airline {id:'AL-TR'}), (ap:Airport {id:'AIR-LUA'})
MERGE (sarah)-[:USES {flight_no:'YT-101', date:date('2026-04-08')}]->(al)
MERGE (sarah)-[:TRANSITS_THROUGH]->(ap);

// Accommodation chain
MATCH (sarah:Tourist {id:'T-SARAH'}), (h:Hotel {id:'H-KGH'})
MERGE (sarah)-[:STAYS_AT {nights:2, date_in:date('2026-04-05')}]->(h);

MATCH (sarah:Tourist {id:'T-SARAH'}), (l:Lodge) WHERE l.id IN ['LDG-NMC','LDG-DING','LDG-LOB','LDG-GRP']
MERGE (sarah)-[:STAYS_AT]->(l);

// Activity + guide + porter
MATCH (sarah:Tourist {id:'T-SARAH'}), (a:Activity {id:'ACT-EBC'})
MERGE (sarah)-[:PARTICIPATES_IN {start_date:date('2026-04-08')}]->(a);

MATCH (sarah:Tourist {id:'T-SARAH'}), (g:Guide {id:'GUI-PEM'}), (p:Porter {id:'POR-TEN'})
MERGE (sarah)-[:HIRES {role:'Lead Guide'}]->(g)
MERGE (sarah)-[:HIRES {role:'Porter'}]->(p);

// POI visits
MATCH (sarah:Tourist {id:'T-SARAH'}), (poi:POI) WHERE poi.id IN ['POI-TNGB','POI-EBC','POI-KALA']
MERGE (sarah)-[:VISITS]->(poi);

// SIM
MATCH (sarah:Tourist {id:'T-SARAH'}), (sp:SIMProvider {id:'SIM-NCE'})
MERGE (sarah)-[:USES {pack:'Tourist 30GB', npr:1500}]->(sp);

// =============================================================
// J2 — MR. TANAKA  (Japanese / Buddhist Pilgrim)
// =============================================================
MERGE (tan:Tourist {id:'T-TANAKA'})
SET tan.name='Hiroshi Tanaka', tan.nationality='Japanese', tan.age=67,
    tan.traveler_type='Pilgrim', tan.dietary_pref=['Vegetarian'],
    tan.arrival_date=date('2026-05-10'), tan.departure_date=date('2026-05-22');

MATCH (tan:Tourist {id:'T-TANAKA'}), (v:Visa {id:'V-T15'})
MERGE (tan)-[:HOLDS]->(v);

MATCH (tan:Tourist {id:'T-TANAKA'}), (ta:TravelAgency {id:'TA-PLG'})
MERGE (tan)-[:BOOKS_WITH]->(ta);

MATCH (tan:Tourist {id:'T-TANAKA'}), (ap:Airport {id:'AIR-GBA'})
MERGE (tan)-[:ARRIVES_AT {date:date('2026-05-10')}]->(ap);

MATCH (tan:Tourist {id:'T-TANAKA'}), (h:Hotel {id:'H-KAS'})
MERGE (tan)-[:STAYS_AT {nights:3}]->(h);

// Pilgrimage activities
MATCH (tan:Tourist {id:'T-TANAKA'}), (a:Activity) WHERE a.id IN ['ACT-PIL-MUKT','ACT-MED-KOP','ACT-HER-VAL']
MERGE (tan)-[:PARTICIPATES_IN]->(a);

// POI visits
MATCH (tan:Tourist {id:'T-TANAKA'}), (poi:POI) WHERE poi.id IN ['POI-MAYA','POI-ASOK','POI-WPP','POI-BOUD','POI-SWYM','POI-MUKT']
MERGE (tan)-[:VISITS]->(poi);

// Festival attendance (Buddha Jayanti)
MATCH (tan:Tourist {id:'T-TANAKA'}), (f:Festival {id:'FES-BUD'})
MERGE (tan)-[:ATTENDS {date:date('2026-05-12')}]->(f);

// =============================================================
// J3 — SMITH FAMILY  (British / Family / Cultural + Wildlife)
// =============================================================
MERGE (smith:Tourist {id:'T-SMITH-GRP'})
SET smith.name='Smith Family (group of 4)', smith.nationality='British',
    smith.traveler_type='FamilyTraveler', smith.budget_tier='Luxury',
    smith.group_size=4, smith.arrival_date=date('2026-03-20'), smith.departure_date=date('2026-04-02');

MATCH (smith:Tourist {id:'T-SMITH-GRP'}), (v:Visa {id:'V-T15'})
MERGE (smith)-[:HOLDS {count:4}]->(v);

MATCH (smith:Tourist {id:'T-SMITH-GRP'}), (h:Hotel {id:'H-DWK'})
MERGE (smith)-[:STAYS_AT {nights:4, rooms:2}]->(h);

MATCH (smith:Tourist {id:'T-SMITH-GRP'}), (h:Resort {id:'H-TGR'})
MERGE (smith)-[:STAYS_AT {nights:3, rooms:2}]->(h);

MATCH (smith:Tourist {id:'T-SMITH-GRP'}), (h:Resort {id:'H-FSH'})
MERGE (smith)-[:STAYS_AT {nights:3, rooms:2}]->(h);

MATCH (smith:Tourist {id:'T-SMITH-GRP'}), (a:Activity)
WHERE a.id IN ['ACT-HER-VAL','ACT-COOK','ACT-CHT-SAF','ACT-BOAT-PHE']
MERGE (smith)-[:PARTICIPATES_IN]->(a);

MATCH (smith:Tourist {id:'T-SMITH-GRP'}), (poi:POI)
WHERE poi.id IN ['POI-KDS','POI-PDS','POI-BDS','POI-PASH','POI-BOUD','POI-SWYM','POI-CNP','POI-PHEW','POI-SARK']
MERGE (smith)-[:VISITS]->(poi);

MATCH (smith:Tourist {id:'T-SMITH-GRP'}), (al:Airline {id:'AL-BU'})
MERGE (smith)-[:USES {route:'KTM-BHR-KTM'}]->(al);

MATCH (smith:Tourist {id:'T-SMITH-GRP'}), (g:Guide {id:'GUI-CUL'})
MERGE (smith)-[:HIRES {role:'Cultural Guide', days:5}]->(g);

MATCH (smith:Tourist {id:'T-SMITH-GRP'}), (r:Restaurant) WHERE r.id IN ['R-KGN','R-NEW','R-MOD']
MERGE (smith)-[:DINES_AT]->(r);

// =============================================================
// J4 — LUKAS MÜLLER  (German / Digital Nomad)
// =============================================================
MERGE (lukas:Tourist {id:'T-LUKAS'})
SET lukas.name='Lukas Müller', lukas.nationality='German', lukas.age=29,
    lukas.traveler_type='DigitalNomad', lukas.budget_tier='Mid-range',
    lukas.arrival_date=date('2026-02-15'), lukas.departure_date=date('2026-05-15');

MATCH (lukas:Tourist {id:'T-LUKAS'}), (v:Visa {id:'V-T90'})
MERGE (lukas)-[:HOLDS]->(v);

MATCH (lukas:Tourist {id:'T-LUKAS'}), (h:Resort {id:'H-FSH'})
MERGE (lukas)-[:STAYS_AT {nights:90}]->(h);

MATCH (lukas:Tourist {id:'T-LUKAS'}), (sp:SIMProvider {id:'SIM-NCE'})
MERGE (lukas)-[:USES {pack:'100GB monthly'}]->(sp);

MATCH (lukas:Tourist {id:'T-LUKAS'}), (a:Activity) WHERE a.id IN ['ACT-PARA','ACT-YOG-POK','ACT-MTB-PK','ACT-BOAT-PHE','ACT-ZIP']
MERGE (lukas)-[:PARTICIPATES_IN]->(a);

MATCH (lukas:Tourist {id:'T-LUKAS'}), (r:Restaurant) WHERE r.id IN ['R-MOD','R-KOP','R-LKS-FISH']
MERGE (lukas)-[:DINES_AT]->(r);

MATCH (lukas:Tourist {id:'T-LUKAS'}), (atm:ATM {id:'ATM-SBL-LKS'})
MERGE (lukas)-[:WITHDRAWS_FROM]->(atm);

MATCH (lukas:Tourist {id:'T-LUKAS'}), (w:DigitalWallet {id:'WAL-ESW'})
MERGE (lukas)-[:USES]->(w);

// =============================================================
// J5 — MARIA GONZÁLEZ  (Spanish / HAPE emergency on Annapurna)
// =============================================================
MERGE (mar:Tourist {id:'T-MARIA'})
SET mar.name='Maria González', mar.nationality='Spanish', mar.age=41,
    mar.traveler_type='AdventureTourist', mar.budget_tier='Mid-range',
    mar.arrival_date=date('2026-04-01'), mar.departure_date=date('2026-04-21');

MATCH (mar:Tourist {id:'T-MARIA'}), (v:Visa {id:'V-T30'})
MERGE (mar)-[:HOLDS]->(v);

MERGE (insM:InsurancePolicy {id:'POL-MARIA-IMG-2026'})
SET insM.policy_no='IMG-ESP-44102', insM.altitude_limit_m=6500, insM.valid_from=date('2026-03-30'), insM.valid_to=date('2026-04-30');
MATCH (mar:Tourist {id:'T-MARIA'}), (ip:InsuranceProvider {id:'INS-IMG'}), (insM:InsurancePolicy {id:'POL-MARIA-IMG-2026'})
MERGE (mar)-[:HOLDS]->(insM)
MERGE (insM)-[:ISSUED_BY]->(ip);

MATCH (mar:Tourist {id:'T-MARIA'}), (p:Permit) WHERE p.id IN ['PMT-TIMS','PMT-ACAP']
MERGE (mar)-[:HOLDS]->(p);

MATCH (mar:Tourist {id:'T-MARIA'}), (a:Activity {id:'ACT-ANC'})
MERGE (mar)-[:PARTICIPATES_IN {start_date:date('2026-04-04')}]->(a);

MATCH (mar:Tourist {id:'T-MARIA'}), (l:Lodge {id:'LDG-MAN'})
MERGE (mar)-[:STAYS_AT]->(l);

// Maria's location at incident time
MATCH (mar:Tourist {id:'T-MARIA'}), (a:Area {id:'A-ANAP'})
MERGE (mar)-[:CURRENTLY_AT {at:datetime('2026-04-09T07:00:00')}]->(a);

// Develops HAPE
MERGE (cond:Condition {id:'CND-MARIA-HAPE-2026'})
SET cond.name='HAPE', cond.severity='Critical',
    cond.altitude_m=3540, cond.detected_at=datetime('2026-04-09T06:30:00');

MATCH (mar:Tourist {id:'T-MARIA'}), (cond:Condition {id:'CND-MARIA-HAPE-2026'}), (rsk:RiskFactor {id:'RSK-HAPE'})
MERGE (mar)-[:DEVELOPS]->(cond)
MERGE (cond)-[:INSTANCE_OF]->(rsk);

// HRA Manang diagnoses
MATCH (mar:Tourist {id:'T-MARIA'}), (h:Hospital {id:'HRA-MAN'})
MERGE (mar)-[:CONTACTS {at:datetime('2026-04-09T06:45:00')}]->(h)
MERGE (h)-[:DIAGNOSES]->(cond);

// Insurance approval + rescue dispatch
MATCH (insM:InsurancePolicy {id:'POL-MARIA-IMG-2026'}), (rs:RescueService {id:'RSC-HEL-SIM'})
MERGE (insM)-[:APPROVES_EVAC {at:datetime('2026-04-09T07:15:00'), authorization:'AUTH-IMG-9912'}]->(rs);

// Helicopter evac
MATCH (mar:Tourist {id:'T-MARIA'}), (rs:RescueService {id:'RSC-HEL-SIM'})
MERGE (mar)-[:EVACUATED_BY {at:datetime('2026-04-09T07:55:00'), eta_min:45, from:'Manang', to:'Kathmandu'}]->(rs);

// Admitted to CIWEC
MATCH (mar:Tourist {id:'T-MARIA'}), (h:Hospital {id:'HSP-CIWEC'})
MERGE (mar)-[:ADMITTED_TO {at:datetime('2026-04-09T08:40:00')}]->(h)
MERGE (h)-[:TREATS]->(cond);

// Insurance covers cost
MERGE (claim:InsuranceClaim {id:'CLM-MARIA-2026-001'})
SET claim.amount_usd=8200, claim.status='Approved', claim.filed_on=date('2026-04-10');

MATCH (mar:Tourist {id:'T-MARIA'}), (claim:InsuranceClaim {id:'CLM-MARIA-2026-001'}), (insM:InsurancePolicy {id:'POL-MARIA-IMG-2026'})
MERGE (mar)-[:FILES]->(claim)
MERGE (claim)-[:CLAIMED_AGAINST]->(insM);

// Embassy notification (Spanish)
MERGE (es:Embassy {id:'EMB-ES'}) SET es.name='Embassy of Spain', es.country='Spain', es.contact='+977-1-4225601';
MATCH (es:Embassy {id:'EMB-ES'}), (c:City {id:'CT-KTM'}) MERGE (es)-[:LOCATED_IN]->(c);
MATCH (mar:Tourist {id:'T-MARIA'}), (es:Embassy {id:'EMB-ES'})
MERGE (mar)-[:NOTIFIED]->(es);

MATCH (t:Tourist)
RETURN "5 tourist journeys loaded" AS status, count(t) AS tourists;
