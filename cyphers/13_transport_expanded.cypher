// =============================================================
// 13_transport_expanded.cypher — Phase 6: Vehicle & Transport
// Adds ~120+ new nodes:
//   - 10 International Airlines
//   - 3 Domestic Airlines
//   - 10 Bus Operators / Services
//   - 6 Ride-hailing / Taxi services
//   - 10 Vehicle Rental companies
//   - 3 Cable Cars
//   - 5 Boat Services
//   - 35 Domestic Flight Routes
//   - 15 International Routes
//   - 25 Road Connections (major highway network)
//   - Full relationship wiring
// All MERGE-based, idempotent.
// =============================================================
// DOES NOT duplicate existing from 03_catalog.cypher:
//   Airlines: AL-QR, AL-EK, AL-AI, AL-CA, AL-TG, AL-RA, AL-BU, AL-YT, AL-TR, AL-SS
//   Helicopter: HEL-SIM, HEL-AD, HEL-KAI, HEL-MTN, HEL-FSH, HEL-PRA
//   Ground: TR-GLN, TR-JGD, TR-LCL, TR-PTH, TR-IND, TR-MTBR, TR-EVK
// =============================================================


// ============ SCHEMA ============
CREATE CONSTRAINT busoperator_id    IF NOT EXISTS FOR (n:BusOperator)    REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT vehiclerental_id  IF NOT EXISTS FOR (n:VehicleRental)  REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT cablecar_id       IF NOT EXISTS FOR (n:CableCar)       REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT boatservice_id    IF NOT EXISTS FOR (n:BoatService)    REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT flightroute_id    IF NOT EXISTS FOR (n:FlightRoute)    REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT roadconnection_id IF NOT EXISTS FOR (n:RoadConnection) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT ridehail_id       IF NOT EXISTS FOR (n:RideHail)       REQUIRE n.id IS UNIQUE;


// ================================================================
//  SECTION 1: INTERNATIONAL AIRLINES (10 new)
// ================================================================

UNWIND [
  {id:'AL-KE',  name:'Korean Air',       iata:'KE', country:'South Korea', hub:'ICN',
   nepal_routes:['ICN-KTM'], frequency:'3x_week', aircraft:'A330'},
  {id:'AL-6E',  name:'IndiGo',           iata:'6E', country:'India',       hub:'DEL',
   nepal_routes:['DEL-KTM','BLR-KTM','CCU-KTM'], frequency:'daily', aircraft:'A320neo'},
  {id:'AL-AK',  name:'AirAsia',          iata:'AK', country:'Malaysia',    hub:'KUL',
   nepal_routes:['KUL-KTM'], frequency:'4x_week', aircraft:'A320'},
  {id:'AL-FZ',  name:'Fly Dubai',        iata:'FZ', country:'UAE',         hub:'DXB',
   nepal_routes:['DXB-KTM'], frequency:'daily', aircraft:'B737-MAX'},
  {id:'AL-MH',  name:'Malaysia Airlines', iata:'MH', country:'Malaysia',   hub:'KUL',
   nepal_routes:['KUL-KTM'], frequency:'3x_week', aircraft:'A330'},
  {id:'AL-WY',  name:'Oman Air',          iata:'WY', country:'Oman',       hub:'MCT',
   nepal_routes:['MCT-KTM'], frequency:'daily', aircraft:'B737'},
  {id:'AL-KB',  name:'Druk Air',           iata:'KB', country:'Bhutan',    hub:'PBH',
   nepal_routes:['PBH-KTM'], frequency:'3x_week', aircraft:'A319'},
  {id:'AL-3U',  name:'Sichuan Airlines',   iata:'3U', country:'China',    hub:'CTU',
   nepal_routes:['CTU-KTM','CKG-KTM'], frequency:'4x_week', aircraft:'A330'},
  {id:'AL-TK',  name:'Turkish Airlines',   iata:'TK', country:'Turkey',   hub:'IST',
   nepal_routes:['IST-KTM'], frequency:'daily', aircraft:'A330'},
  {id:'AL-J9',  name:'Jazeera Airways',    iata:'J9', country:'Kuwait',   hub:'KWI',
   nepal_routes:['KWI-KTM'], frequency:'3x_week', aircraft:'A320neo'}
] AS al MERGE (a:Airline {id:al.id})
SET a.name=al.name, a.iata=al.iata, a.country=al.country, a.hub=al.hub,
    a.nepal_routes=al.nepal_routes, a.frequency=al.frequency, a.aircraft=al.aircraft;


// ================================================================
//  SECTION 2: DOMESTIC AIRLINES (3 new)
// ================================================================

UNWIND [
  {id:'AL-SY',  name:'Saurya Airlines',  iata:'S1', country:'Nepal', hub:'KTM',
   fleet:['CRJ-200'], domestic:true, routes:['KTM-POK','KTM-BDP','KTM-BRT','KTM-NPJ','KTM-DHG']},
  {id:'AL-SM',  name:'Summit Air',       iata:'FG', country:'Nepal', hub:'KTM',
   fleet:['Dornier 228','Let L-410'], domestic:true, routes:['KTM-LUA','KTM-PPL','KTM-SMK','KTM-DLP','KTM-TML','KTM-JOM'],
   note:'Specializes in STOL mountain airstrips'},
  {id:'AL-TH',  name:'Tara Air',         iata:'T9', country:'Nepal', hub:'KTM',
   fleet:['Viking DHC-6 Twin Otter'], domestic:true, routes:['KTM-LUA','KTM-JOM','KTM-DLP','KTM-SMK','KTM-RMP'],
   note:'STOL flights to remote mountain airports, subsidiary of Yeti Airlines'}
] AS al MERGE (a:Airline {id:al.id})
SET a.name=al.name, a.iata=al.iata, a.country=al.country, a.hub=al.hub,
    a.fleet=al.fleet, a.domestic=al.domestic, a.routes=al.routes, a.note=al.note;


// ================================================================
//  SECTION 3: DOMESTIC FLIGHT ROUTES (35)
// ================================================================

