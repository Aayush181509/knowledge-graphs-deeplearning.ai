// =============================================================
// 04_relationships.cypher — Wire the catalog to geography & each other
// Resolves all tmp_* foreign-key properties created in 03 into edges.
// Idempotent.
// =============================================================

// -------------------- ACCOMMODATIONS → LOCATION --------------------
MATCH (n:Accommodation) WHERE n.tmp_area_id IS NOT NULL
MATCH (a:Area {id:n.tmp_area_id})
MERGE (n)-[:LOCATED_IN]->(a)
REMOVE n.tmp_area_id;

MATCH (n:Accommodation) WHERE n.tmp_city_id IS NOT NULL
MATCH (c:City {id:n.tmp_city_id})
MERGE (n)-[:LOCATED_IN]->(c)
REMOVE n.tmp_city_id;

MATCH (n:Accommodation) WHERE n.tmp_district_id IS NOT NULL
MATCH (d:District {id:n.tmp_district_id})
MERGE (n)-[:LOCATED_IN]->(d)
REMOVE n.tmp_district_id;

// -------------------- RESTAURANTS → LOCATION + CUISINE + DIET --------------------
MATCH (r:Restaurant) WHERE r.tmp_area_id IS NOT NULL
MATCH (a:Area {id:r.tmp_area_id})
MERGE (r)-[:LOCATED_IN]->(a)
REMOVE r.tmp_area_id;

MATCH (r:Restaurant) WHERE r.tmp_city_id IS NOT NULL
MATCH (c:City {id:r.tmp_city_id})
MERGE (r)-[:LOCATED_IN]->(c)
REMOVE r.tmp_city_id;

MATCH (r:Restaurant) WHERE r.tmp_cuisine_id IS NOT NULL
MATCH (cu:Cuisine {id:r.tmp_cuisine_id})
MERGE (r)-[:SERVES]->(cu)
REMOVE r.tmp_cuisine_id;

MATCH (r:Restaurant) WHERE r.tmp_diets IS NOT NULL
UNWIND r.tmp_diets AS dietId
MATCH (d:DietaryOption {id:dietId})
MERGE (r)-[:SUPPORTS]->(d);

MATCH (r:Restaurant) REMOVE r.tmp_diets;

// -------------------- ACTIVITIES → LOCATION + SEASON + PERMIT + RISK --------------------
MATCH (a:Activity) WHERE a.tmp_area_id IS NOT NULL
MATCH (loc:Area {id:a.tmp_area_id})
MERGE (a)-[:LOCATED_IN]->(loc)
REMOVE a.tmp_area_id;

MATCH (a:Activity) WHERE a.tmp_district_id IS NOT NULL
MATCH (loc:District {id:a.tmp_district_id})
MERGE (a)-[:LOCATED_IN]->(loc)
REMOVE a.tmp_district_id;

MATCH (a:Activity) WHERE a.tmp_city_id IS NOT NULL
MATCH (loc:City {id:a.tmp_city_id})
MERGE (a)-[:LOCATED_IN]->(loc)
REMOVE a.tmp_city_id;

MATCH (a:Activity) WHERE a.tmp_best_seasons IS NOT NULL
UNWIND a.tmp_best_seasons AS sId
MATCH (s:Season {id:sId})
MERGE (a)-[:BEST_DURING]->(s);
MATCH (a:Activity) REMOVE a.tmp_best_seasons;

MATCH (a:Activity) WHERE a.tmp_permits IS NOT NULL
UNWIND a.tmp_permits AS pId
MATCH (p:Permit {id:pId})
MERGE (p)-[:REQUIRED_FOR]->(a);
MATCH (a:Activity) REMOVE a.tmp_permits;

MATCH (a:Activity) WHERE a.tmp_risks IS NOT NULL
UNWIND a.tmp_risks AS rId
MATCH (r:RiskFactor {id:rId})
MERGE (a)-[:HAS_RISK]->(r);
MATCH (a:Activity) REMOVE a.tmp_risks;

// -------------------- FESTIVALS → SEASON + LOCATION --------------------
MATCH (f:Festival) WHERE f.tmp_season_id IS NOT NULL
MATCH (s:Season {id:f.tmp_season_id})
MERGE (f)-[:OCCURS_DURING]->(s)
REMOVE f.tmp_season_id;

