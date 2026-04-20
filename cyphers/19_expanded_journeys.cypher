// =============================================================
// 19_expanded_journeys.cypher — Phase 11 Part B: 10 Tourist Journey Personas
// Each journey: Tourist node + full lifecycle edges
//   Pre-Arrival → Entry → Transport → Stay → Activity → Exit
//   Permits, insurance, specific accommodations, restaurants, activities
//   Edge cases (weather, altitude, visa extension)
//   Financial transactions, communication setup
// All MERGE-based, idempotent.
// =============================================================


// ================================================================
//  JOURNEY 1: MIN-JI PARK — Solo female backpacker from South Korea
//  Route: Kathmandu → Annapurna Circuit (21 days)
// ================================================================

MERGE (t:Tourist {id:'T-MINJI'})
SET t.name='Min-ji Park', t.nationality='South Korean', t.age=28,
    t.gender='Female', t.travel_style='Solo Backpacker',
    t.budget_per_day_usd=35, t.trip_days=21,
    t.notes='Experienced solo female trekker. Vegetarian. Speaks Korean, basic English.';

// Pre-Arrival: Visa, Insurance, Permits
MATCH (t:Tourist {id:'T-MINJI'}), (v:Visa {id:'V-T30'})
MERGE (t)-[:HOLDS {obtained_at:'Tribhuvan Airport on arrival', date:'2026-10-05'}]->(v);

MATCH (t:Tourist {id:'T-MINJI'}), (ins:InsuranceProvider {id:'INS-WN'})
MERGE (t)-[:INSURED_BY {policy:'POL-MINJI-WN-2026', coverage:'High altitude trekking + helicopter rescue',
      coverage_altitude_m:6000, cost_usd:180}]->(ins);

MATCH (t:Tourist {id:'T-MINJI'}), (p:Permit {id:'PMT-TIMS'})
MERGE (t)-[:HOLDS {obtained_at:'Nepal Tourism Board Kathmandu', date:'2026-10-06'}]->(p);

MATCH (t:Tourist {id:'T-MINJI'}), (p:Permit {id:'PMT-ACAP'})
MERGE (t)-[:HOLDS {obtained_at:'Nepal Tourism Board Kathmandu', date:'2026-10-06'}]->(p);

// Entry
MATCH (t:Tourist {id:'T-MINJI'}), (a:POI {id:'AIR-TIA'})
MERGE (t)-[:ARRIVES_AT {flight:'KE-695 Seoul→Kathmandu via Bangkok', date:'2026-10-05'}]->(a);

// Communication
MATCH (t:Tourist {id:'T-MINJI'}), (sim {id:'SIM-NCE'})
MERGE (t)-[:PURCHASES {item:'NTC Tourist SIM 30-day data pack', cost_npr:1500, date:'2026-10-05', location:'Airport'}]->(sim);

// Financial
MATCH (t:Tourist {id:'T-MINJI'}), (atm {id:'ATM-NAB-THA'})
MERGE (t)-[:WITHDRAWS_FROM {amount_npr:50000, fee_npr:500, date:'2026-10-05'}]->(atm);

MATCH (t:Tourist {id:'T-MINJI'}), (exc {id:'EXC-CNT-THA'})
MERGE (t)-[:EXCHANGES_AT {from_currency:'KRW', amount_usd:300, date:'2026-10-06'}]->(exc);

// Stay
MATCH (t:Tourist {id:'T-MINJI'}), (h {id:'H-FFB'})
MERGE (t)-[:STAYS_AT {nights:2, date_in:'2026-10-05', date_out:'2026-10-07', cost_per_night_usd:15}]->(h);

// Transport to Besisahar
MATCH (t:Tourist {id:'T-MINJI'}), (bus {id:'BUS-GOL'})
MERGE (t)-[:RIDES {route:'Kathmandu→Besisahar', date:'2026-10-07', cost_npr:800, hours:7}]->(bus);

// Hire guide (mandatory for solo trekkers since 2023)
MATCH (t:Tourist {id:'T-MINJI'}), (ta {id:'TA-HG'})
MERGE (t)-[:BOOKS_WITH {service:'Annapurna Circuit guide', date:'2026-10-06', cost_usd:350}]->(ta);

MATCH (t:Tourist {id:'T-MINJI'}), (g {id:'GUI-ANG'})
MERGE (t)-[:HIRES {role:'Trekking Guide', days:16, daily_rate_usd:25}]->(g);

// Trek — Annapurna Circuit lodges (sampling key stops)
UNWIND [
  {lid:'LDG-TAL',  night:'2026-10-08', nights:1},
  {lid:'LDG-DRP',  night:'2026-10-10', nights:1},
  {lid:'LDG-CHA',  night:'2026-10-12', nights:1},
  {lid:'LDG-PIS',  night:'2026-10-13', nights:1},
  {lid:'LDG-MAN2', night:'2026-10-14', nights:2},
  {lid:'LDG-THO',  night:'2026-10-17', nights:1},
  {lid:'LDG-MUK2', night:'2026-10-18', nights:1},
  {lid:'LDG-MAR',  night:'2026-10-19', nights:1},
  {lid:'LDG-KAG',  night:'2026-10-20', nights:1}
] AS s
MATCH (t:Tourist {id:'T-MINJI'}), (l {id:s.lid})
MERGE (t)-[:STAYS_AT {date_in:s.night, nights:s.nights, cost_per_night_npr:500}]->(l);

// Activity
MATCH (t:Tourist {id:'T-MINJI'}), (act:Activity {id:'ACT-ANC'})
MERGE (t)-[:PARTICIPATES_IN {start_date:'2026-10-07', end_date:'2026-10-23',
      edge_case:'Mild AMS at Thorong La (5416m) — descended to Muktinath, recovered after rest day'}]->(act);

// Visits key POIs
MATCH (t:Tourist {id:'T-MINJI'}), (poi:POI {id:'POI-THOR'})
MERGE (t)-[:VISITS {date:'2026-10-17', note:'Crossed Thorong La 5416m at dawn. Mild headache but completed.'}]->(poi);

MATCH (t:Tourist {id:'T-MINJI'}), (poi:POI {id:'POI-MUKT'})
MERGE (t)-[:VISITS {date:'2026-10-18'}]->(poi);

// Post-trek spa
MATCH (t:Tourist {id:'T-MINJI'}), (sp:SpaWellness {id:'SPA-LKS1'})
MERGE (t)-[:USES_SERVICE {date:'2026-10-24', service:'Deep Tissue Massage', cost_npr:3000}]->(sp);

// Dining
MATCH (t:Tourist {id:'T-MINJI'}), (r {id:'R-BHO'})
MERGE (t)-[:DINES_AT {date:'2026-10-06', meal:'Dal Bhat Power'}]->(r);

// Translation service (needed for police report — minor theft in Pokhara)
MATCH (t:Tourist {id:'T-MINJI'}), (ts:TranslationService {id:'TRN-PKR'})
MERGE (t)-[:USES_SERVICE {date:'2026-10-25', reason:'Help filing police report for lost trekking pole',
      edge_case:'Korean→English→Nepali translation chain'}]->(ts);

// Exit
MATCH (t:Tourist {id:'T-MINJI'}), (a:POI {id:'AIR-TIA'})
MERGE (t)-[:DEPARTS_FROM {flight:'KE-696 Kathmandu→Seoul', date:'2026-10-26'}]->(a);


// ================================================================
//  JOURNEY 2: ROBERT & LINDA THOMPSON — Retired US couple, luxury cultural tour
//  Route: Kathmandu → Bhaktapur → Pokhara → Chitwan → Lumbini (18 days)
// ================================================================

MERGE (t:Tourist {id:'T-THOMPSON'})
SET t.name='Robert & Linda Thompson', t.nationality='American', t.age=68,
    t.group_size=2, t.travel_style='Luxury Cultural',
    t.budget_per_day_usd=350, t.trip_days=18,
    t.notes='Retired teachers. No trekking. Focus on heritage, culture, wildlife. Linda has mild mobility issues.';

MATCH (t:Tourist {id:'T-THOMPSON'}), (v:Visa {id:'V-T30'})
MERGE (t)-[:HOLDS {obtained_at:'Online pre-arrival', date:'2026-11-01'}]->(v);