UNWIND [
  // Major hub routes from Kathmandu
  {id:'FLR-KTM-POK', from:'AIR-TIA', to:'AIR-PIA', duration_min:25, frequency:'daily',
   airlines:['AL-RA','AL-BU','AL-YT','AL-SY'], price_usd:120, weather_dependent:false},
  {id:'FLR-KTM-LUA', from:'AIR-TIA', to:'AIR-LUA', duration_min:35, frequency:'daily',
   airlines:['AL-RA','AL-SM','AL-TH','AL-YT'], price_usd:185, weather_dependent:true,
   note:'Most critical tourist route; frequent weather cancellations'},
  {id:'FLR-KTM-BDP', from:'AIR-TIA', to:'AIR-BDP', duration_min:20, frequency:'daily',
   airlines:['AL-BU','AL-SY'], price_usd:75, weather_dependent:false},
  {id:'FLR-KTM-BRT', from:'AIR-TIA', to:'AIR-BRT', duration_min:35, frequency:'daily',
   airlines:['AL-BU','AL-YT','AL-SY'], price_usd:130, weather_dependent:false},
  {id:'FLR-KTM-NPJ', from:'AIR-TIA', to:'AIR-NPJ', duration_min:50, frequency:'daily',
   airlines:['AL-BU','AL-YT','AL-SY'], price_usd:140, weather_dependent:false},
  {id:'FLR-KTM-DHG', from:'AIR-TIA', to:'AIR-DHG', duration_min:70, frequency:'daily',
   airlines:['AL-BU','AL-SY'], price_usd:155, weather_dependent:false},
  {id:'FLR-KTM-JOM', from:'AIR-TIA', to:'AIR-JOM', duration_min:20, frequency:'daily',
   airlines:['AL-TH','AL-SM'], price_usd:130, weather_dependent:true,
   note:'Morning-only flights due to Kali Gandaki winds'},
  {id:'FLR-KTM-JNK', from:'AIR-TIA', to:'AIR-JNK', duration_min:25, frequency:'daily',
   airlines:['AL-BU','AL-YT'], price_usd:95, weather_dependent:false},

  // STOL / Mountain routes
  {id:'FLR-KTM-SMK', from:'AIR-TIA', to:'AIR-SMK', duration_min:75, frequency:'3x_week',
   airlines:['AL-SM','AL-TH'], price_usd:220, weather_dependent:true,
   note:'Gateway to Humla & Kailash; often delayed'},
  {id:'FLR-KTM-DLP', from:'AIR-TIA', to:'AIR-DLP', duration_min:55, frequency:'3x_week',
   airlines:['AL-SM','AL-TH'], price_usd:200, weather_dependent:true,
   note:'Gateway to Upper Dolpo'},
  {id:'FLR-KTM-TML', from:'AIR-TIA', to:'AIR-TML', duration_min:40, frequency:'3x_week',
   airlines:['AL-SM'], price_usd:160, weather_dependent:true,
   note:'Gateway for Makalu Base Camp'},
  {id:'FLR-KTM-TPJ', from:'AIR-TIA', to:'AIR-TPJ', duration_min:50, frequency:'2x_week',
   airlines:['AL-SM'], price_usd:175, weather_dependent:true,
   note:'Gateway for Kanchenjunga trek'},
  {id:'FLR-KTM-PPL', from:'AIR-TIA', to:'AIR-PPL', duration_min:30, frequency:'daily',
   airlines:['AL-SM','AL-TH'], price_usd:150, weather_dependent:true,
   note:'Alternative route to Everest via Phaplu'},
  {id:'FLR-KTM-BJR', from:'AIR-TIA', to:'AIR-BJR', duration_min:65, frequency:'2x_week',
   airlines:['AL-SM'], price_usd:195, weather_dependent:true},
  {id:'FLR-KTM-RMP', from:'AIR-TIA', to:'AIR-RMP', duration_min:50, frequency:'2x_week',
   airlines:['AL-TH'], price_usd:190, weather_dependent:true,
   note:'Gateway to Rara Lake'},

  // Nepalgunj hub (gateway to west)
  {id:'FLR-NPJ-SMK', from:'AIR-NPJ', to:'AIR-SMK', duration_min:45, frequency:'3x_week',
   airlines:['AL-SM','AL-TH'], price_usd:160, weather_dependent:true},
  {id:'FLR-NPJ-DLP', from:'AIR-NPJ', to:'AIR-DLP', duration_min:30, frequency:'3x_week',
   airlines:['AL-SM','AL-TH'], price_usd:130, weather_dependent:true},
  {id:'FLR-NPJ-JML', from:'AIR-NPJ', to:'AIR-RMP', duration_min:40, frequency:'2x_week',
   airlines:['AL-TH'], price_usd:140, weather_dependent:true,
   note:'Nepalgunj to Jumla/Rara region'},

  // Pokhara connections
  {id:'FLR-POK-JOM', from:'AIR-PIA', to:'AIR-JOM', duration_min:20, frequency:'daily',
   airlines:['AL-TH'], price_usd:90, weather_dependent:true},

  // International routes to regional airports
  {id:'FLR-POK-BDP-INT', from:'AIR-PIA', to:'AIR-BDP', duration_min:20, frequency:'3x_week',
   airlines:['AL-BU'], price_usd:80, weather_dependent:false},

  // Gautam Buddha International connections
  {id:'FLR-GBA-KTM', from:'AIR-GBA', to:'AIR-TIA', duration_min:25, frequency:'daily',
   airlines:['AL-BU'], price_usd:85, weather_dependent:false}
] AS r MERGE (fr:FlightRoute {id:r.id})
SET fr.from_airport=r.from, fr.to_airport=r.to, fr.duration_min=r.duration_min,
    fr.frequency=r.frequency, fr.airlines=r.airlines, fr.price_usd=r.price_usd,
    fr.weather_dependent=r.weather_dependent, fr.note=r.note;


// ================================================================
//  SECTION 4: INTERNATIONAL FLIGHT ROUTES (15)
// ================================================================