MATCH (f:Festival) WHERE f.tmp_city_id IS NOT NULL
MATCH (c:City {id:f.tmp_city_id})
MERGE (f)-[:CELEBRATED_AT]->(c)
REMOVE f.tmp_city_id;

MATCH (f:Festival) WHERE f.tmp_area_id IS NOT NULL
MATCH (a:Area {id:f.tmp_area_id})
MERGE (f)-[:CELEBRATED_AT]->(a)
REMOVE f.tmp_area_id;

MATCH (f:Festival) WHERE f.tmp_poi_id IS NOT NULL
MATCH (p:POI {id:f.tmp_poi_id})
MERGE (f)-[:CELEBRATED_AT]->(p)
REMOVE f.tmp_poi_id;

// -------------------- HOSPITALS → LOCATION + INSURER --------------------
MATCH (h:Hospital) WHERE h.tmp_city_id IS NOT NULL
MATCH (c:City {id:h.tmp_city_id})
MERGE (h)-[:LOCATED_IN]->(c)
REMOVE h.tmp_city_id;

MATCH (h:Hospital) WHERE h.tmp_area_id IS NOT NULL
MATCH (a:Area {id:h.tmp_area_id})
MERGE (h)-[:LOCATED_IN]->(a)
REMOVE h.tmp_area_id;

MATCH (h:Hospital) WHERE h.tmp_accepts IS NOT NULL
UNWIND h.tmp_accepts AS insId
MATCH (ip:InsuranceProvider {id:insId})
MERGE (ip)-[:ACCEPTED_BY]->(h);
MATCH (h:Hospital) REMOVE h.tmp_accepts;

// -------------------- LODGES → AREA --------------------
MATCH (l:Lodge) WHERE l.tmp_area_id IS NOT NULL
MATCH (a:Area {id:l.tmp_area_id})
MERGE (l)-[:LOCATED_IN]->(a)
REMOVE l.tmp_area_id;

// -------------------- HOMESTAYS → DISTRICT --------------------
MATCH (h:Homestay) WHERE h.tmp_district_id IS NOT NULL
MATCH (d:District {id:h.tmp_district_id})
MERGE (h)-[:LOCATED_IN]->(d)
REMOVE h.tmp_district_id;

// -------------------- RESCUE SERVICES → OPERATOR + AREA COVERAGE --------------------
MATCH (r:RescueService) WHERE r.tmp_operator_id IS NOT NULL
MATCH (o:HelicopterOperator {id:r.tmp_operator_id})
MERGE (r)-[:OPERATED_BY]->(o)
REMOVE r.tmp_operator_id;

// Helicopter rescue services cover the major trekking regions
MATCH (r:RescueService {type:'HelicopterRescue'})
MATCH (a:Area) WHERE a.id IN ['A-KHMB','A-ANAP','A-LANG','A-MANA','A-UMST']
MERGE (r)-[:COVERS_AREA]->(a);

// HRA covers trekking regions
MATCH (r:RescueService {id:'RSC-HRA'})
MATCH (a:Area) WHERE a.id IN ['A-KHMB','A-ANAP']
MERGE (r)-[:COVERS_AREA]->(a);

// -------------------- POLICE / EMBASSY → CITY --------------------
MATCH (p:PoliceUnit) WHERE p.tmp_city_id IS NOT NULL
MATCH (c:City {id:p.tmp_city_id})
MERGE (p)-[:LOCATED_IN]->(c)
REMOVE p.tmp_city_id;

MATCH (e:Embassy) WHERE e.tmp_city_id IS NOT NULL
MATCH (c:City {id:e.tmp_city_id})
MERGE (e)-[:LOCATED_IN]->(c)
REMOVE e.tmp_city_id;

// -------------------- ATM / EXCHANGE → LOCATION --------------------
MATCH (n:ATM) WHERE n.tmp_area_id IS NOT NULL
MATCH (a:Area {id:n.tmp_area_id})
MERGE (n)-[:LOCATED_IN]->(a)
REMOVE n.tmp_area_id;

MATCH (n:ATM) WHERE n.tmp_city_id IS NOT NULL
MATCH (c:City {id:n.tmp_city_id})
MERGE (n)-[:LOCATED_IN]->(c)
REMOVE n.tmp_city_id;