MATCH (t:Tourist {id:'T-THOMPSON'}), (ins:InsuranceProvider {id:'INS-AXA'})
MERGE (t)-[:INSURED_BY {policy:'POL-THOMP-AXA-2026', coverage:'Medical + evacuation, no high altitude',
      cost_usd:320}]->(ins);

MATCH (t:Tourist {id:'T-THOMPSON'}), (a:POI {id:'AIR-TIA'})
MERGE (t)-[:ARRIVES_AT {flight:'QR-652 Doha→Kathmandu', date:'2026-11-01'}]->(a);

MATCH (t:Tourist {id:'T-THOMPSON'}), (sim {id:'SIM-NCE'})
MERGE (t)-[:PURCHASES {item:'Ncell tourist SIM', cost_npr:1500, date:'2026-11-01'}]->(sim);

// Financial
MATCH (t:Tourist {id:'T-THOMPSON'}), (exc {id:'EXC-TIA-ARR'})
MERGE (t)-[:EXCHANGES_AT {from_currency:'USD', amount_usd:500, date:'2026-11-01'}]->(exc);

MATCH (t:Tourist {id:'T-THOMPSON'}), (atm {id:'ATM-HBL-THA'})
MERGE (t)-[:WITHDRAWS_FROM {amount_npr:60000, date:'2026-11-02'}]->(atm);

// Books private cultural guide for entire trip
MATCH (t:Tourist {id:'T-THOMPSON'}), (ta {id:'TA-NAT'})
MERGE (t)-[:BOOKS_WITH {service:'18-day luxury cultural tour', cost_usd:4500, date:'2026-09-15'}]->(ta);

MATCH (t:Tourist {id:'T-THOMPSON'}), (g {id:'GUI-CUL'})
MERGE (t)-[:HIRES {role:'Cultural Guide', days:18, daily_rate_usd:50}]->(g);

// Accommodations — luxury chain
UNWIND [
  {hid:'H-DWK',  nights:4, date_in:'2026-11-01', cost:250},
  {hid:'H-HYT',  nights:2, date_in:'2026-11-05', cost:200},
  {hid:'H-TPC',  nights:3, date_in:'2026-11-07', cost:180},
  {hid:'H-TGR',  nights:3, date_in:'2026-11-10', cost:220},
  {hid:'H-KAS',  nights:2, date_in:'2026-11-13', cost:120},
  {hid:'H-SOA',  nights:3, date_in:'2026-11-15', cost:230}
] AS s
MATCH (t:Tourist {id:'T-THOMPSON'}), (h {id:s.hid})
MERGE (t)-[:STAYS_AT {date_in:s.date_in, nights:s.nights, cost_per_night_usd:s.cost}]->(h);

// Activities
MATCH (t:Tourist {id:'T-THOMPSON'}), (act:Activity {id:'ACT-HER-VAL'})
MERGE (t)-[:PARTICIPATES_IN {date:'2026-11-02'}]->(act);

MATCH (t:Tourist {id:'T-THOMPSON'}), (act:Activity {id:'ACT-COOK'})
MERGE (t)-[:PARTICIPATES_IN {date:'2026-11-03', note:'Newari cooking class'}]->(act);

MATCH (t:Tourist {id:'T-THOMPSON'}), (act:Activity {id:'ACT-CHT-SAF'})
MERGE (t)-[:PARTICIPATES_IN {date:'2026-11-11', note:'Private jeep safari — Linda difficulty walking'}]->(act);

MATCH (t:Tourist {id:'T-THOMPSON'}), (act:Activity {id:'ACT-BRD-SAF'})
MERGE (t)-[:PARTICIPATES_IN {date:'2026-11-12'}]->(act);

MATCH (t:Tourist {id:'T-THOMPSON'}), (act:Activity {id:'ACT-BOAT-PHE'})
MERGE (t)-[:PARTICIPATES_IN {date:'2026-11-08'}]->(act);

// POI Visits
UNWIND ['POI-KDS','POI-PDS','POI-BDS','POI-SWYM','POI-BOUD','POI-PASH','POI-MAYA'] AS pid
MATCH (t:Tourist {id:'T-THOMPSON'}), (poi:POI {id:pid})
MERGE (t)-[:VISITS]->(poi);

// Dining — luxury restaurants
MATCH (t:Tourist {id:'T-THOMPSON'}), (r {id:'R-KGN'})
MERGE (t)-[:DINES_AT {date:'2026-11-02', meal:'Fine Nepali dinner'}]->(r);

MATCH (t:Tourist {id:'T-THOMPSON'}), (r {id:'R-NEW'})
MERGE (t)-[:DINES_AT {date:'2026-11-04', meal:'Newari feast in Patan'}]->(r);

// Spa
MATCH (t:Tourist {id:'T-THOMPSON'}), (sp:SpaWellness {id:'SPA-DWR'})
MERGE (t)-[:USES_SERVICE {date:'2026-11-02', service:'Couples Ayurveda treatment'}]->(sp);

// Shopping
MATCH (t:Tourist {id:'T-THOMPSON'}), (sz:ShoppingZone {id:'SHZ-PAT'})
MERGE (t)-[:SHOPS_AT {date:'2026-11-04', purchases:'Bronze Buddha statue, Thangka painting', spent_usd:450}]->(sz);

// Ship purchases home
MATCH (t:Tourist {id:'T-THOMPSON'}), (ps:PostalService {id:'POST-DHL'})
MERGE (t)-[:USES_SERVICE {date:'2026-11-16', service:'Ship antiques to USA', cost_usd:180, weight_kg:12}]->(ps);

// Domestic flights
MATCH (t:Tourist {id:'T-THOMPSON'}), (al {id:'AL-BU'})
MERGE (t)-[:FLIES_WITH {route:'Kathmandu→Pokhara', date:'2026-11-07', cost_usd:120}]->(al);

MATCH (t:Tourist {id:'T-THOMPSON'}), (al {id:'AL-YT'})
MERGE (t)-[:FLIES_WITH {route:'Bharatpur→Kathmandu', date:'2026-11-15', cost_usd:100}]->(al);

// Edge case: Linda's knee issue — hospital visit
MATCH (t:Tourist {id:'T-THOMPSON'}), (h:Hospital {id:'HSP-CIWEC'})
MERGE (t)-[:VISITS_HOSPITAL {date:'2026-11-16', reason:'Linda knee pain after Chitwan walking',
      outcome:'Anti-inflammatory prescribed, rest recommended', cost_usd:85,
      edge_case:'Travel insurance claim filed with AXA'}]->(h);

MATCH (t:Tourist {id:'T-THOMPSON'}), (a:POI {id:'AIR-TIA'})
MERGE (t)-[:DEPARTS_FROM {flight:'QR-653 Kathmandu→Doha', date:'2026-11-18'}]->(a);


// ================================================================
//  JOURNEY 3: RAJESH SHARMA GROUP — 6 Indian pilgrims
//  Route: Sunauli border → Lumbini → Muktinath → Pashupatinath (12 days)
// ================================================================

MERGE (t:Tourist {id:'T-RAJESH-GRP'})
SET t.name='Rajesh Sharma Group', t.nationality='Indian', t.age=52,
    t.group_size=6, t.travel_style='Pilgrimage Group',
    t.budget_per_day_usd=40, t.trip_days=12,
    t.notes='Hindu pilgrimage group from Varanasi. Pure vegetarian. Oldest member 72 years.';

MATCH (t:Tourist {id:'T-RAJESH-GRP'}), (v:Visa {id:'V-INX'})
MERGE (t)-[:HOLDS {note:'Indian nationals — no visa required'}]->(v);

// Entry via land border
MATCH (t:Tourist {id:'T-RAJESH-GRP'}), (lb {id:'LB-SUN'})
MERGE (t)-[:ENTERS_VIA {date:'2026-10-15', transport:'Private bus from Varanasi'}]->(lb);

// SIM
MATCH (t:Tourist {id:'T-RAJESH-GRP'}), (sim {id:'SIM-NTC'})
MERGE (t)-[:PURCHASES {item:'NTC SIM — works at Muktinath', cost_npr:500, date:'2026-10-15'}]->(sim);

// Financial — Indian rupees accepted near border
MATCH (t:Tourist {id:'T-RAJESH-GRP'}), (exc {id:'EXC-BHW'})
MERGE (t)-[:EXCHANGES_AT {from_currency:'INR', amount_inr:100000, date:'2026-10-15'}]->(exc);