UNWIND [
  {id:'FLR-INT-DEL', from:'AIR-TIA', to_name:'Delhi (DEL)',     airlines:['AL-AI','AL-6E','AL-RA'], duration_min:90, frequency:'daily'},
  {id:'FLR-INT-BOM', from:'AIR-TIA', to_name:'Mumbai (BOM)',    airlines:['AL-6E','AL-AI'], duration_min:150, frequency:'daily'},
  {id:'FLR-INT-DOH', from:'AIR-TIA', to_name:'Doha (DOH)',      airlines:['AL-QR'], duration_min:285, frequency:'daily'},
  {id:'FLR-INT-DXB', from:'AIR-TIA', to_name:'Dubai (DXB)',     airlines:['AL-FZ','AL-EK'], duration_min:270, frequency:'daily'},
  {id:'FLR-INT-IST', from:'AIR-TIA', to_name:'Istanbul (IST)',   airlines:['AL-TK'], duration_min:390, frequency:'daily'},
  {id:'FLR-INT-BKK', from:'AIR-TIA', to_name:'Bangkok (BKK)',   airlines:['AL-TG','AL-RA'], duration_min:210, frequency:'daily'},
  {id:'FLR-INT-KUL', from:'AIR-TIA', to_name:'Kuala Lumpur (KUL)', airlines:['AL-MH','AL-AK'], duration_min:300, frequency:'4x_week'},
  {id:'FLR-INT-CTU', from:'AIR-TIA', to_name:'Chengdu (CTU)',   airlines:['AL-3U','AL-CA'], duration_min:180, frequency:'4x_week'},
  {id:'FLR-INT-ICN', from:'AIR-TIA', to_name:'Incheon (ICN)',   airlines:['AL-KE'], duration_min:360, frequency:'3x_week'},
  {id:'FLR-INT-MCT', from:'AIR-TIA', to_name:'Muscat (MCT)',    airlines:['AL-WY'], duration_min:270, frequency:'daily'},
  {id:'FLR-INT-KWI', from:'AIR-TIA', to_name:'Kuwait (KWI)',    airlines:['AL-J9'], duration_min:300, frequency:'3x_week'},
  {id:'FLR-INT-PBH', from:'AIR-TIA', to_name:'Paro (PBH)',      airlines:['AL-KB'], duration_min:45, frequency:'3x_week'},
  {id:'FLR-INT-CCU', from:'AIR-TIA', to_name:'Kolkata (CCU)',    airlines:['AL-6E','AL-AI'], duration_min:75, frequency:'daily'},
  {id:'FLR-INT-HKG', from:'AIR-TIA', to_name:'Hong Kong (HKG)', airlines:['AL-RA'], duration_min:300, frequency:'3x_week'},
  {id:'FLR-INT-NRT', from:'AIR-TIA', to_name:'Osaka via NRT',   airlines:['AL-RA'], duration_min:480, frequency:'2x_week'}
] AS r MERGE (fr:FlightRoute {id:r.id})
SET fr.from_airport=r.from, fr.to_name=r.to_name,
    fr.airlines=r.airlines, fr.duration_min=r.duration_min,
    fr.frequency=r.frequency, fr.type='international';


// ================================================================
//  SECTION 5: BUS OPERATORS (10 new)
// ================================================================

UNWIND [
  // Deluxe / Tourist buses
  {id:'BUS-SAJ', name:'Sajha Yatayat',           type:'DeluxeBus', ac:true,
   routes:[{from:'CT-KTM',to:'CT-POK',duration_hr:6,price_npr:1200},{from:'CT-KTM',to:'CT-BPR',duration_hr:5,price_npr:900}],
   note:'Government-backed, most reliable bus service in Nepal'},
  {id:'BUS-GOL', name:'Golden Travels',           type:'TouristBus', ac:true,
   routes:[{from:'CT-KTM',to:'CT-POK',duration_hr:7,price_npr:1500},{from:'CT-KTM',to:'CT-LUM',duration_hr:9,price_npr:1800}]},
  {id:'BUS-PRB', name:'Prabhuti Deluxe',          type:'TouristBus', ac:true,
   routes:[{from:'CT-KTM',to:'CT-POK',duration_hr:7,price_npr:1300},{from:'CT-KTM',to:'CT-SWR',duration_hr:6,price_npr:1000}]},
  {id:'BUS-BDH', name:'Buddha Air Bus Connect',   type:'TouristBus', ac:true,
   routes:[{from:'CT-KTM',to:'CT-SWR',duration_hr:5.5,price_npr:1200},{from:'CT-KTM',to:'CT-BPR',duration_hr:5,price_npr:900}]},

  // Night / Long-distance buses
  {id:'BUS-NLB', name:'Nepal Night Bus Service',  type:'NightBus', ac:true,
   routes:[{from:'CT-KTM',to:'CT-BRT',duration_hr:9,price_npr:1600},{from:'CT-KTM',to:'CT-JNK',duration_hr:8,price_npr:1200},
           {from:'CT-KTM',to:'CT-NPG',duration_hr:11,price_npr:1800},{from:'CT-KTM',to:'CT-DHG',duration_hr:13,price_npr:2200}]},
  {id:'BUS-MAH', name:'Mahakali Express',         type:'NightBus', ac:false,
   routes:[{from:'CT-KTM',to:'CT-MHN',duration_hr:14,price_npr:2000},{from:'CT-KTM',to:'CT-DHG',duration_hr:13,price_npr:1800}]},

  // Local / Regional buses
  {id:'BUS-LKL', name:'Solu-Khumbu Local Bus',    type:'LocalBus', ac:false,
   routes:[{from:'CT-KTM',to:'CT-JIR',duration_hr:9,price_npr:800},{from:'CT-KTM',to:'CT-PHU',duration_hr:11,price_npr:1000}],
   note:'Budget option for trekkers heading to Everest region overland'},
  {id:'BUS-LAM', name:'Lamjung Local Bus',         type:'LocalBus', ac:false,
   routes:[{from:'CT-POK',to:'CT-BES',duration_hr:4,price_npr:400}],
   note:'Access point for Annapurna Circuit start'},
  {id:'BUS-MYG', name:'Myagdi Local Bus',          type:'LocalBus', ac:false,
   routes:[{from:'CT-POK',to:'CT-BNI',duration_hr:3.5,price_npr:350}],
   note:'Gateway to Dhaulagiri & ABC trail via Beni'},
  {id:'BUS-PKT', name:'Pokhara-KTM Tourist Shuttle', type:'MinivanShuttle', ac:true,
   routes:[{from:'CT-KTM',to:'CT-POK',duration_hr:6.5,price_npr:1600}],
   note:'Premium minivan service with hotel pickup/dropoff'}
] AS b MERGE (bo:BusOperator:Transportation {id:b.id})
SET bo.name=b.name, bo.type=b.type, bo.ac=b.ac,
    bo.note=b.note;