MATCH (n:MoneyExchange) WHERE n.tmp_area_id IS NOT NULL
MATCH (a:Area {id:n.tmp_area_id})
MERGE (n)-[:LOCATED_IN]->(a)
REMOVE n.tmp_area_id;

MATCH (n:MoneyExchange) WHERE n.tmp_city_id IS NOT NULL
MATCH (c:City {id:n.tmp_city_id})
MERGE (n)-[:LOCATED_IN]->(c)
REMOVE n.tmp_city_id;

// -------------------- TRAVEL AGENCIES → CITY + PACKAGES --------------------
MATCH (t:TravelAgency) WHERE t.tmp_city_id IS NOT NULL
MATCH (c:City {id:t.tmp_city_id})
MERGE (t)-[:LOCATED_IN]->(c)
REMOVE t.tmp_city_id;

// Agencies → Activities they package (rough mapping by specialty)
MATCH (t:TravelAgency {id:'TA-HG'}),  (a:Activity) WHERE a.id IN ['ACT-EBC','ACT-ANC','ACT-ABC','ACT-LANG','ACT-ISLP'] MERGE (t)-[:PACKAGES]->(a);
MATCH (t:TravelAgency {id:'TA-NTR'}), (a:Activity) WHERE a.id IN ['ACT-MAN','ACT-UMS','ACT-DOL','ACT-POON']           MERGE (t)-[:PACKAGES]->(a);
MATCH (t:TravelAgency {id:'TA-MNT'}), (a:Activity) WHERE a.id IN ['ACT-EVE','ACT-ISLP']                                 MERGE (t)-[:PACKAGES]->(a);
MATCH (t:TravelAgency {id:'TA-AET'}), (a:Activity) WHERE a.id IN ['ACT-CHT-SAF','ACT-BRD-SAF','ACT-PARA','ACT-RAFT-TR'] MERGE (t)-[:PACKAGES]->(a);
MATCH (t:TravelAgency {id:'TA-PLG'}), (a:Activity) WHERE a.id IN ['ACT-PIL-MUKT','ACT-MED-KOP','ACT-HER-VAL']           MERGE (t)-[:PACKAGES]->(a);

// Agencies employ guides
MATCH (t:TravelAgency {id:'TA-HG'}),  (g:Guide {id:'GUI-PEM'}) MERGE (t)-[:EMPLOYS]->(g);
MATCH (t:TravelAgency {id:'TA-NTR'}), (g:Guide {id:'GUI-DAW'}) MERGE (t)-[:EMPLOYS]->(g);
MATCH (t:TravelAgency {id:'TA-AET'}), (g:Guide {id:'GUI-RAM'}) MERGE (t)-[:EMPLOYS]->(g);
MATCH (t:TravelAgency {id:'TA-PLG'}), (g:Guide {id:'GUI-CUL'}) MERGE (t)-[:EMPLOYS]->(g);

// -------------------- AIRLINES → AIRPORTS (route stubs) --------------------
MATCH (al:Airline {id:'AL-TR'}), (o:POI {id:'AIR-TIA'}), (d:POI {id:'AIR-LUA'})
MERGE (al)-[:OPERATES_ROUTE {from:'KTM', to:'LUA', duration_min:35}]->(d);

MATCH (al:Airline {id:'AL-BU'}), (o:POI {id:'AIR-TIA'}), (d:POI {id:'AIR-PIA'})
MERGE (al)-[:OPERATES_ROUTE {from:'KTM', to:'PKR', duration_min:25}]->(d);

MATCH (al:Airline {id:'AL-YT'}), (o:POI {id:'AIR-TIA'}), (d:POI {id:'AIR-JOM'})
MERGE (al)-[:OPERATES_ROUTE {from:'KTM', to:'JMO', duration_min:30}]->(d);

MATCH (al:Airline) WHERE al.type IN ['International','Both']
MATCH (a:POI {id:'AIR-TIA'})
MERGE (al)-[:SERVES_AIRPORT]->(a);

// -------------------- INSURANCE COVERAGE: HELO + ALTITUDE-CONDITIONAL --------------------
// Insurance covers an Activity if its max altitude <= insurer.covers_helo_to_m AND
// (climbing flag aligns)
MATCH (ip:InsuranceProvider), (a:Activity)
WHERE a.max_altitude_m IS NOT NULL
  AND a.max_altitude_m <= ip.covers_helo_to_m
  AND (a.category <> 'Mountaineering' OR ip.covers_climb = true)