// Stay
UNWIND [
  {hid:'H-LBP',  nights:2, date_in:'2026-10-15', cost:25},
  {hid:'H-KAS',  nights:1, date_in:'2026-10-17', cost:30},
  {hid:'H-JOM',  nights:2, date_in:'2026-10-19', cost:20},
  {hid:'H-FFB',  nights:3, date_in:'2026-10-22', cost:18},
  {hid:'H-AMB',  nights:2, date_in:'2026-10-25', cost:22}
] AS s
MATCH (t:Tourist {id:'T-RAJESH-GRP'}), (h {id:s.hid})
MERGE (t)-[:STAYS_AT {date_in:s.date_in, nights:s.nights, cost_per_night_usd:s.cost}]->(h);

// Pilgrimage activities
MATCH (t:Tourist {id:'T-RAJESH-GRP'}), (act:Activity {id:'ACT-PIL-MUKT'})
MERGE (t)-[:PARTICIPATES_IN {date:'2026-10-20',
      note:'Group performed 108 water spout bath ritual at Muktinath'}]->(act);

MATCH (t:Tourist {id:'T-RAJESH-GRP'}), (act:Activity {id:'ACT-PASH'})
MERGE (t)-[:PARTICIPATES_IN {date:'2026-10-23',
      note:'Evening aarti ceremony at Pashupatinath'}]->(act);

MATCH (t:Tourist {id:'T-RAJESH-GRP'}), (act:Activity {id:'ACT-JNKP'})
MERGE (t)-[:PARTICIPATES_IN {date:'2026-10-25',
      note:'Visit to Janaki Mandir in Janakpur'}]->(act);

// POI visits
UNWIND ['POI-MAYA','POI-ASOK','POI-MUKT','POI-PASH','POI-BOUD','POI-SWYM'] AS pid
MATCH (t:Tourist {id:'T-RAJESH-GRP'}), (poi:POI {id:pid})
MERGE (t)-[:VISITS]->(poi);

// Transport: Fly Pokhara→Jomsom for Muktinath
MATCH (t:Tourist {id:'T-RAJESH-GRP'}), (al {id:'AL-TR'})
MERGE (t)-[:FLIES_WITH {route:'Pokhara→Jomsom', date:'2026-10-18',
      edge_case:'Flight delayed 1 day due to bad weather — extra night in Pokhara',
      cost_usd:110}]->(al);

// Bus Bhairahawa→Pokhara
MATCH (t:Tourist {id:'T-RAJESH-GRP'}), (bus {id:'BUS-SAJ'})
MERGE (t)-[:RIDES {route:'Bhairahawa→Pokhara', date:'2026-10-17', cost_npr:600}]->(bus);

// Dining (vegetarian only)
MATCH (t:Tourist {id:'T-RAJESH-GRP'}), (r {id:'R-BHO'})
MERGE (t)-[:DINES_AT {date:'2026-10-22', meal:'Pure vegetarian thali',
      dietary:'Vegetarian, no onion/garlic (sattvic)'}]->(r);

// Edge case: Eldest member (72) mild altitude sickness at Muktinath (3710m)
MATCH (t:Tourist {id:'T-RAJESH-GRP'}), (phm {id:'PHM-JOM'})
MERGE (t)-[:VISITS_PHARMACY {date:'2026-10-20', reason:'Diamox for 72-year-old member, mild AMS at Muktinath',
      edge_case:'Advised to descend if symptoms worsen'}]->(phm);

// Exit via land border
MATCH (t:Tourist {id:'T-RAJESH-GRP'}), (lb {id:'LB-SUN'})
MERGE (t)-[:EXITS_VIA {date:'2026-10-27', transport:'Bus to Varanasi'}]->(lb);


// ================================================================
//  JOURNEY 4: WANG WEI GROUP — Chinese tourist group
//  Route: Kathmandu → Everest Helicopter → Chitwan → Pokhara (10 days)
// ================================================================

MERGE (t:Tourist {id:'T-WANG-GRP'})
SET t.name='Wang Wei Group', t.nationality='Chinese', t.age=45,
    t.group_size=8, t.travel_style='Package Tour',
    t.budget_per_day_usd=200, t.trip_days=10,
    t.notes='Middle-class group from Chengdu. Mandarin only. Travel agency handles logistics.';

MATCH (t:Tourist {id:'T-WANG-GRP'}), (v:Visa {id:'V-GRT'})
MERGE (t)-[:HOLDS {note:'Chinese nationals — gratis visa', date:'2026-03-10'}]->(v);

MATCH (t:Tourist {id:'T-WANG-GRP'}), (ins:InsuranceProvider {id:'INS-GLO'})
MERGE (t)-[:INSURED_BY {policy:'POL-WANG-GLO-2026', coverage:'Standard travel + helicopter scenic flight',
      cost_usd:100}]->(ins);

MATCH (t:Tourist {id:'T-WANG-GRP'}), (a:POI {id:'AIR-TIA'})
MERGE (t)-[:ARRIVES_AT {flight:'3U-8719 Chengdu→Kathmandu', date:'2026-03-10'}]->(a);

MATCH (t:Tourist {id:'T-WANG-GRP'}), (sim {id:'SIM-NCE'})
MERGE (t)-[:PURCHASES {item:'Ncell SIM with data', cost_npr:1500, date:'2026-03-10'}]->(sim);

MATCH (t:Tourist {id:'T-WANG-GRP'}), (exc {id:'EXC-TIA-ARR'})
MERGE (t)-[:EXCHANGES_AT {from_currency:'CNY', amount_usd:1500, date:'2026-03-10'}]->(exc);

// Books with Chinese-speaking agency
MATCH (t:Tourist {id:'T-WANG-GRP'}), (ta {id:'TA-INT'})
MERGE (t)-[:BOOKS_WITH {service:'10-day Nepal package tour', cost_usd:12000, date:'2026-02-01'}]->(ta);

// Translation service
MATCH (t:Tourist {id:'T-WANG-GRP'}), (ts:TranslationService {id:'TRN-KTM1'})
MERGE (t)-[:USES_SERVICE {service:'Mandarin interpreter for entire trip', cost_usd:600}]->(ts);

// Stay
UNWIND [
  {hid:'H-EVR',  nights:3, date_in:'2026-03-10', cost:150},
  {hid:'H-MGH',  nights:2, date_in:'2026-03-13', cost:120},
  {hid:'H-TPC',  nights:2, date_in:'2026-03-15', cost:140},
  {hid:'H-RAD',  nights:2, date_in:'2026-03-17', cost:160}
] AS s
MATCH (t:Tourist {id:'T-WANG-GRP'}), (h {id:s.hid})
MERGE (t)-[:STAYS_AT {date_in:s.date_in, nights:s.nights, cost_per_night_usd:s.cost}]->(h);

// Everest Helicopter Tour
MATCH (t:Tourist {id:'T-WANG-GRP'}), (hel {id:'HEL-SIM'})
MERGE (t)-[:FLIES_WITH {route:'Kathmandu→EBC→Kathmandu helicopter scenic', date:'2026-03-12',
      cost_per_person_usd:300, edge_case:'1 member experienced nausea at altitude — returned early'}]->(hel);

// Activities
MATCH (t:Tourist {id:'T-WANG-GRP'}), (act:Activity {id:'ACT-CHT-SAF'})
MERGE (t)-[:PARTICIPATES_IN {date:'2026-03-14'}]->(act);

MATCH (t:Tourist {id:'T-WANG-GRP'}), (act:Activity {id:'ACT-BOAT-PHE'})
MERGE (t)-[:PARTICIPATES_IN {date:'2026-03-16'}]->(act);

MATCH (t:Tourist {id:'T-WANG-GRP'}), (act:Activity {id:'ACT-HER-VAL'})
MERGE (t)-[:PARTICIPATES_IN {date:'2026-03-11'}]->(act);

// POIs
UNWIND ['POI-KDS','POI-BOUD','POI-SWYM','POI-PASH','POI-PHEW'] AS pid
MATCH (t:Tourist {id:'T-WANG-GRP'}), (poi:POI {id:pid})
MERGE (t)-[:VISITS]->(poi);

// Casino visit
MATCH (t:Tourist {id:'T-WANG-GRP'}), (cas {id:'CAS-ROY'})
MERGE (t)-[:VISITS {date:'2026-03-18', note:'Evening casino visit. Passport required for entry'}]->(cas);