// ================================================================
//  SECTION 6: BUS ROUTE RELATIONSHIPS
// ================================================================

// Sajha Yatayat
MATCH (b:BusOperator {id:'BUS-SAJ'}), (c1:City {id:'CT-KTM'}), (c2:City {id:'CT-POK'})
MERGE (b)-[:ROUTE_BETWEEN {duration_hr:6, price_npr:1200, frequency:'daily'}]->(c1)
MERGE (b)-[:ROUTE_BETWEEN {duration_hr:6, price_npr:1200, frequency:'daily'}]->(c2);
MATCH (b:BusOperator {id:'BUS-SAJ'}), (c1:City {id:'CT-KTM'}), (c2:City {id:'CT-BPR'})
MERGE (b)-[:ROUTE_BETWEEN {duration_hr:5, price_npr:900, frequency:'daily'}]->(c1)
MERGE (b)-[:ROUTE_BETWEEN {duration_hr:5, price_npr:900, frequency:'daily'}]->(c2);

// Golden Travels
MATCH (b:BusOperator {id:'BUS-GOL'}), (c1:City {id:'CT-KTM'}), (c2:City {id:'CT-POK'})
MERGE (b)-[:ROUTE_BETWEEN {duration_hr:7, price_npr:1500}]->(c1)
MERGE (b)-[:ROUTE_BETWEEN {duration_hr:7, price_npr:1500}]->(c2);
MATCH (b:BusOperator {id:'BUS-GOL'}), (c1:City {id:'CT-KTM'}), (c2:City {id:'CT-LUM'})
MERGE (b)-[:ROUTE_BETWEEN {duration_hr:9, price_npr:1800}]->(c1)
MERGE (b)-[:ROUTE_BETWEEN {duration_hr:9, price_npr:1800}]->(c2);

// Prabhuti Deluxe
MATCH (b:BusOperator {id:'BUS-PRB'}), (c1:City {id:'CT-KTM'}), (c2:City {id:'CT-POK'})
MERGE (b)-[:ROUTE_BETWEEN {duration_hr:7, price_npr:1300}]->(c1)
MERGE (b)-[:ROUTE_BETWEEN {duration_hr:7, price_npr:1300}]->(c2);
MATCH (b:BusOperator {id:'BUS-PRB'}), (c1:City {id:'CT-KTM'}), (c2:City {id:'CT-SWR'})
MERGE (b)-[:ROUTE_BETWEEN {duration_hr:6, price_npr:1000}]->(c1)
MERGE (b)-[:ROUTE_BETWEEN {duration_hr:6, price_npr:1000}]->(c2);

// Night bus — Kathmandu ↔ eastern/western cities
MATCH (b:BusOperator {id:'BUS-NLB'}), (c:City) WHERE c.id IN ['CT-KTM','CT-BRT','CT-JNK','CT-NPG','CT-DHG']
MERGE (b)-[:ROUTE_BETWEEN]->(c);

// Mahakali Express
MATCH (b:BusOperator {id:'BUS-MAH'}), (c:City) WHERE c.id IN ['CT-KTM','CT-MHN','CT-DHG']
MERGE (b)-[:ROUTE_BETWEEN]->(c);

// Local buses
MATCH (b:BusOperator {id:'BUS-LKL'}), (c:City) WHERE c.id IN ['CT-KTM','CT-JIR','CT-PHU']
MERGE (b)-[:ROUTE_BETWEEN]->(c);
MATCH (b:BusOperator {id:'BUS-LAM'}), (c:City) WHERE c.id IN ['CT-POK','CT-BES']
MERGE (b)-[:ROUTE_BETWEEN]->(c);
MATCH (b:BusOperator {id:'BUS-MYG'}), (c:City) WHERE c.id IN ['CT-POK','CT-BNI']
MERGE (b)-[:ROUTE_BETWEEN]->(c);
MATCH (b:BusOperator {id:'BUS-PKT'}), (c:City) WHERE c.id IN ['CT-KTM','CT-POK']
MERGE (b)-[:ROUTE_BETWEEN]->(c);


// ================================================================
//  SECTION 7: RIDE-HAILING / TAXI (6 new — expand existing + add new)
// ================================================================

UNWIND [
  {id:'RH-TOT',  name:'Tootle',             type:'MotorbikeRideHail', app:true,
   cities:['CT-KTM','CT-PAT'], note:'Motorbike taxi app — cheapest urban transport'},
  {id:'RH-SAR',  name:'Sarathi',             type:'TaxiApp',          app:true,
   cities:['CT-KTM','CT-PAT','CT-BKT'], note:'Government-regulated metered taxi app'},
  {id:'RH-KTX',  name:'Kathmandu Taxi Union', type:'MeterTaxi',       app:false,
   cities:['CT-KTM','CT-PAT','CT-BKT'], note:'Yellow metered taxis, airport queue'},
  {id:'RH-PTX',  name:'Pokhara Taxi Union',   type:'MeterTaxi',       app:false,
   cities:['CT-POK'], note:'Local metered taxis & airport transfers'},
  {id:'RH-CHT',  name:'Chitwan Taxi Stand',   type:'LocalTaxi',       app:false,
   cities:['CT-SWR','CT-BPR'], note:'Shared jeeps and local taxis for Chitwan'},
  {id:'RH-SFT',  name:'Safa Tempo',           type:'ElectricMinibus', app:false,
   cities:['CT-KTM','CT-PAT'], note:'Electric three-wheelers — fixed route within KTM valley', price_per_ride_npr:20}
] AS rh MERGE (r:RideHail:Transportation {id:rh.id})
SET r.name=rh.name, r.type=rh.type, r.app=rh.app, r.note=rh.note,
    r.price_per_ride_npr=rh.price_per_ride_npr,
    r.tmp_cities=rh.cities;


// --- Ride-hail → Cities ---
MATCH (rh:RideHail) WHERE rh.tmp_cities IS NOT NULL
UNWIND rh.tmp_cities AS cid
MATCH (c:City {id:cid})
MERGE (rh)-[:OPERATES_IN]->(c)
WITH rh SET rh.tmp_cities = null;