MERGE (ip)-[:COVERS]->(a);

// Insurance covers helicopter rescue services
MATCH (ip:InsuranceProvider), (rs:RescueService {type:'HelicopterRescue'})
WHERE ip.covers_helo_to_m >= 4000
MERGE (ip)-[:COVERS]->(rs);

// -------------------- LIFECYCLE STAGE TAGS --------------------
MATCH (n:Visa)              MATCH (s:LifecycleStage {id:'STG-PRE'}) MERGE (n)-[:RELEVANT_TO_STAGE]->(s);
MATCH (n:InsuranceProvider) MATCH (s:LifecycleStage {id:'STG-PRE'}) MERGE (n)-[:RELEVANT_TO_STAGE]->(s);
MATCH (n:TravelAgency)      MATCH (s:LifecycleStage {id:'STG-PRE'}) MERGE (n)-[:RELEVANT_TO_STAGE]->(s);

MATCH (n:Airport)           MATCH (s:LifecycleStage {id:'STG-ENT'}) MERGE (n)-[:RELEVANT_TO_STAGE]->(s);
MATCH (n:Visa)              MATCH (s:LifecycleStage {id:'STG-ENT'}) MERGE (n)-[:RELEVANT_TO_STAGE]->(s);

MATCH (n:Airline)           MATCH (s:LifecycleStage {id:'STG-TRA'}) MERGE (n)-[:RELEVANT_TO_STAGE]->(s);
MATCH (n:HelicopterOperator) MATCH (s:LifecycleStage {id:'STG-TRA'}) MERGE (n)-[:RELEVANT_TO_STAGE]->(s);
MATCH (n:Transportation)    MATCH (s:LifecycleStage {id:'STG-TRA'}) MERGE (n)-[:RELEVANT_TO_STAGE]->(s);

MATCH (n:Accommodation)     MATCH (s:LifecycleStage {id:'STG-ACC'}) MERGE (n)-[:RELEVANT_TO_STAGE]->(s);
MATCH (n:Restaurant)        MATCH (s:LifecycleStage {id:'STG-FOO'}) MERGE (n)-[:RELEVANT_TO_STAGE]->(s);
MATCH (n:Activity)          MATCH (s:LifecycleStage {id:'STG-ACT'}) MERGE (n)-[:RELEVANT_TO_STAGE]->(s);
MATCH (n:Festival)          MATCH (s:LifecycleStage {id:'STG-CUL'}) MERGE (n)-[:RELEVANT_TO_STAGE]->(s);

MATCH (n:Hospital)          MATCH (s:LifecycleStage {id:'STG-SAF'}) MERGE (n)-[:RELEVANT_TO_STAGE]->(s);
MATCH (n:RescueService)     MATCH (s:LifecycleStage {id:'STG-SAF'}) MERGE (n)-[:RELEVANT_TO_STAGE]->(s);
MATCH (n:PoliceUnit)        MATCH (s:LifecycleStage {id:'STG-SAF'}) MERGE (n)-[:RELEVANT_TO_STAGE]->(s);
MATCH (n:Embassy)           MATCH (s:LifecycleStage {id:'STG-SAF'}) MERGE (n)-[:RELEVANT_TO_STAGE]->(s);

MATCH (n:ATM)               MATCH (s:LifecycleStage {id:'STG-FIN'}) MERGE (n)-[:RELEVANT_TO_STAGE]->(s);
MATCH (n:MoneyExchange)     MATCH (s:LifecycleStage {id:'STG-FIN'}) MERGE (n)-[:RELEVANT_TO_STAGE]->(s);
MATCH (n:DigitalWallet)     MATCH (s:LifecycleStage {id:'STG-FIN'}) MERGE (n)-[:RELEVANT_TO_STAGE]->(s);
MATCH (n:Permit)            MATCH (s:LifecycleStage {id:'STG-FIN'}) MERGE (n)-[:RELEVANT_TO_STAGE]->(s);

MATCH (n:SIMProvider)       MATCH (s:LifecycleStage {id:'STG-COM'}) MERGE (n)-[:RELEVANT_TO_STAGE]->(s);

RETURN "relationships wired" AS status;