// Shopping
MATCH (t:Tourist {id:'T-WANG-GRP'}), (sz:ShoppingZone {id:'SHZ-THAM'})
MERGE (t)-[:SHOPS_AT {date:'2026-03-11', purchases:'Pashmina shawls, singing bowls, thangka',
      spent_usd:800}]->(sz);

// Dining
MATCH (t:Tourist {id:'T-WANG-GRP'}), (r {id:'R-THAM-MMO'})
MERGE (t)-[:DINES_AT {date:'2026-03-11', meal:'Momo tasting'}]->(r);

// Internal flights
MATCH (t:Tourist {id:'T-WANG-GRP'}), (al {id:'AL-BU'})
MERGE (t)-[:FLIES_WITH {route:'Kathmandu→Bharatpur', date:'2026-03-13', cost_usd:100}]->(al);

MATCH (t:Tourist {id:'T-WANG-GRP'}), (al {id:'AL-YT'})
MERGE (t)-[:FLIES_WITH {route:'Pokhara→Kathmandu', date:'2026-03-17', cost_usd:120}]->(al);

MATCH (t:Tourist {id:'T-WANG-GRP'}), (a:POI {id:'AIR-TIA'})
MERGE (t)-[:DEPARTS_FROM {flight:'3U-8720 Kathmandu→Chengdu', date:'2026-03-19'}]->(a);


// ================================================================
//  JOURNEY 5: JAMES WALKER — UK volunteer teacher
//  Route: Kathmandu → Pokhara (90-day stay, weekday teaching + weekend treks)
// ================================================================

MERGE (t:Tourist {id:'T-JAMES'})
SET t.name='James Walker', t.nationality='British', t.age=24,
    t.travel_style='Volunteer / Long-stay',
    t.budget_per_day_usd=20, t.trip_days=90,
    t.notes='Gap year volunteer teaching English in Pokhara school. Weekend treks.';

MATCH (t:Tourist {id:'T-JAMES'}), (v:Visa {id:'V-T90'})
MERGE (t)-[:HOLDS {obtained_at:'London Embassy', date:'2026-01-10'}]->(v);

MATCH (t:Tourist {id:'T-JAMES'}), (ins:InsuranceProvider {id:'INS-WN'})
MERGE (t)-[:INSURED_BY {policy:'POL-JAMES-WN-2026', coverage:'Long-stay + trekking',
      cost_usd:350}]->(ins);

MATCH (t:Tourist {id:'T-JAMES'}), (a:POI {id:'AIR-TIA'})
MERGE (t)-[:ARRIVES_AT {flight:'QR-652 London→Doha→Kathmandu', date:'2026-02-01'}]->(a);

MATCH (t:Tourist {id:'T-JAMES'}), (sim {id:'SIM-NCE'})
MERGE (t)-[:PURCHASES {item:'Ncell unlimited monthly plan', cost_npr:1000, date:'2026-02-01'}]->(sim);

// Financial — digital nomad setup
MATCH (t:Tourist {id:'T-JAMES'}), (atm {id:'ATM-SBL-LKS'})
MERGE (t)-[:WITHDRAWS_FROM {amount_npr:30000, date:'2026-02-03', note:'Monthly ATM routine'}]->(atm);

MATCH (t:Tourist {id:'T-JAMES'}), (wal {id:'WAL-ESW'})
MERGE (t)-[:USES {setup_date:'2026-02-02', note:'Esewa for local payments'}]->(wal);

// Stay — long-term homestay in Pokhara
MATCH (t:Tourist {id:'T-JAMES'}), (hms {id:'HMS-LWN'})
MERGE (t)-[:STAYS_AT {date_in:'2026-02-02', nights:88, cost_per_night_usd:8,
      note:'Long-term homestay near school'}]->(hms);

// Volunteer organization
MATCH (t:Tourist {id:'T-JAMES'}), (vol {id:'VOL-TFN'})
MERGE (t)-[:VOLUNTEERS_WITH {role:'English teacher', school:'Pokhara Public School',
      hours_per_week:20}]->(vol);

// Coworking — lesson prep on weekends
MATCH (t:Tourist {id:'T-JAMES'}), (cw:CoworkingSpace {id:'CWK-PKR1'})
MERGE (t)-[:USES_SERVICE {frequency:'Weekly', note:'Saturday lesson planning + video calls home'}]->(cw);

// Weekend trek activities
MATCH (t:Tourist {id:'T-JAMES'}), (p:Permit {id:'PMT-TIMS'})
MERGE (t)-[:HOLDS {obtained_at:'Pokhara tourist center', date:'2026-03-05'}]->(p);

MATCH (t:Tourist {id:'T-JAMES'}), (p:Permit {id:'PMT-ACAP'})
MERGE (t)-[:HOLDS {obtained_at:'Pokhara tourist center', date:'2026-03-05'}]->(p);

MATCH (t:Tourist {id:'T-JAMES'}), (act:Activity {id:'ACT-POON'})
MERGE (t)-[:PARTICIPATES_IN {start_date:'2026-03-06', end_date:'2026-03-10',
      note:'Poon Hill trek during school break'}]->(act);

MATCH (t:Tourist {id:'T-JAMES'}), (act:Activity {id:'ACT-PARA'})
MERGE (t)-[:PARTICIPATES_IN {date:'2026-03-15', note:'Paragliding from Sarangkot — bucket list'}]->(act);

MATCH (t:Tourist {id:'T-JAMES'}), (act:Activity {id:'ACT-YOG-POK'})
MERGE (t)-[:PARTICIPATES_IN {note:'Weekly yoga class at lakeside', frequency:'2x/week'}]->(act);

// Dining
MATCH (t:Tourist {id:'T-JAMES'}), (r {id:'R-LKS-FISH'})
MERGE (t)-[:DINES_AT {frequency:'Weekly', note:'Friday evening treat'}]->(r);

// Edge case: visa extension needed
MATCH (t:Tourist {id:'T-JAMES'}), (vx {id:'VX-EXT30'})
MERGE (t)-[:APPLIES_FOR {date:'2026-04-20', reason:'Extend to finish volunteer term',
      cost_usd:50, edge_case:'90-day visa allows up to 150 days total per calendar year'}]->(vx);

// Laundry
MATCH (t:Tourist {id:'T-JAMES'}), (ls:LaundryService {id:'LND-LKS1'})
MERGE (t)-[:USES_SERVICE {frequency:'Weekly', cost_npr:200}]->(ls);

MATCH (t:Tourist {id:'T-JAMES'}), (a:POI {id:'AIR-TIA'})
MERGE (t)-[:DEPARTS_FROM {flight:'QR-653 Kathmandu→London', date:'2026-05-01'}]->(a);


// ================================================================
//  JOURNEY 6: LUCAS & CAMILA — Brazilian honeymoon couple
//  Route: Kathmandu → Nagarkot → Pokhara → Chitwan (14 days)
// ================================================================

MERGE (t:Tourist {id:'T-BRAZIL'})
SET t.name='Lucas & Camila Ferreira', t.nationality='Brazilian', t.age=30,
    t.group_size=2, t.travel_style='Honeymoon / Romance',
    t.budget_per_day_usd=250, t.trip_days=14,
    t.notes='Honeymoon couple. Photography enthusiasts. Want romantic sunrises and luxury.';

MATCH (t:Tourist {id:'T-BRAZIL'}), (v:Visa {id:'V-T15'})
MERGE (t)-[:HOLDS {obtained_at:'Tribhuvan Airport', date:'2026-12-20'}]->(v);

MATCH (t:Tourist {id:'T-BRAZIL'}), (ins:InsuranceProvider {id:'INS-AXA'})
MERGE (t)-[:INSURED_BY {policy:'POL-BRAZIL-AXA-2026', coverage:'Travel + medical',
      cost_usd:200}]->(ins);

MATCH (t:Tourist {id:'T-BRAZIL'}), (a:POI {id:'AIR-TIA'})
MERGE (t)-[:ARRIVES_AT {flight:'QR-652 São Paulo→Doha→Kathmandu', date:'2026-12-20'}]->(a);

MATCH (t:Tourist {id:'T-BRAZIL'}), (sim {id:'SIM-NCE'})
MERGE (t)-[:PURCHASES {item:'Ncell SIM', cost_npr:1500, date:'2026-12-20'}]->(sim);