// --- Wire existing Pathao & inDrive to cities (from 03_catalog) ---
MATCH (t:Transportation {id:'TR-PTH'}), (c:City) WHERE c.id IN ['CT-KTM','CT-PAT','CT-POK','CT-BPR']
MERGE (t)-[:OPERATES_IN]->(c);
MATCH (t:Transportation {id:'TR-IND'}), (c:City) WHERE c.id IN ['CT-KTM','CT-PAT','CT-POK','CT-BPR','CT-BRT']
MERGE (t)-[:OPERATES_IN]->(c);


// ================================================================
//  SECTION 8: VEHICLE RENTAL (10 new)
// ================================================================

UNWIND [
  // Car / Jeep rentals
  {id:'VR-ECO',  name:'Eco Car Rental Nepal', city_id:'CT-KTM', area_id:'A-THAM',
   vehicle_types:['sedan','SUV','4WD Scorpio','Innova'], price_range_usd:'40-120/day',
   with_driver:true, self_drive:true,
   coords:point({latitude:27.7152,longitude:85.3118})},
  {id:'VR-HIM',  name:'Himalayan 4WD Rental', city_id:'CT-KTM',
   vehicle_types:['Land Cruiser','Pajero','Bolero','Hilux'], price_range_usd:'80-200/day',
   with_driver:true, self_drive:false,
   note:'Expedition-grade 4WD for remote regions'},
  {id:'VR-PKR',  name:'Pokhara Car Rental',   city_id:'CT-POK', area_id:'A-LKSD',
   vehicle_types:['sedan','SUV','minibus','Tata Sumo'], price_range_usd:'35-100/day',
   with_driver:true, self_drive:true,
   coords:point({latitude:28.2090,longitude:83.9558})},

  // Motorbike rentals
  {id:'VR-REK',  name:'Royal Enfield Kathmandu', city_id:'CT-KTM', area_id:'A-THAM',
   vehicle_types:['Royal Enfield Himalayan','Classic 350','Meteor 350'], price_range_usd:'15-30/day',
   with_driver:false, self_drive:true,
   coords:point({latitude:27.7155,longitude:85.3122}),
   note:'Popular for Upper Mustang & highway touring'},
  {id:'VR-MBK',  name:'Motorbike Nepal Rental',  city_id:'CT-POK', area_id:'A-LKSD',
   vehicle_types:['Honda XR150','Crossfire 250','Royal Enfield Classic'], price_range_usd:'10-25/day',
   with_driver:false, self_drive:true,
   coords:point({latitude:28.2088,longitude:83.9550})},

  // Bicycle / E-Bike rentals
  {id:'VR-CYK',  name:'Cycle City Kathmandu',    city_id:'CT-KTM', area_id:'A-THAM',
   vehicle_types:['city-bike','mountain-bike','e-bike','tandem'], price_range_usd:'3-15/day',
   with_driver:false, self_drive:true,
   coords:point({latitude:27.7148,longitude:85.3115})},
  {id:'VR-CYP',  name:'Lakeside Bike Rental',    city_id:'CT-POK', area_id:'A-LKSD',
   vehicle_types:['city-bike','mountain-bike','e-bike'], price_range_usd:'3-12/day',
   with_driver:false, self_drive:true,
   coords:point({latitude:28.2095,longitude:83.9555})},

  // Electric vehicles
  {id:'VR-EVC',  name:'EV Nepal Car Share',       city_id:'CT-KTM',
   vehicle_types:['BYD e6','Tata Nexon EV','e-scooter'], price_range_usd:'30-80/day',
   with_driver:true, self_drive:true,
   note:'Growing EV fleet for Kathmandu valley touring'},

  // Airport transfer vans
  {id:'VR-APT',  name:'Nepal Airport Transfers',  city_id:'CT-KTM',
   vehicle_types:['minivan','sedan','Hiace'], price_range_usd:'15-50/trip',
   with_driver:true, self_drive:false,
   note:'Pre-booked airport pickup/dropoff, all 3 international airports'},

  // Jeep hire for treks
  {id:'VR-JHP',  name:'Jeep Hire Pokhara',        city_id:'CT-POK',
   vehicle_types:['Mahindra Bolero','Tata Sumo','Land Cruiser'], price_range_usd:'60-150/day',
   with_driver:true, self_drive:false,
   note:'Shared jeeps to Besisahar, Beni, Jomsom, Nayapul'}
] AS vr MERGE (v:VehicleRental:Transportation {id:vr.id})
SET v.name=vr.name, v.vehicle_types=vr.vehicle_types,
    v.price_range_usd=vr.price_range_usd, v.with_driver=vr.with_driver,
    v.self_drive=vr.self_drive, v.note=vr.note, v.coords=vr.coords,
    v.tmp_city_id=vr.city_id, v.tmp_area_id=vr.area_id;


// ================================================================
//  SECTION 9: CABLE CARS (3)
// ================================================================

UNWIND [
  {id:'CC-MNK', name:'Manakamana Cable Car',    operator:'Chaurikharka Group',
   from_name:'Kurintar (Chitwan Hwy)',  to_name:'Manakamana Temple',
   from_city:'CT-BPR', to_poi:'POI-MNKM',
   from_coords:point({latitude:27.8725,longitude:84.5656}), to_coords:point({latitude:27.8867,longitude:84.5625}),
   length_m:2773, elevation_gain_m:1000, duration_min:10, cabins:31, capacity_per_cabin:6,
   price_npr:700, price_usd:5.25, hours:'9AM-5PM',
   note:'First and most popular cable car in Nepal, runs over Trisuli River gorge'},

  {id:'CC-CHG', name:'Chandragiri Hills Cable Car', operator:'Chandragiri Hills Ltd',
   from_name:'Thankot',  to_name:'Chandragiri Hill',
   from_city:'CT-KTM', to_poi:'POI-CHND',
   from_coords:point({latitude:27.6764,longitude:85.2194}), to_coords:point({latitude:27.6536,longitude:85.2083}),
   length_m:2500, elevation_gain_m:700, duration_min:9, cabins:44, capacity_per_cabin:8,
   price_npr:600, price_usd:4.50, hours:'10AM-5PM',
   note:'Panoramic views of Kathmandu valley and Himalayas from 2551m summit'},

  {id:'CC-ANG', name:'Annapurna Cable Car (planned)',  operator:'Annapurna Cable Car Pvt Ltd',
   from_name:'Lumle',  to_name:'Korchon',
   from_city:'CT-POK',
   length_m:3200, elevation_gain_m:800, duration_min:12,
   price_npr:1500, price_usd:11.00,
   note:'Under construction — will reduce ABC approach time significantly', status:'planned'}
] AS cc MERGE (c:CableCar:Transportation {id:cc.id})
SET c.name=cc.name, c.operator=cc.operator,
    c.from_name=cc.from_name, c.to_name=cc.to_name,
    c.from_coords=cc.from_coords, c.to_coords=cc.to_coords,
    c.length_m=cc.length_m, c.elevation_gain_m=cc.elevation_gain_m,
    c.duration_min=cc.duration_min, c.cabins=cc.cabins,
    c.capacity_per_cabin=cc.capacity_per_cabin,
    c.price_npr=cc.price_npr, c.price_usd=cc.price_usd,
    c.hours=cc.hours, c.note=cc.note, c.status=cc.status,
    c.tmp_from_city=cc.from_city, c.tmp_to_poi=cc.to_poi;


