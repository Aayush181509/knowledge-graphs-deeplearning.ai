// =============================================================
// 01_schema.cypher — Constraints, B-tree indexes, Full-text indexes
// Target: Neo4j 5.x
// Idempotent: safe to re-run
// =============================================================

// -------------------- UNIQUENESS CONSTRAINTS --------------------
CREATE CONSTRAINT country_id         IF NOT EXISTS FOR (n:Country)         REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT province_id        IF NOT EXISTS FOR (n:Province)        REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT district_id        IF NOT EXISTS FOR (n:District)        REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT city_id            IF NOT EXISTS FOR (n:City)            REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT area_id            IF NOT EXISTS FOR (n:Area)            REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT poi_id             IF NOT EXISTS FOR (n:POI)             REQUIRE n.id IS UNIQUE;

CREATE CONSTRAINT tourist_id         IF NOT EXISTS FOR (n:Tourist)         REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT guide_id           IF NOT EXISTS FOR (n:Guide)           REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT porter_id          IF NOT EXISTS FOR (n:Porter)          REQUIRE n.id IS UNIQUE;

CREATE CONSTRAINT hotel_id           IF NOT EXISTS FOR (n:Hotel)           REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT lodge_id           IF NOT EXISTS FOR (n:Lodge)           REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT homestay_id        IF NOT EXISTS FOR (n:Homestay)        REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT resort_id          IF NOT EXISTS FOR (n:Resort)          REQUIRE n.id IS UNIQUE;

CREATE CONSTRAINT restaurant_id      IF NOT EXISTS FOR (n:Restaurant)      REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT cuisine_id         IF NOT EXISTS FOR (n:Cuisine)         REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT diet_id            IF NOT EXISTS FOR (n:DietaryOption)   REQUIRE n.id IS UNIQUE;

CREATE CONSTRAINT activity_id        IF NOT EXISTS FOR (n:Activity)        REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT festival_id        IF NOT EXISTS FOR (n:Festival)        REQUIRE n.id IS UNIQUE;

CREATE CONSTRAINT travelagency_id    IF NOT EXISTS FOR (n:TravelAgency)    REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT transport_id       IF NOT EXISTS FOR (n:Transportation)  REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT airline_id         IF NOT EXISTS FOR (n:Airline)         REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT airport_id         IF NOT EXISTS FOR (n:Airport)         REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT chopper_id         IF NOT EXISTS FOR (n:HelicopterOperator) REQUIRE n.id IS UNIQUE;

CREATE CONSTRAINT hospital_id        IF NOT EXISTS FOR (n:Hospital)        REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT rescue_id          IF NOT EXISTS FOR (n:RescueService)   REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT police_id          IF NOT EXISTS FOR (n:PoliceUnit)      REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT embassy_id         IF NOT EXISTS FOR (n:Embassy)         REQUIRE n.id IS UNIQUE;

CREATE CONSTRAINT permit_id          IF NOT EXISTS FOR (n:Permit)          REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT visa_id            IF NOT EXISTS FOR (n:Visa)            REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT insurance_id       IF NOT EXISTS FOR (n:InsurancePolicy) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT insurer_id         IF NOT EXISTS FOR (n:InsuranceProvider) REQUIRE n.id IS UNIQUE;

CREATE CONSTRAINT sim_id             IF NOT EXISTS FOR (n:SIMProvider)     REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT atm_id             IF NOT EXISTS FOR (n:ATM)             REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT exchange_id        IF NOT EXISTS FOR (n:MoneyExchange)   REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT wallet_id          IF NOT EXISTS FOR (n:DigitalWallet)   REQUIRE n.id IS UNIQUE;

CREATE CONSTRAINT season_id          IF NOT EXISTS FOR (n:Season)          REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT risk_id            IF NOT EXISTS FOR (n:RiskFactor)      REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT stage_id           IF NOT EXISTS FOR (n:LifecycleStage)  REQUIRE n.id IS UNIQUE;

// -------------------- B-TREE INDEXES (range/equality) --------------------
CREATE INDEX location_name   IF NOT EXISTS FOR (l:Location)  ON (l.name);
CREATE INDEX poi_category    IF NOT EXISTS FOR (p:POI)       ON (p.category);
CREATE INDEX activity_diff   IF NOT EXISTS FOR (a:Activity)  ON (a.difficulty);
CREATE INDEX activity_alt    IF NOT EXISTS FOR (a:Activity)  ON (a.max_altitude_m);
CREATE INDEX hotel_stars     IF NOT EXISTS FOR (h:Hotel)     ON (h.star_rating);
CREATE INDEX hotel_price     IF NOT EXISTS FOR (h:Hotel)     ON (h.price_usd_low);
CREATE INDEX rest_rating     IF NOT EXISTS FOR (r:Restaurant) ON (r.rating);
CREATE INDEX tourist_nation  IF NOT EXISTS FOR (t:Tourist)   ON (t.nationality);
CREATE INDEX permit_region   IF NOT EXISTS FOR (p:Permit)    ON (p.region);

// -------------------- POINT INDEX (geospatial) --------------------
CREATE POINT INDEX location_coords IF NOT EXISTS
  FOR (l:Location) ON (l.coords);

CREATE POINT INDEX poi_coords IF NOT EXISTS
  FOR (p:POI) ON (p.coords);

CREATE POINT INDEX hospital_coords IF NOT EXISTS
  FOR (h:Hospital) ON (h.coords);

// -------------------- FULL-TEXT INDEXES --------------------
// Search across names + aliases for type-ahead UX
CREATE FULLTEXT INDEX ft_locations IF NOT EXISTS
  FOR (n:Location|POI|City|Area)
  ON EACH [n.name, n.name_local, n.aliases, n.description];

CREATE FULLTEXT INDEX ft_providers IF NOT EXISTS
  FOR (n:Hotel|Resort|Homestay|Lodge|Restaurant|TravelAgency)
  ON EACH [n.name, n.description, n.tags];

CREATE FULLTEXT INDEX ft_activities IF NOT EXISTS
  FOR (n:Activity|Festival)
  ON EACH [n.name, n.description, n.tags];

CREATE FULLTEXT INDEX ft_safety IF NOT EXISTS
  FOR (n:Hospital|RescueService|PoliceUnit|Embassy)
  ON EACH [n.name, n.services];

// -------------------- Generic Location super-label --------------------
// All hierarchy levels carry :Location as a secondary label
// so you can query "give me all locations" without UNION.
// Applied in 02_geography.cypher.

RETURN "schema created" AS status;