MATCH (t:Tourist {id:'T-BRAZIL'}), (exc {id:'EXC-TIA-ARR'})
MERGE (t)-[:EXCHANGES_AT {from_currency:'USD', amount_usd:1000, date:'2026-12-20'}]->(exc);

// Stay — romantic hotels
UNWIND [
  {hid:'H-DWK',  nights:2, date_in:'2026-12-20', cost:280, note:'Heritage honeymoon suite'},
  {hid:'H-HMH',  nights:2, date_in:'2026-12-22', cost:150, note:'Mountain view room Nagarkot'},
  {hid:'H-FSH',  nights:4, date_in:'2026-12-24', cost:300, note:'Lakeside resort — Christmas in Pokhara'},
  {hid:'H-TGR',  nights:3, date_in:'2026-12-28', cost:250, note:'Jungle lodge Chitwan'},
  {hid:'H-SOA',  nights:2, date_in:'2026-12-31', cost:250, note:'New Year celebration in KTM'}
] AS s
MATCH (t:Tourist {id:'T-BRAZIL'}), (h {id:s.hid})
MERGE (t)-[:STAYS_AT {date_in:s.date_in, nights:s.nights, cost_per_night_usd:s.cost,
      note:s.note}]->(h);

// Spa experiences
MATCH (t:Tourist {id:'T-BRAZIL'}), (sp:SpaWellness {id:'SPA-DWR'})
MERGE (t)-[:USES_SERVICE {date:'2026-12-21', service:'Couples Pancha Kosha Himalayan Retreat'}]->(sp);

MATCH (t:Tourist {id:'T-BRAZIL'}), (sp:SpaWellness {id:'SPA-NAG'})
MERGE (t)-[:USES_SERVICE {date:'2026-12-23', service:'Sunrise massage with mountain views'}]->(sp);

// Photography
MATCH (t:Tourist {id:'T-BRAZIL'}), (phs:PhotographyService {id:'PHS-HER'})
MERGE (t)-[:USES_SERVICE {date:'2026-12-21', service:'Honeymoon photo shoot — KTM Durbar Square'}]->(phs);

MATCH (t:Tourist {id:'T-BRAZIL'}), (phs:PhotographyService {id:'PHS-DRN1'})
MERGE (t)-[:USES_SERVICE {date:'2026-12-25', service:'Drone photo shoot over Phewa Lake'}]->(phs);

// Activities
MATCH (t:Tourist {id:'T-BRAZIL'}), (act:Activity {id:'ACT-BOAT-PHE'})
MERGE (t)-[:PARTICIPATES_IN {date:'2026-12-25', note:'Romantic boat ride — Christmas Day'}]->(act);

MATCH (t:Tourist {id:'T-BRAZIL'}), (act:Activity {id:'ACT-PARA'})
MERGE (t)-[:PARTICIPATES_IN {date:'2026-12-26', note:'Tandem paragliding — honeymoon adventure'}]->(act);

MATCH (t:Tourist {id:'T-BRAZIL'}), (act:Activity {id:'ACT-CHT-SAF'})
MERGE (t)-[:PARTICIPATES_IN {date:'2026-12-29'}]->(act);

MATCH (t:Tourist {id:'T-BRAZIL'}), (act:Activity {id:'ACT-HER-VAL'})
MERGE (t)-[:PARTICIPATES_IN {date:'2026-12-20'}]->(act);

// POIs
UNWIND ['POI-KDS','POI-BOUD','POI-PHEW','POI-SARK','POI-PASH'] AS pid
MATCH (t:Tourist {id:'T-BRAZIL'}), (poi:POI {id:pid})
MERGE (t)-[:VISITS]->(poi);

// Dining
MATCH (t:Tourist {id:'T-BRAZIL'}), (r {id:'R-KGN'})
MERGE (t)-[:DINES_AT {date:'2026-12-31', meal:'New Year Eve dinner'}]->(r);

// Shopping
MATCH (t:Tourist {id:'T-BRAZIL'}), (sz:ShoppingZone {id:'SHZ-BOUD'})
MERGE (t)-[:SHOPS_AT {date:'2026-12-21', purchases:'Wedding anniversary singing bowl', spent_usd:120}]->(sz);

// Edge case: Fog delays Pokhara→Chitwan flight — took bus instead
MATCH (t:Tourist {id:'T-BRAZIL'}), (bus {id:'BUS-GOL'})
MERGE (t)-[:RIDES {route:'Pokhara→Chitwan by bus (fog cancelled flight)', date:'2026-12-28',
      cost_npr:1200, hours:5, edge_case:'Flight cancelled due to winter fog — rebooked to tourist bus'}]->(bus);

MATCH (t:Tourist {id:'T-BRAZIL'}), (a:POI {id:'AIR-TIA'})
MERGE (t)-[:DEPARTS_FROM {flight:'QR-653 Kathmandu→São Paulo', date:'2026-01-02'}]->(a);


// ================================================================
//  JOURNEY 7: DR. ANNA SCHMIDT — German academic, Upper Mustang research
//  Route: Kathmandu → Pokhara → Jomsom → Lo Manthang (24 days)
// ================================================================

MERGE (t:Tourist {id:'T-ANNA'})
SET t.name='Dr. Anna Schmidt', t.nationality='German', t.age=42,
    t.travel_style='Research Academic',
    t.budget_per_day_usd=80, t.trip_days=24,
    t.notes='Cultural anthropologist studying cave monasteries of Upper Mustang. University of Heidelberg.';

MATCH (t:Tourist {id:'T-ANNA'}), (v:Visa {id:'V-T30'})
MERGE (t)-[:HOLDS {obtained_at:'Nepal Embassy Berlin', date:'2026-09-20'}]->(v);

// Restricted Area Permit — Upper Mustang ($500, min 2 people, guide required)
MATCH (t:Tourist {id:'T-ANNA'}), (p:Permit {id:'PMT-RAP-UM'})
MERGE (t)-[:HOLDS {obtained_at:'Dept. of Immigration KTM', date:'2026-10-02',
      cost_usd:500, validity_days:10, note:'Accompanied by local research assistant as 2nd person'}]->(p);

MATCH (t:Tourist {id:'T-ANNA'}), (p:Permit {id:'PMT-TIMS'})
MERGE (t)-[:HOLDS {date:'2026-10-02'}]->(p);

MATCH (t:Tourist {id:'T-ANNA'}), (p:Permit {id:'PMT-ACAP'})
MERGE (t)-[:HOLDS {date:'2026-10-02'}]->(p);

// Special research permit
MATCH (t:Tourist {id:'T-ANNA'}), (auth {id:'AUTH-DOT'})
MERGE (t)-[:APPLIES_FOR {type:'Research permit', date:'2026-08-15',
      note:'University letter required for archaeological documentation'}]->(auth);

MATCH (t:Tourist {id:'T-ANNA'}), (ins:InsuranceProvider {id:'INS-ALZ'})
MERGE (t)-[:INSURED_BY {policy:'POL-ANNA-ALZ-2026', coverage:'High altitude + helicopter rescue',
      cost_usd:250}]->(ins);

MATCH (t:Tourist {id:'T-ANNA'}), (a:POI {id:'AIR-TIA'})
MERGE (t)-[:ARRIVES_AT {flight:'TK-726 Frankfurt→Istanbul→Kathmandu', date:'2026-10-01'}]->(a);

MATCH (t:Tourist {id:'T-ANNA'}), (sim {id:'SIM-NTC'})
MERGE (t)-[:PURCHASES {item:'NTC SIM — coverage in Mustang', cost_npr:1000}]->(sim);

MATCH (t:Tourist {id:'T-ANNA'}), (atm {id:'ATM-NAB-THA'})
MERGE (t)-[:WITHDRAWS_FROM {amount_npr:100000, note:'Must carry all cash — no ATMs in Mustang'}]->(atm);

// Hires mandatory guide + porter
MATCH (t:Tourist {id:'T-ANNA'}), (ta {id:'TA-TREK'})
MERGE (t)-[:BOOKS_WITH {service:'Upper Mustang research trek', cost_usd:1800}]->(ta);

MATCH (t:Tourist {id:'T-ANNA'}), (g {id:'GUI-PEM'})
MERGE (t)-[:HIRES {role:'Guide (mandatory for restricted area)', days:14}]->(g);