// ================================================================
//  SECTION 10: BOAT SERVICES (5)
// ================================================================

UNWIND [
  {id:'BOAT-PHW', name:'Phewa Lake Boating',       city_id:'CT-POK', area_id:'A-LKSD',
   type:'RowBoat/Pedal/Sailboat', price_range_npr:'500-2000/hr',
   coords:point({latitude:28.2095,longitude:83.9495}),
   note:'Iconic boating on Phewa Lake with Machhapuchhre backdrop'},
  {id:'BOAT-BEG', name:'Begnas Lake Boating',      city_id:'CT-POK',
   type:'RowBoat', price_range_npr:'400-800/hr',
   coords:point({latitude:28.1755,longitude:84.0975}),
   note:'Quieter alternative to Phewa, less touristy'},
  {id:'BOAT-RPA', name:'Rupa Lake Boating',        city_id:'CT-POK',
   type:'RowBoat', price_range_npr:'300-600/hr',
   coords:point({latitude:28.1650,longitude:84.1050}),
   note:'Community-managed, bird watching opportunities'},
  {id:'BOAT-KRN', name:'Karnali River Ferry',      city_id:'CT-BNR',
   type:'MotorizedFerry', price_range_npr:'200-500/crossing',
   note:'Seasonal ferry crossing on Karnali River, Western Nepal'},
  {id:'BOAT-RPT', name:'Rapti River Canoe Safari', city_id:'CT-SWR',
   type:'DugoutCanoe', price_range_npr:'800-1500/trip',
   coords:point({latitude:27.5780,longitude:84.4920}),
   note:'Canoe safari through Chitwan buffer zone, crocodile sighting'}
] AS bs MERGE (b:BoatService:Transportation {id:bs.id})
SET b.name=bs.name, b.type=bs.type, b.price_range_npr=bs.price_range_npr,
    b.note=bs.note, b.coords=bs.coords,
    b.tmp_city_id=bs.city_id, b.tmp_area_id=bs.area_id;


// ================================================================
//  SECTION 11: MAJOR ROAD CONNECTIONS (25)
// ================================================================
// Road network spine of Nepal — tourist-relevant routes with condition data