// Stay
UNWIND [
  {hid:'H-FFB',   nights:2, date_in:'2026-10-01'},
  {hid:'H-BAR',   nights:1, date_in:'2026-10-03'},
  {hid:'H-JOM',   nights:1, date_in:'2026-10-05'},
  {hid:'LDG-LMT', nights:5, date_in:'2026-10-07', note:'Lo Manthang — base for cave monastery research'},
  {hid:'LDG-TSA', nights:2, date_in:'2026-10-12'},
  {hid:'LDG-GHM', nights:2, date_in:'2026-10-14'},
  {hid:'H-JOM',   nights:1, date_in:'2026-10-17'},
  {hid:'H-TPC',   nights:3, date_in:'2026-10-19'}
] AS s
MATCH (t:Tourist {id:'T-ANNA'}), (h {id:s.hid})
MERGE (t)-[:STAYS_AT {date_in:s.date_in, nights:s.nights, note:s.note}]->(h);

// Activity
MATCH (t:Tourist {id:'T-ANNA'}), (act:Activity {id:'ACT-UMS'})
MERGE (t)-[:PARTICIPATES_IN {start_date:'2026-10-05', end_date:'2026-10-17',
      note:'Research expedition — documented 12 cave monasteries. Photography permit obtained.'}]->(act);

// POIs
MATCH (t:Tourist {id:'T-ANNA'}), (poi:POI {id:'POI-MUKT'})
MERGE (t)-[:VISITS {date:'2026-10-06'}]->(poi);

// Edge case: Jomsom flight cancelled (weather) — walked 2 extra days
MATCH (t:Tourist {id:'T-ANNA'}), (al {id:'AL-TR'})
MERGE (t)-[:FLIES_WITH {route:'Pokhara→Jomsom', date:'2026-10-04',
      edge_case:'Flight cancelled 2 consecutive days due to wind. Walked Tatopani→Jomsom (2 days extra)'}]->(al);

// Post-research — coworking for data processing
MATCH (t:Tourist {id:'T-ANNA'}), (cw:CoworkingSpace {id:'CWK-PKR1'})
MERGE (t)-[:USES_SERVICE {date:'2026-10-19', days:3, note:'Processing research photos and notes'}]->(cw);

MATCH (t:Tourist {id:'T-ANNA'}), (a:POI {id:'AIR-TIA'})
MERGE (t)-[:DEPARTS_FROM {flight:'TK-727 Kathmandu→Frankfurt', date:'2026-10-24'}]->(a);


// ================================================================
//  JOURNEY 8: TAKESHI YAMAMOTO — Japanese ultra-marathon runner, Everest Marathon
//  Route: Kathmandu → Lukla → EBC → Everest Marathon → Kathmandu (22 days)
// ================================================================

MERGE (t:Tourist {id:'T-TAKESHI'})
SET t.name='Takeshi Yamamoto', t.nationality='Japanese', t.age=35,
    t.travel_style='Adventure / Sport',
    t.budget_per_day_usd=100, t.trip_days=22,
    t.notes='Ultra-marathon runner. Training for Everest Marathon (highest marathon in world, 5364m start).';

MATCH (t:Tourist {id:'T-TAKESHI'}), (v:Visa {id:'V-T30'})
MERGE (t)-[:HOLDS {date:'2026-05-15'}]->(v);

// Permits for EBC + marathon
MATCH (t:Tourist {id:'T-TAKESHI'}), (p:Permit {id:'PMT-TIMS'})
MERGE (t)-[:HOLDS {date:'2026-05-16'}]->(p);

MATCH (t:Tourist {id:'T-TAKESHI'}), (p:Permit {id:'PMT-SNP'})
MERGE (t)-[:HOLDS {date:'2026-05-16'}]->(p);

MATCH (t:Tourist {id:'T-TAKESHI'}), (p:Permit {id:'PMT-KPL'})
MERGE (t)-[:HOLDS {date:'2026-05-16'}]->(p);

MATCH (t:Tourist {id:'T-TAKESHI'}), (p:Permit {id:'PMT-SEVT'})
MERGE (t)-[:HOLDS {date:'2026-05-16', note:'Special event permit for Everest Marathon'}]->(p);

MATCH (t:Tourist {id:'T-TAKESHI'}), (ins:InsuranceProvider {id:'INS-HIK'})
MERGE (t)-[:INSURED_BY {policy:'POL-TAKESHI-HIK-2026', coverage:'High altitude + helicopter rescue + sports',
      coverage_altitude_m:6000, cost_usd:400}]->(ins);

MATCH (t:Tourist {id:'T-TAKESHI'}), (a:POI {id:'AIR-TIA'})
MERGE (t)-[:ARRIVES_AT {flight:'Direct NRT→KTM', date:'2026-05-15'}]->(a);

MATCH (t:Tourist {id:'T-TAKESHI'}), (sim {id:'SIM-NCE'})
MERGE (t)-[:PURCHASES {item:'Ncell SIM', cost_npr:1500}]->(sim);

MATCH (t:Tourist {id:'T-TAKESHI'}), (atm {id:'ATM-GBL-THA'})
MERGE (t)-[:WITHDRAWS_FROM {amount_npr:80000, note:'Cash for entire EBC stay'}]->(atm);

// Guide + porter
MATCH (t:Tourist {id:'T-TAKESHI'}), (ta {id:'TA-HG'})
MERGE (t)-[:BOOKS_WITH {service:'EBC trek + Everest Marathon support', cost_usd:2500}]->(ta);

MATCH (t:Tourist {id:'T-TAKESHI'}), (g {id:'GUI-PEM'})
MERGE (t)-[:HIRES {role:'Guide', days:18}]->(g);

MATCH (t:Tourist {id:'T-TAKESHI'}), (por {id:'POR-TEN'})
MERGE (t)-[:HIRES {role:'Porter — carries marathon gear + supplies', days:18}]->(por);

// Fly to Lukla
MATCH (t:Tourist {id:'T-TAKESHI'}), (al {id:'AL-TR'})
MERGE (t)-[:FLIES_WITH {route:'Kathmandu→Lukla', date:'2026-05-17', cost_usd:180}]->(al);

// Stay — EBC route lodges (acclimatization schedule for marathon)
UNWIND [
  {hid:'H-KGH',   nights:1, date_in:'2026-05-16'},
  {hid:'LDG-LUK', nights:1, date_in:'2026-05-17'},
  {hid:'LDG-PHK', nights:1, date_in:'2026-05-18'},
  {hid:'LDG-NMC', nights:3, date_in:'2026-05-19', note:'Acclimatization days — training runs at 3440m'},
  {hid:'LDG-TNG', nights:1, date_in:'2026-05-22'},
  {hid:'LDG-DNG2',nights:2, date_in:'2026-05-23', note:'Acclimatization at 4360m'},
  {hid:'LDG-LOB', nights:2, date_in:'2026-05-25'},
  {hid:'LDG-GRS', nights:3, date_in:'2026-05-27', note:'Pre-race base at Gorak Shep'}
] AS s
MATCH (t:Tourist {id:'T-TAKESHI'}), (h {id:s.hid})
MERGE (t)-[:STAYS_AT {date_in:s.date_in, nights:s.nights, note:s.note}]->(h);

// Marathon activity
MATCH (t:Tourist {id:'T-TAKESHI'}), (act:Activity {id:'ACT-ULTR'})
MERGE (t)-[:PARTICIPATES_IN {date:'2026-05-29',
      note:'Everest Marathon — 42.195km from Gorak Shep (5364m) to Namche (3440m). Finished 8h 42m.',
      edge_case:'Mild HAPE symptoms night before — race doctor cleared to run with monitoring'}]->(act);

// POIs
UNWIND ['POI-EBC','POI-KALA','POI-TNGB','POI-GOKY'] AS pid
MATCH (t:Tourist {id:'T-TAKESHI'}), (poi:POI {id:pid})
MERGE (t)-[:VISITS]->(poi);

// Edge case: HAPE scare — visited HRA
MATCH (t:Tourist {id:'T-TAKESHI'}), (hra {id:'HRA-PHE'})
MERGE (t)-[:VISITS_HOSPITAL {date:'2026-05-28',
      reason:'Pre-race checkup after mild HAPE symptoms — chest tightness at 5300m',
      outcome:'Oxygen administered, cleared to race with caution',
      edge_case:'HRA doctor monitored throughout race'}]->(hra);

// Post-race spa
MATCH (t:Tourist {id:'T-TAKESHI'}), (sp:SpaWellness {id:'SPA-THA1'})
MERGE (t)-[:USES_SERVICE {date:'2026-06-02', service:'Full body sports massage post-marathon'}]->(sp);

// Laundry — everything stinks after 2 weeks trekking
MATCH (t:Tourist {id:'T-TAKESHI'}), (ls:LaundryService {id:'LND-THA1'})
MERGE (t)-[:USES_SERVICE {date:'2026-06-02', kg:8, cost_npr:1200}]->(ls);

MATCH (t:Tourist {id:'T-TAKESHI'}), (a:POI {id:'AIR-TIA'})
MERGE (t)-[:DEPARTS_FROM {flight:'Direct KTM→NRT', date:'2026-06-05'}]->(a);


// ================================================================
//  JOURNEY 9: PHRA SOMSAK — Thai Buddhist monk, monastery circuit
//  Route: Kathmandu → Boudhanath → Lumbini → Pharping → Namo Buddha (15 days)
// ================================================================

MERGE (t:Tourist {id:'T-SOMSAK'})
SET t.name='Phra Somsak Boonyasit', t.nationality='Thai', t.age=55,
    t.travel_style='Spiritual / Monastery Circuit',
    t.budget_per_day_usd=25, t.trip_days=15,
    t.notes='Thai Buddhist monk on pilgrimage. Strict vegetarian. Stays in monasteries where possible. Speaks Thai, Pali, basic English.';

MATCH (t:Tourist {id:'T-SOMSAK'}), (v:Visa {id:'V-T15'})
MERGE (t)-[:HOLDS {obtained_at:'Tribhuvan Airport', date:'2026-11-10'}]->(v);

MATCH (t:Tourist {id:'T-SOMSAK'}), (ins:InsuranceProvider {id:'INS-GLO'})
MERGE (t)-[:INSURED_BY {policy:'POL-SOMSAK-GLO-2026', cost_usd:60}]->(ins);

MATCH (t:Tourist {id:'T-SOMSAK'}), (a:POI {id:'AIR-TIA'})
MERGE (t)-[:ARRIVES_AT {flight:'TG-319 Bangkok→Kathmandu', date:'2026-11-10'}]->(a);

MATCH (t:Tourist {id:'T-SOMSAK'}), (sim {id:'SIM-NTC'})
MERGE (t)-[:PURCHASES {item:'NTC SIM basic', cost_npr:300}]->(sim);

MATCH (t:Tourist {id:'T-SOMSAK'}), (exc {id:'EXC-TIA-ARR'})
MERGE (t)-[:EXCHANGES_AT {from_currency:'THB', amount_usd:400}]->(exc);

// Stay — monasteries + simple guesthouses
UNWIND [
  {hid:'H-AMB',  nights:1, date_in:'2026-11-10', note:'Arrival night near Boudhanath'},
  {hid:'H-LBP',  nights:3, date_in:'2026-11-14', note:'Near Lumbini monasteries'},
  {hid:'H-FFB',  nights:2, date_in:'2026-11-20', note:'Thamel — before departure'}
] AS s
MATCH (t:Tourist {id:'T-SOMSAK'}), (h {id:s.hid})
MERGE (t)-[:STAYS_AT {date_in:s.date_in, nights:s.nights, note:s.note}]->(h);

// Spiritual activities
MATCH (t:Tourist {id:'T-SOMSAK'}), (act:Activity {id:'ACT-NAMO'})
MERGE (t)-[:PARTICIPATES_IN {date:'2026-11-18',
      note:'Namo Buddha — meditation at site where Buddha offered his body to a starving tigress'}]->(act);

MATCH (t:Tourist {id:'T-SOMSAK'}), (act:Activity {id:'ACT-LBCR'})
MERGE (t)-[:PARTICIPATES_IN {date:'2026-11-15',
      note:'Full day at Lumbini — walking meditation through monastery zone'}]->(act);

MATCH (t:Tourist {id:'T-SOMSAK'}), (act:Activity {id:'ACT-MED-KOP'})
MERGE (t)-[:PARTICIPATES_IN {date:'2026-11-12',
      note:'Kopan Monastery meditation retreat — 3 days'}]->(act);

MATCH (t:Tourist {id:'T-SOMSAK'}), (act:Activity {id:'ACT-SING'})
MERGE (t)-[:PARTICIPATES_IN {date:'2026-11-19',
      note:'Singing bowl meditation session'}]->(act);

// POIs — all Buddhist sites
UNWIND ['POI-BOUD','POI-SWYM','POI-MAYA','POI-ASOK','POI-WPP'] AS pid
MATCH (t:Tourist {id:'T-SOMSAK'}), (poi:POI {id:pid})
MERGE (t)-[:VISITS]->(poi);

// Shopping — Buddhist artifacts
MATCH (t:Tourist {id:'T-SOMSAK'}), (sz:ShoppingZone {id:'SHZ-BOUD'})
MERGE (t)-[:SHOPS_AT {purchases:'Prayer beads, incense, Buddhist texts in Pali', spent_usd:50}]->(sz);

// Dining — monastery food + vegetarian restaurants
MATCH (t:Tourist {id:'T-SOMSAK'}), (r {id:'R-BHO'})
MERGE (t)-[:DINES_AT {note:'Vegetarian meals only — eats before noon per monastic rules'}]->(r);

// Transport
MATCH (t:Tourist {id:'T-SOMSAK'}), (bus {id:'BUS-SAJ'})
MERGE (t)-[:RIDES {route:'Kathmandu→Lumbini by tourist bus', date:'2026-11-13', cost_npr:1200}]->(bus);

MATCH (t:Tourist {id:'T-SOMSAK'}), (bus {id:'BUS-GOL'})
MERGE (t)-[:RIDES {route:'Lumbini→Kathmandu return', date:'2026-11-17', cost_npr:1200}]->(bus);

// Spa — Lumbini meditation wellness
MATCH (t:Tourist {id:'T-SOMSAK'}), (sp:SpaWellness {id:'SPA-LUM'})
MERGE (t)-[:USES_SERVICE {date:'2026-11-16', service:'Vipassana meditation session'}]->(sp);

// Edge case: Language barrier at Lumbini hospital
MATCH (t:Tourist {id:'T-SOMSAK'}), (ts:TranslationService {id:'TRN-KTM1'})
MERGE (t)-[:USES_SERVICE {date:'2026-11-15',
      reason:'Phone translation Thai→Nepali for stomach illness at Lumbini clinic',
      edge_case:'Thai language not commonly available — used phone translation relay'}]->(ts);

MATCH (t:Tourist {id:'T-SOMSAK'}), (a:POI {id:'AIR-TIA'})
MERGE (t)-[:DEPARTS_FROM {flight:'TG-320 Kathmandu→Bangkok', date:'2026-11-25'}]->(a);


// ================================================================
//  JOURNEY 10: JACK MORRISON — Australian adventure photographer
//  Route: Kathmandu → Mardi Himal → Tilicho Lake → Pokhara (20 days)
// ================================================================

MERGE (t:Tourist {id:'T-JACK'})
SET t.name='Jack Morrison', t.nationality='Australian', t.age=33,
    t.travel_style='Adventure Photography',
    t.budget_per_day_usd=60, t.trip_days=20,
    t.notes='Professional adventure photographer. Carries 15kg camera gear. Drone license. Publishing photo book on Nepal.';

MATCH (t:Tourist {id:'T-JACK'}), (v:Visa {id:'V-T30'})
MERGE (t)-[:HOLDS {obtained_at:'Tribhuvan Airport', date:'2026-10-10'}]->(v);

// Permits — trek + drone
MATCH (t:Tourist {id:'T-JACK'}), (p:Permit {id:'PMT-TIMS'})
MERGE (t)-[:HOLDS {date:'2026-10-11'}]->(p);

MATCH (t:Tourist {id:'T-JACK'}), (p:Permit {id:'PMT-ACAP'})
MERGE (t)-[:HOLDS {date:'2026-10-11'}]->(p);

MATCH (t:Tourist {id:'T-JACK'}), (p:Permit {id:'PMT-DRN'})
MERGE (t)-[:HOLDS {date:'2026-10-11', cost_usd:200,
      note:'Drone photography permit from CAAN — required for commercial drone use in Nepal'}]->(p);