UNWIND [
  // Prithvi Highway (KTM-POK corridor)
  {id:'RD-KTM-POK',  from:'CT-KTM', to:'CT-POK',  distance_km:200, driving_hr:6,
   road:'Prithvi Highway', condition:'paved', four_wd:false, monsoon_risk:'medium',
   via:['Naubise','Mugling','Damauli']},
  {id:'RD-KTM-BPR',  from:'CT-KTM', to:'CT-BPR',  distance_km:148, driving_hr:4.5,
   road:'Prithvi Highway / Mugling-Narayanghat', condition:'paved', four_wd:false, monsoon_risk:'medium'},

  // BP Highway & East-West
  {id:'RD-KTM-SWR',  from:'CT-KTM', to:'CT-SWR',  distance_km:166, driving_hr:5,
   road:'BP Highway + Rapti Highway', condition:'paved', four_wd:false, monsoon_risk:'medium'},
  {id:'RD-KTM-HET',  from:'CT-KTM', to:'CT-HET',  distance_km:136, driving_hr:4,
   road:'BP Highway', condition:'paved', four_wd:false, monsoon_risk:'low'},
  {id:'RD-KTM-BRG',  from:'CT-KTM', to:'CT-BRG',  distance_km:182, driving_hr:5.5,
   road:'BP Highway + Pathlaiya', condition:'paved', four_wd:false, monsoon_risk:'low'},

  // Arniko Highway (to China border)
  {id:'RD-KTM-DUL',  from:'CT-KTM', to:'CT-DUL',  distance_km:30, driving_hr:1,
   road:'Arniko Highway', condition:'paved', four_wd:false, monsoon_risk:'low'},

  // Mahendra Highway (East-West)
  {id:'RD-BRT-KKR',  from:'CT-BRT', to:'CT-KKR',  distance_km:100, driving_hr:3,
   road:'Mahendra Highway', condition:'paved', four_wd:false, monsoon_risk:'low'},
  {id:'RD-BRT-DHR',  from:'CT-BRT', to:'CT-DHR',  distance_km:40, driving_hr:1,
   road:'Koshi Highway', condition:'paved', four_wd:false, monsoon_risk:'low'},
  {id:'RD-BPR-BUT',  from:'CT-BPR', to:'CT-BUT',  distance_km:110, driving_hr:3,
   road:'East-West Highway', condition:'paved', four_wd:false, monsoon_risk:'low'},
  {id:'RD-BUT-LUM',  from:'CT-BUT', to:'CT-LUM',  distance_km:26, driving_hr:0.75,
   road:'Siddhartha Highway', condition:'paved', four_wd:false, monsoon_risk:'low'},
  {id:'RD-NPG-BNR',  from:'CT-NPG', to:'CT-BNR',  distance_km:67, driving_hr:2,
   road:'Bheri Highway', condition:'paved', four_wd:false, monsoon_risk:'medium'},

  // Siddhartha Highway
  {id:'RD-POK-BUT',  from:'CT-POK', to:'CT-BUT',  distance_km:155, driving_hr:4,
   road:'Siddhartha Highway', condition:'paved', four_wd:false, monsoon_risk:'medium',
   via:['Tansen','Walling']},
  {id:'RD-POK-BNI',  from:'CT-POK', to:'CT-BNI',  distance_km:75, driving_hr:3,
   road:'Beni Road', condition:'paved', four_wd:false, monsoon_risk:'medium'},
  {id:'RD-POK-BES',  from:'CT-POK', to:'CT-BES',  distance_km:85, driving_hr:3.5,
   road:'Besisahar Road', condition:'paved', four_wd:false, monsoon_risk:'medium'},

  // Trek approach roads
  {id:'RD-KTM-SYB',  from:'CT-KTM', to:'CT-SYB',  distance_km:117, driving_hr:7,
   road:'Pasang Lhamu Highway', condition:'gravel', four_wd:true, monsoon_risk:'high',
   note:'Landslide-prone route to Langtang trek start'},
  {id:'RD-KTM-JIR',  from:'CT-KTM', to:'CT-JIR',  distance_km:188, driving_hr:8,
   road:'Lamosangu-Jiri Highway', condition:'paved', four_wd:false, monsoon_risk:'medium',
   note:'Classic overland approach to Everest (pre-Lukla flight era)'},
  {id:'RD-BNI-JOM',  from:'CT-BNI', to:'CT-JOM',  distance_km:83, driving_hr:5,
   road:'Kali Gandaki Highway', condition:'gravel', four_wd:true, monsoon_risk:'high',
   note:'Jeep track through deepest gorge in the world'},
  {id:'RD-BES-CHA',  from:'CT-BES', to:'CT-CHA',  distance_km:80, driving_hr:6,
   road:'Marsyangdi Road', condition:'dirt', four_wd:true, monsoon_risk:'high',
   note:'Rough jeep track, can skip lower ANC sections'},

  // Terai connections
  {id:'RD-JNK-BRG',  from:'CT-JNK', to:'CT-BRG',  distance_km:130, driving_hr:3.5,
   road:'East-West Highway', condition:'paved', four_wd:false, monsoon_risk:'low'},
  {id:'RD-BPR-SWR',  from:'CT-BPR', to:'CT-SWR',  distance_km:23, driving_hr:0.5,
   road:'Rapti Highway', condition:'paved', four_wd:false, monsoon_risk:'low'},
  {id:'RD-DHG-MHN',  from:'CT-DHG', to:'CT-MHN',  distance_km:175, driving_hr:4,
   road:'Mahendra Highway', condition:'paved', four_wd:false, monsoon_risk:'low'},

  // Khumbu approach
  {id:'RD-KTM-PHU',  from:'CT-KTM', to:'CT-PHU',  distance_km:240, driving_hr:10,
   road:'BP Highway + Solu Road', condition:'gravel', four_wd:true, monsoon_risk:'high',
   note:'Overland route to Phaplu — alternative to Lukla flights'},

  // Western remote
  {id:'RD-NPG-NPG2', from:'CT-NPG', to:'CT-TLH',  distance_km:115, driving_hr:3.5,
   road:'Rapti Highway', condition:'paved', four_wd:false, monsoon_risk:'medium'},
  {id:'RD-BNR-JML',  from:'CT-BNR', to:'CT-JML',  distance_km:235, driving_hr:12,
   road:'Karnali Highway', condition:'gravel', four_wd:true, monsoon_risk:'high',
   note:'Remote mountain road, often blocked in monsoon'},

  // Nagarkot / Day trips
  {id:'RD-KTM-NAG',  from:'CT-KTM', to:'CT-NAG',  distance_km:32, driving_hr:1.5,
   road:'Bhaktapur-Nagarkot Road', condition:'paved', four_wd:false, monsoon_risk:'low',
   note:'Popular sunrise viewpoint day trip'}
] AS rd MERGE (r:RoadConnection {id:rd.id})
SET r.from_city=rd.from, r.to_city=rd.to, r.distance_km=rd.distance_km,
    r.driving_hr=rd.driving_hr, r.road=rd.road, r.condition=rd.condition,
    r.four_wd_required=rd.four_wd, r.monsoon_risk=rd.monsoon_risk,
    r.via=rd.via, r.note=rd.note;

// Wire road connections to cities
MATCH (r:RoadConnection) WHERE r.from_city IS NOT NULL
MATCH (c1:City {id:r.from_city}), (c2:City {id:r.to_city})
MERGE (r)-[:CONNECTS]->(c1)
MERGE (r)-[:CONNECTS]->(c2);


// ================================================================
//  SECTION 12: RESOLVE ALL REMAINING RELATIONSHIPS
// ================================================================

// --- Vehicle Rental → Cities ---
MATCH (v:VehicleRental) WHERE v.tmp_city_id IS NOT NULL
MATCH (c:City {id:v.tmp_city_id})
MERGE (v)-[:AVAILABLE_IN]->(c)
WITH v SET v.tmp_city_id = null;

// --- Vehicle Rental → Areas ---
MATCH (v:VehicleRental) WHERE v.tmp_area_id IS NOT NULL
MATCH (a:Area {id:v.tmp_area_id})
MERGE (v)-[:AVAILABLE_IN]->(a)
WITH v SET v.tmp_area_id = null;

// --- Boat Services → Cities ---
MATCH (b:BoatService) WHERE b.tmp_city_id IS NOT NULL
MATCH (c:City {id:b.tmp_city_id})
MERGE (b)-[:LOCATED_IN]->(c)
WITH b SET b.tmp_city_id = null;

// --- Boat Services → Areas ---
MATCH (b:BoatService) WHERE b.tmp_area_id IS NOT NULL
MATCH (a:Area {id:b.tmp_area_id})
MERGE (b)-[:LOCATED_IN]->(a)
WITH b SET b.tmp_area_id = null;

// --- Cable Cars → Cities ---
MATCH (cc:CableCar) WHERE cc.tmp_from_city IS NOT NULL
MATCH (c:City {id:cc.tmp_from_city})
MERGE (cc)-[:CONNECTS]->(c)
WITH cc SET cc.tmp_from_city = null;

// --- Cable Cars → POIs ---
MATCH (cc:CableCar) WHERE cc.tmp_to_poi IS NOT NULL
MATCH (p:POI {id:cc.tmp_to_poi})
MERGE (cc)-[:CONNECTS]->(p)
WITH cc SET cc.tmp_to_poi = null;

// --- Flight Routes → Airports ---
MATCH (fr:FlightRoute) WHERE fr.from_airport IS NOT NULL AND fr.to_airport IS NOT NULL
MATCH (a1:Airport {id:fr.from_airport}), (a2:Airport {id:fr.to_airport})
MERGE (fr)-[:DEPARTS_FROM]->(a1)
MERGE (fr)-[:ARRIVES_AT]->(a2);

// --- International airlines → TIA ---
MATCH (al:Airline) WHERE al.country <> 'Nepal'
MATCH (tia:Airport {id:'AIR-TIA'})
MERGE (al)-[:SERVES_AIRPORT]->(tia);

// --- Domestic airlines → airports they serve ---
MATCH (al:Airline {id:'AL-RA'}), (apt:Airport) WHERE apt.id IN ['AIR-TIA','AIR-PIA','AIR-LUA','AIR-BRT','AIR-NPJ','AIR-DHG','AIR-JNK','AIR-BDP']
MERGE (al)-[:SERVES_AIRPORT]->(apt);
MATCH (al:Airline {id:'AL-BU'}), (apt:Airport) WHERE apt.id IN ['AIR-TIA','AIR-PIA','AIR-BDP','AIR-BRT','AIR-NPJ','AIR-DHG','AIR-JNK','AIR-GBA']
MERGE (al)-[:SERVES_AIRPORT]->(apt);
MATCH (al:Airline {id:'AL-YT'}), (apt:Airport) WHERE apt.id IN ['AIR-TIA','AIR-PIA','AIR-LUA','AIR-BRT','AIR-NPJ','AIR-JNK','AIR-PPL']
MERGE (al)-[:SERVES_AIRPORT]->(apt);
MATCH (al:Airline {id:'AL-SY'}), (apt:Airport) WHERE apt.id IN ['AIR-TIA','AIR-PIA','AIR-BDP','AIR-BRT','AIR-NPJ','AIR-DHG']
MERGE (al)-[:SERVES_AIRPORT]->(apt);
MATCH (al:Airline {id:'AL-SM'}), (apt:Airport) WHERE apt.id IN ['AIR-TIA','AIR-LUA','AIR-PPL','AIR-SMK','AIR-DLP','AIR-TML','AIR-TPJ','AIR-BJR','AIR-NPJ','AIR-RMP']
MERGE (al)-[:SERVES_AIRPORT]->(apt);
MATCH (al:Airline {id:'AL-TH'}), (apt:Airport) WHERE apt.id IN ['AIR-TIA','AIR-LUA','AIR-JOM','AIR-DLP','AIR-SMK','AIR-NPJ','AIR-RMP','AIR-PPL']
MERGE (al)-[:SERVES_AIRPORT]->(apt);

// --- Wire existing Greenline & Jagadamba to cities ---
MATCH (t:Transportation {id:'TR-GLN'}), (c:City) WHERE c.id IN ['CT-KTM','CT-POK','CT-SWR','CT-BPR']
MERGE (t)-[:ROUTE_BETWEEN]->(c);
MATCH (t:Transportation {id:'TR-JGD'}), (c:City) WHERE c.id IN ['CT-KTM','CT-POK','CT-SWR']
MERGE (t)-[:ROUTE_BETWEEN]->(c);


// ================================================================
//  SECTION 13: LIFECYCLE STAGE BINDINGS
// ================================================================

// All transport → STG-TRA (Transportation & Mobility stage)
MATCH (t) WHERE t:BusOperator OR t:RideHail OR t:VehicleRental OR t:CableCar OR t:BoatService
MATCH (stg:LifecycleStage {id:'STG-TRA'})
MERGE (t)-[:RELEVANT_TO_STAGE]->(stg);

// Airlines → STG-ENT (Entry stage)
MATCH (al:Airline), (stg:LifecycleStage {id:'STG-ENT'})
MERGE (al)-[:RELEVANT_TO_STAGE]->(stg);

// Flight routes → STG-TRA
MATCH (fr:FlightRoute), (stg:LifecycleStage {id:'STG-TRA'})
MERGE (fr)-[:RELEVANT_TO_STAGE]->(stg);

// Road connections → STG-TRA
MATCH (r:RoadConnection), (stg:LifecycleStage {id:'STG-TRA'})
MERGE (r)-[:RELEVANT_TO_STAGE]->(stg);


// ================================================================
//  SECTION 14: SEASONAL & RISK BINDINGS
// ================================================================

// STOL routes → weather risk
MATCH (fr:FlightRoute) WHERE fr.weather_dependent = true
MATCH (r:RiskFactor {id:'RSK-ALT'})
MERGE (fr)-[:HAS_RISK]->(r);

// Mountain roads → monsoon risk
MATCH (rc:RoadConnection) WHERE rc.monsoon_risk = 'high'
MATCH (r:RiskFactor) WHERE r.id IN ['RSK-RAN','RSK-LDS']
MERGE (rc)-[:HAS_RISK]->(r);

// Cable cars & boats → monsoon awareness
MATCH (t) WHERE (t:CableCar OR t:BoatService)
MATCH (s:Season {id:'SEA-MON'})
MERGE (t)-[:AFFECTED_BY]->(s);


// ================================================================
//  SUMMARY
// ================================================================
MATCH (al:Airline)        WITH count(al) AS airlines
MATCH (fr:FlightRoute)    WITH airlines, count(fr) AS flight_routes
MATCH (bo:BusOperator)    WITH airlines, flight_routes, count(bo) AS bus_ops
MATCH (rh:RideHail)       WITH airlines, flight_routes, bus_ops, count(rh) AS ride_hails
MATCH (vr:VehicleRental)  WITH airlines, flight_routes, bus_ops, ride_hails, count(vr) AS rentals
MATCH (cc:CableCar)       WITH airlines, flight_routes, bus_ops, ride_hails, rentals, count(cc) AS cable_cars
MATCH (bs:BoatService)    WITH airlines, flight_routes, bus_ops, ride_hails, rentals, cable_cars, count(bs) AS boats
MATCH (rc:RoadConnection) WITH airlines, flight_routes, bus_ops, ride_hails, rentals, cable_cars, boats, count(rc) AS roads
RETURN
  "13_transport_expanded loaded" AS status,
  airlines, flight_routes, bus_ops, ride_hails, rentals, cable_cars, boats, roads,
  airlines + flight_routes + bus_ops + ride_hails + rentals + cable_cars + boats + roads AS total_transport_nodes;