MATCH (t:Tourist {id:'T-JACK'}), (p:Permit {id:'PMT-PHOT'})
MERGE (t)-[:HOLDS {date:'2026-10-11', note:'Commercial photography permit for national parks'}]->(p);

MATCH (t:Tourist {id:'T-JACK'}), (ins:InsuranceProvider {id:'INS-WN'})
MERGE (t)-[:INSURED_BY {policy:'POL-JACK-WN-2026',
      coverage:'High altitude trek + helicopter rescue + equipment insurance',
      equipment_value_usd:12000, cost_usd:450}]->(ins);

MATCH (t:Tourist {id:'T-JACK'}), (a:POI {id:'AIR-TIA'})
MERGE (t)-[:ARRIVES_AT {flight:'QR-652 Sydney→Doha→Kathmandu', date:'2026-10-10'}]->(a);

MATCH (t:Tourist {id:'T-JACK'}), (sim {id:'SIM-NCE'})
MERGE (t)-[:PURCHASES {item:'Ncell data SIM', cost_npr:2000}]->(sim);

MATCH (t:Tourist {id:'T-JACK'}), (atm {id:'ATM-NAB-THA'})
MERGE (t)-[:WITHDRAWS_FROM {amount_npr:60000}]->(atm);

MATCH (t:Tourist {id:'T-JACK'}), (exc {id:'EXC-CNT-THA'})
MERGE (t)-[:EXCHANGES_AT {from_currency:'AUD', amount_usd:500}]->(exc);

// Guide + porter (extra porter for camera gear)
MATCH (t:Tourist {id:'T-JACK'}), (ta {id:'TA-TREK'})
MERGE (t)-[:BOOKS_WITH {service:'Mardi Himal + Tilicho Lake photography trek', cost_usd:1200}]->(ta);

MATCH (t:Tourist {id:'T-JACK'}), (g {id:'GUI-ANG'})
MERGE (t)-[:HIRES {role:'Trekking guide', days:14}]->(g);

MATCH (t:Tourist {id:'T-JACK'}), (por {id:'POR-DAW'})
MERGE (t)-[:HIRES {role:'Porter — carries camera equipment (15kg)', days:14}]->(por);

// Stay
UNWIND [
  {hid:'H-FFB',   nights:2, date_in:'2026-10-10'},
  {hid:'LDG-NYP', nights:1, date_in:'2026-10-13'},
  {hid:'LDG-CHM', nights:1, date_in:'2026-10-14'},
  {hid:'LDG-MBC', nights:2, date_in:'2026-10-15', note:'Mardi Himal — sunrise/sunset shoots'},
  {hid:'LDG-TAL', nights:1, date_in:'2026-10-18'},
  {hid:'LDG-CHA', nights:1, date_in:'2026-10-19'},
  {hid:'LDG-MAN2',nights:2, date_in:'2026-10-20', note:'Acclimatization before Tilicho'},
  {hid:'H-PAV',   nights:3, date_in:'2026-10-24', note:'Post-trek editing in Pokhara'}
] AS s
MATCH (t:Tourist {id:'T-JACK'}), (h {id:s.hid})
MERGE (t)-[:STAYS_AT {date_in:s.date_in, nights:s.nights, note:s.note}]->(h);

// Activities — treks
MATCH (t:Tourist {id:'T-JACK'}), (act:Activity {id:'ACT-MARD'})
MERGE (t)-[:PARTICIPATES_IN {start_date:'2026-10-12', end_date:'2026-10-17',
      note:'Mardi Himal — golden hour shoots at 4500m, star trails photography'}]->(act);

MATCH (t:Tourist {id:'T-JACK'}), (act:Activity {id:'ACT-KHOP'})
MERGE (t)-[:PARTICIPATES_IN {start_date:'2026-10-18', end_date:'2026-10-23',
      note:'Tilicho Lake (4919m) — drone footage of highest lake in world',
      edge_case:'Drone battery died in cold at 4900m — only got 4 minutes of footage'}]->(act);

// POIs
UNWIND ['POI-ABC','POI-POON','POI-PHEW'] AS pid
MATCH (t:Tourist {id:'T-JACK'}), (poi:POI {id:pid})
MERGE (t)-[:VISITS]->(poi);

// Photography services — collaborates with local photographer
MATCH (t:Tourist {id:'T-JACK'}), (phs:PhotographyService {id:'PHS-TRK2'})
MERGE (t)-[:COLLABORATES_WITH {note:'Hired local photographer for assistant work + local knowledge'}]->(phs);

// Post-trek: coworking for photo editing + upload
MATCH (t:Tourist {id:'T-JACK'}), (cw:CoworkingSpace {id:'CWK-PKR1'})
MERGE (t)-[:USES_SERVICE {date:'2026-10-25', days:3,
      note:'Photo editing + uploading 200GB to cloud. Needed fast internet.'}]->(cw);

// Post-trek spa
MATCH (t:Tourist {id:'T-JACK'}), (sp:SpaWellness {id:'SPA-LKS1'})
MERGE (t)-[:USES_SERVICE {date:'2026-10-26', service:'Deep tissue massage'}]->(sp);

// Laundry
MATCH (t:Tourist {id:'T-JACK'}), (ls:LaundryService {id:'LND-LKS2'})
MERGE (t)-[:USES_SERVICE {date:'2026-10-25', kg:6, cost_npr:1200}]->(ls);

// Ship camera gear home to save weight
MATCH (t:Tourist {id:'T-JACK'}), (ps:PostalService {id:'POST-DHL'})
MERGE (t)-[:USES_SERVICE {date:'2026-10-28', service:'Ship backup camera body + lenses to Australia',
      cost_usd:220, weight_kg:8}]->(ps);

// Dining
MATCH (t:Tourist {id:'T-JACK'}), (r {id:'R-LKS-FISH'})
MERGE (t)-[:DINES_AT {date:'2026-10-26', meal:'Lake fish celebration dinner'}]->(r);

// Shopping
MATCH (t:Tourist {id:'T-JACK'}), (sz:ShoppingZone {id:'SHZ-LKS'})
MERGE (t)-[:SHOPS_AT {purchases:'Tibetan prayer flags for studio decoration', spent_usd:30}]->(sz);

// Edge case: Drone confiscated temporarily by local authority
MATCH (t:Tourist {id:'T-JACK'}), (auth {id:'AUTH-CAAN'})
MERGE (t)-[:ENCOUNTERS {date:'2026-10-21',
      issue:'Drone confiscated by park ranger at Manang — permit was for ACAP but ranger unfamiliar with drone permits',
      resolution:'Guide called CAAN Kathmandu, permit verified by phone, drone returned after 3 hours',
      edge_case:'Always carry printed permit AND digital copy'}]->(auth);

MATCH (t:Tourist {id:'T-JACK'}), (a:POI {id:'AIR-TIA'})
MERGE (t)-[:DEPARTS_FROM {flight:'QR-652 Kathmandu→Sydney', date:'2026-10-30'}]->(a);


// ================================================================
//  SUMMARY
// ================================================================
MATCH (t:Tourist) WHERE t.id STARTS WITH 'T-' AND t.id <> 'T-SARAH' AND t.id <> 'T-TANAKA'
  AND t.id <> 'T-SMITH-GRP' AND t.id <> 'T-LUKAS' AND t.id <> 'T-MARIA'
WITH count(t) AS new_tourists
MATCH (t:Tourist)
WITH new_tourists, count(t) AS total_tourists
MATCH ()-[r]->() WHERE type(r) IN ['HOLDS','STAYS_AT','PARTICIPATES_IN','VISITS',
  'DINES_AT','FLIES_WITH','RIDES','HIRES','BOOKS_WITH','INSURED_BY','ARRIVES_AT',
  'DEPARTS_FROM','PURCHASES','WITHDRAWS_FROM','EXCHANGES_AT','USES_SERVICE',
  'SHOPS_AT','VISITS_HOSPITAL','VISITS_PHARMACY','USES','APPLIES_FOR',
  'ENTERS_VIA','EXITS_VIA','VOLUNTEERS_WITH','COLLABORATES_WITH','ENCOUNTERS']
WITH new_tourists, total_tourists, count(r) AS journey_relationships
RETURN
  "19_expanded_journeys loaded" AS status,
  new_tourists AS new_tourist_nodes,
  total_tourists AS total_tourist_nodes,
  journey_relationships AS total_journey_edges;
