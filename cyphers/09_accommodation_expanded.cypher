// =============================================================
// 09_accommodation_expanded.cypher — Phase 2: Accommodation Expansion
// Adds ~130 new accommodation nodes across Nepal:
//   - 40+ Hotels (budget to luxury, city & resort)
//   - 60+ Lodges/Teahouses (trek routes)
//   - 20+ Homestays (community tourism)
//   - 10+ Hostels/Guesthouses (backpacker)
//   - 8+ Camping/Glamping sites
// All MERGE-based, idempotent. Uses tmp_* for location FKs,
// resolved into [:LOCATED_IN] edges at end of file.
// =============================================================
// DOES NOT duplicate existing from 03_catalog.cypher:
//   Hotels:    H-YAK, H-DWK, H-EVR, H-KGH, H-FFB, H-PHE, H-KAS
//   Resorts:   H-FSH, H-TGR, H-BTL
//   Lodges:    LDG-NMC, LDG-DING, LDG-LOB, LDG-GRP, LDG-MAN, LDG-KGY
//   Homestays: HMS-SIRU, HMS-GHAL, HMS-BTH
// =============================================================

// ============ SCHEMA: New node labels for this phase ============
CREATE CONSTRAINT hostel_id    IF NOT EXISTS FOR (n:Hostel)    REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT guesthouse_id IF NOT EXISTS FOR (n:Guesthouse) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT campsite_id  IF NOT EXISTS FOR (n:Campsite)  REQUIRE n.id IS UNIQUE;


// ================================================================
//  SECTION 1: HOTELS (City Hotels — 42 new)
// ================================================================

// ---- Kathmandu Valley Hotels ----
UNWIND [
  {id:'H-HYT', name:'Hyatt Regency Kathmandu',       stars:5, low:180, high:450, area_id:'A-BOUD',  amenities:['wifi','pool','spa','restaurant','gym','helipad'], coords:point({latitude:27.7225,longitude:85.3610})},
  {id:'H-SOA', name:'Soaltee Crowne Plaza',           stars:5, low:150, high:380, city_id:'CT-KTM',  amenities:['wifi','pool','spa','casino','restaurant','gym'], coords:point({latitude:27.6923,longitude:85.2873})},
  {id:'H-RAD', name:'Hotel Radisson Kathmandu',       stars:5, low:130, high:320, area_id:'A-THAM',  amenities:['wifi','pool','restaurant','gym'], coords:point({latitude:27.7186,longitude:85.3187})},
  {id:'H-ALO', name:'Hotel Aloft Kathmandu',          stars:4, low:85,  high:180, area_id:'A-THAM',  amenities:['wifi','restaurant','bar','gym'], coords:point({latitude:27.7142,longitude:85.3098})},
  {id:'H-MAR', name:'Malla Hotel',                    stars:4, low:80,  high:170, area_id:'A-THAM',  amenities:['wifi','pool','garden','restaurant'], coords:point({latitude:27.7210,longitude:85.3166})},
  {id:'H-AMB', name:'Hotel Ambassador',               stars:3, low:40,  high:100, area_id:'A-THAM',  amenities:['wifi','restaurant','rooftop'], coords:point({latitude:27.7163,longitude:85.3133})},
  {id:'H-PIB', name:'Pilgrims Guest House',           stars:2, low:15,  high:45,  area_id:'A-THAM',  amenities:['wifi','garden','rooftop'], coords:point({latitude:27.7146,longitude:85.3125})},
  {id:'H-HMH', name:'Hotel Himalaya',                 stars:4, low:70,  high:160, city_id:'CT-PAT',  amenities:['wifi','pool','spa','restaurant','garden'], coords:point({latitude:27.6686,longitude:85.3217})},
  {id:'H-SUM', name:'Summit Hotel',                   stars:3, low:50,  high:120, city_id:'CT-PAT',  amenities:['wifi','garden','restaurant','heritage'], coords:point({latitude:27.6730,longitude:85.3181})},
  {id:'H-BKH', name:'Heritage Guest House Bhaktapur', stars:3, low:25,  high:65,  area_id:'A-BKSQ',  amenities:['wifi','heritage','rooftop','restaurant'], coords:point({latitude:27.6719,longitude:85.4275})},
  {id:'H-PNB', name:'Peacock Guest House Bhaktapur',  stars:2, low:18,  high:40,  area_id:'A-BKSQ',  amenities:['wifi','rooftop'], coords:point({latitude:27.6725,longitude:85.4283})},
  {id:'H-DHL', name:'Dhulikhel Lodge Resort',         stars:4, low:60,  high:150, city_id:'CT-DUL',  amenities:['wifi','restaurant','mountain-view','garden','organic'], coords:point({latitude:27.6200,longitude:85.5530})},
  {id:'H-MIR', name:'Mirabel Resort & Spa Dhulikhel', stars:4, low:80,  high:180, city_id:'CT-DUL',  amenities:['wifi','spa','pool','restaurant','mountain-view'], coords:point({latitude:27.6188,longitude:85.5545})}
] AS h
MERGE (n:Hotel:Accommodation {id:h.id})
SET n.name=h.name, n.star_rating=h.stars,
    n.price_usd_low=h.low, n.price_usd_high=h.high,
    n.amenities=h.amenities, n.coords=h.coords,
    n.tmp_area_id=h.area_id, n.tmp_city_id=h.city_id;

// ---- Pokhara Hotels ----
UNWIND [
  {id:'H-TPC', name:'Temple Tree Resort & Spa',       stars:5, low:120, high:280, area_id:'A-LKSD', amenities:['wifi','pool','spa','restaurant','garden'], coords:point({latitude:28.2063,longitude:83.9574})},
  {id:'H-WRP', name:'Waterfront Resort Pokhara',      stars:4, low:80,  high:200, area_id:'A-LKSD', amenities:['wifi','pool','restaurant','lake-view'], coords:point({latitude:28.2120,longitude:83.9480})},
  {id:'H-BAR', name:'Hotel Barahi',                    stars:4, low:70,  high:160, area_id:'A-LKSD', amenities:['wifi','pool','restaurant','bar'], coords:point({latitude:28.2094,longitude:83.9587})},
  {id:'H-MPL', name:'Mount Kailash Resort',            stars:3, low:40,  high:100, area_id:'A-LKSD', amenities:['wifi','restaurant','mountain-view'], coords:point({latitude:28.2140,longitude:83.9556})},
  {id:'H-NBH', name:'New Pokhara Lodge',               stars:2, low:15,  high:40,  area_id:'A-LKSD', amenities:['wifi','rooftop','garden'], coords:point({latitude:28.2083,longitude:83.9549})},
  {id:'H-PAV', name:'Pavilion Himalaya Hotel',         stars:4, low:60,  high:140, area_id:'A-LKSD', amenities:['wifi','restaurant','spa','mountain-view'], coords:point({latitude:28.2116,longitude:83.9560})}
] AS h
MERGE (n:Hotel:Accommodation {id:h.id})
SET n.name=h.name, n.star_rating=h.stars,
    n.price_usd_low=h.low, n.price_usd_high=h.high,
    n.amenities=h.amenities, n.coords=h.coords,
    n.tmp_area_id=h.area_id, n.tmp_city_id=h.city_id;

// ---- Chitwan & Lumbini Hotels ----
UNWIND [
  {id:'H-MGH', name:'Meghauli Serai (Taj Safari)',    stars:5, low:300, high:650, district_id:'D-CHT', amenities:['wifi','pool','safari','spa','restaurant'], coords:point({latitude:27.5864,longitude:84.2600})},
  {id:'H-GRN', name:'Green Park Chitwan',             stars:3, low:30,  high:80,  city_id:'CT-SWR',    amenities:['wifi','garden','restaurant'], coords:point({latitude:27.5853,longitude:84.4977})},
  {id:'H-KPS', name:'Kasara Resort Chitwan',          stars:5, low:200, high:450, district_id:'D-CHT', amenities:['wifi','pool','spa','safari','restaurant'], coords:point({latitude:27.5830,longitude:84.3810})},
  {id:'H-LBP', name:'Lumbini Buddha Garden',          stars:3, low:30,  high:70,  city_id:'CT-LUM',    amenities:['wifi','garden','restaurant'], coords:point({latitude:27.4688,longitude:83.2767})},
  {id:'H-LGT', name:'Lumbini Hokke Hotel (Japanese)', stars:3, low:35,  high:80,  city_id:'CT-LUM',    amenities:['wifi','japanese-garden','meditation','restaurant'], coords:point({latitude:27.4690,longitude:83.2755})}
] AS h
MERGE (n:Hotel:Accommodation {id:h.id})
SET n.name=h.name, n.star_rating=h.stars,
    n.price_usd_low=h.low, n.price_usd_high=h.high,
    n.amenities=h.amenities, n.coords=h.coords,
    n.tmp_area_id=h.area_id, n.tmp_city_id=h.city_id, n.tmp_district_id=h.district_id;

// ---- Terai & Border Towns Hotels ----
UNWIND [
  {id:'H-BRT', name:'Hotel Namaskar Biratnagar',      stars:3, low:25,  high:60,  city_id:'CT-BRT', amenities:['wifi','restaurant','ac'], coords:point({latitude:26.4530,longitude:87.2700})},
  {id:'H-JNK', name:'Hotel Manaki Janakpur',          stars:3, low:20,  high:50,  city_id:'CT-JNK', amenities:['wifi','restaurant','ac'], coords:point({latitude:26.7300,longitude:85.9250})},
  {id:'H-NPG', name:'Hotel Siddhartha Nepalgunj',     stars:3, low:20,  high:55,  city_id:'CT-NPG', amenities:['wifi','restaurant','ac'], coords:point({latitude:28.0510,longitude:81.6180})},
  {id:'H-DHG', name:'Hotel Padma Dhangadhi',          stars:3, low:18,  high:45,  city_id:'CT-DHG', amenities:['wifi','restaurant','ac'], coords:point({latitude:28.6840,longitude:80.5840})},
  {id:'H-DHR', name:'Hotel Sandakpur Dharan',         stars:3, low:20,  high:50,  city_id:'CT-DHR', amenities:['wifi','restaurant','ac'], coords:point({latitude:26.8150,longitude:87.2700})},
  {id:'H-HET', name:'Hotel Avocado Hetauda',          stars:3, low:20,  high:50,  city_id:'CT-HET', amenities:['wifi','restaurant','garden'], coords:point({latitude:27.4180,longitude:85.0340})},
  {id:'H-BUT', name:'Hotel Siddhartha Butwal',        stars:3, low:20,  high:50,  city_id:'CT-BUT', amenities:['wifi','restaurant','ac'], coords:point({latitude:27.7010,longitude:83.4490})}
] AS h
MERGE (n:Hotel:Accommodation {id:h.id})
SET n.name=h.name, n.star_rating=h.stars,
    n.price_usd_low=h.low, n.price_usd_high=h.high,
    n.amenities=h.amenities, n.coords=h.coords,
    n.tmp_area_id=h.area_id, n.tmp_city_id=h.city_id;

// ---- Mountain Town & Trek Gateway Hotels ----
UNWIND [
  {id:'H-NMC', name:'Namche Hotel Khumbu',          stars:3, low:30,  high:80,  city_id:'CT-NMC',  amenities:['wifi','restaurant','mountain-view','oxygen'], altitude_m:3440, coords:point({latitude:27.8047,longitude:86.7100})},
  {id:'H-JOM', name:'Hotel Om Home Jomsom',         stars:3, low:25,  high:60,  city_id:'CT-JOM',  amenities:['wifi','restaurant','garden'], altitude_m:2720, coords:point({latitude:28.7828,longitude:83.7397})},
  {id:'H-BES', name:'Hotel Mountain View Besisahar', stars:2, low:12,  high:30, city_id:'CT-BES',  amenities:['wifi','restaurant'], altitude_m:760, coords:point({latitude:28.2360,longitude:84.3825})},
  {id:'H-TNS', name:'Hotel Srinagar Tansen',        stars:3, low:20,  high:45,  city_id:'CT-TNS',  amenities:['wifi','restaurant','heritage-view'], coords:point({latitude:27.8700,longitude:83.5450})},
  {id:'H-BDP', name:'Old Inn Bandipur',              stars:3, low:35,  high:80,  city_id:'CT-BDP',  amenities:['wifi','heritage','organic','restaurant','mountain-view'], coords:point({latitude:27.9370,longitude:84.4105})},
  {id:'H-ILM', name:'Ilam Tea Garden Resort',       stars:3, low:25,  high:55,  city_id:'CT-ILM',  amenities:['wifi','tea-garden','restaurant','organic'], coords:point({latitude:26.9120,longitude:87.9270})},
  {id:'H-JML', name:'Karnali Hotel Jumla',          stars:2, low:10,  high:25,  city_id:'CT-JML',  amenities:['restaurant'], altitude_m:2370, coords:point({latitude:29.2750,longitude:82.1940})},
  {id:'H-BNR', name:'Hotel Surkhet Star',           stars:3, low:15,  high:40,  city_id:'CT-BNR',  amenities:['wifi','restaurant','ac'], coords:point({latitude:28.5990,longitude:81.6360})},
  {id:'H-DRC', name:'Hotel Mahakali Darchula',      stars:2, low:10,  high:25,  city_id:'CT-DRC',  amenities:['restaurant'], coords:point({latitude:29.8510,longitude:80.5510})}
] AS h
MERGE (n:Hotel:Accommodation {id:h.id})
SET n.name=h.name, n.star_rating=h.stars,
    n.price_usd_low=h.low, n.price_usd_high=h.high,
    n.amenities=h.amenities, n.coords=h.coords, n.altitude_m=h.altitude_m,
    n.tmp_area_id=h.area_id, n.tmp_city_id=h.city_id;


// ================================================================
//  SECTION 2: LODGES / TEAHOUSES (62 new)
// ================================================================

// ---- EBC Route Lodges (Lukla → Gorak Shep) ----
UNWIND [
  {id:'LDG-LUK',  name:'Lukla Mountain Lodge',        altitude_m:2860, city_id:'CT-LKL',  price_low:10, price_high:30, has_wifi:true,  has_oxygen:false, meals:true, area_id:'A-KHMB', coords:point({latitude:27.6869,longitude:86.7314})},
  {id:'LDG-PHK',  name:'Phakding Star Lodge',         altitude_m:2610, city_id:'CT-PHK',  price_low:8,  price_high:25, has_wifi:true,  has_oxygen:false, meals:true, area_id:'A-KHMB', coords:point({latitude:27.7444,longitude:86.7131})},
  {id:'LDG-NMC2', name:'Namche Camp de Base',         altitude_m:3440, city_id:'CT-NMC',  price_low:12, price_high:35, has_wifi:true,  has_oxygen:true,  meals:true, area_id:'A-KHMB', coords:point({latitude:27.8047,longitude:86.7100})},
  {id:'LDG-TNG',  name:'Tengboche Rivendell Lodge',   altitude_m:3867, city_id:'CT-TNG',  price_low:10, price_high:30, has_wifi:true,  has_oxygen:true,  meals:true, area_id:'A-KHMB', coords:point({latitude:27.8361,longitude:86.7639})},
  {id:'LDG-DNG2', name:'Dingboche Mountain Lodge',    altitude_m:4410, city_id:'CT-DNG2', price_low:10, price_high:30, has_wifi:true,  has_oxygen:true,  meals:true, area_id:'A-KHMB', coords:point({latitude:27.8922,longitude:86.8308})},
  {id:'LDG-LOB2', name:'Lobuche Pyramid Lodge',       altitude_m:4930, city_id:'CT-LOB',  price_low:12, price_high:35, has_wifi:false, has_oxygen:true,  meals:true, area_id:'A-KHMB', coords:point({latitude:27.9486,longitude:86.8092})},
  {id:'LDG-GRS',  name:'Gorak Shep Snowland Lodge',   altitude_m:5164, city_id:'CT-GRS',  price_low:15, price_high:40, has_wifi:false, has_oxygen:true,  meals:true, area_id:'A-KHMB', coords:point({latitude:27.9817,longitude:86.8292})},
  {id:'LDG-PHR',  name:'Pheriche Valley Lodge',       altitude_m:4371, area_id:'A-KHMB',  price_low:10, price_high:30, has_wifi:true,  has_oxygen:true,  meals:true, coords:point({latitude:27.8950,longitude:86.8200})},
  {id:'LDG-KNJ',  name:'Khumjung Ama Dablam Lodge',   altitude_m:3790, area_id:'A-KHMB',  price_low:10, price_high:30, has_wifi:true,  has_oxygen:true,  meals:true, coords:point({latitude:27.8150,longitude:86.7167})},
  {id:'LDG-CHK',  name:'Chukhung Resort',             altitude_m:4730, area_id:'A-KHMB',  price_low:12, price_high:35, has_wifi:false, has_oxygen:true,  meals:true, coords:point({latitude:27.9011,longitude:86.8608})}
] AS l MERGE (ld:Lodge:Accommodation {id:l.id})
SET ld.name=l.name, ld.altitude_m=l.altitude_m,
    ld.price_usd_low=l.price_low, ld.price_usd_high=l.price_high,
    ld.has_wifi=l.has_wifi, ld.has_oxygen=l.has_oxygen, ld.meals_included=l.meals,
    ld.coords=l.coords,
    ld.tmp_area_id=l.area_id, ld.tmp_city_id=l.city_id;

// ---- Gokyo Valley Lodges ----
UNWIND [
  {id:'LDG-GKY1', name:'Gokyo Namaste Lodge',         altitude_m:4750, area_id:'A-KHMB', price_low:12, price_high:30, has_wifi:false, has_oxygen:true,  meals:true, coords:point({latitude:27.9500,longitude:86.6917})},
  {id:'LDG-GKY2', name:'Gokyo Lake View Lodge',       altitude_m:4750, area_id:'A-KHMB', price_low:15, price_high:35, has_wifi:false, has_oxygen:true,  meals:true, coords:point({latitude:27.9508,longitude:86.6920})},
  {id:'LDG-MCS',  name:'Machhermo Paradise Lodge',    altitude_m:4410, area_id:'A-KHMB', price_low:10, price_high:25, has_wifi:false, has_oxygen:true,  meals:true, coords:point({latitude:27.9167,longitude:86.6833})},
  {id:'LDG-DOL2', name:'Dole Mountain Lodge',         altitude_m:4038, area_id:'A-KHMB', price_low:8,  price_high:22, has_wifi:false, has_oxygen:true,  meals:true, coords:point({latitude:27.8700,longitude:86.7017})}
] AS l MERGE (ld:Lodge:Accommodation {id:l.id})
SET ld.name=l.name, ld.altitude_m=l.altitude_m,
    ld.price_usd_low=l.price_low, ld.price_usd_high=l.price_high,
    ld.has_wifi=l.has_wifi, ld.has_oxygen=l.has_oxygen, ld.meals_included=l.meals,
    ld.coords=l.coords,
    ld.tmp_area_id=l.area_id;

// ---- ABC Route Lodges ----
UNWIND [
  {id:'LDG-NYP',  name:'Nayapul Lakeside Lodge',      altitude_m:1070, city_id:'CT-NYP',  price_low:6,  price_high:18, has_wifi:true,  has_oxygen:false, meals:true, area_id:'A-ANAP', coords:point({latitude:28.2950,longitude:83.7150})},
  {id:'LDG-GHN',  name:'Ghandruk Himalaya Lodge',     altitude_m:1940, city_id:'CT-GHN',  price_low:8,  price_high:22, has_wifi:true,  has_oxygen:false, meals:true, area_id:'A-ANAP', coords:point({latitude:28.3733,longitude:83.8058})},
  {id:'LDG-CHM',  name:'Chhomrong Guest House',       altitude_m:2170, city_id:'CT-CHM',  price_low:8,  price_high:22, has_wifi:true,  has_oxygen:false, meals:true, area_id:'A-ANAP', coords:point({latitude:28.3850,longitude:83.8450})},
  {id:'LDG-BMB',  name:'Bamboo Paradise Lodge',       altitude_m:2310, area_id:'A-ANAP',  price_low:6,  price_high:18, has_wifi:false, has_oxygen:false, meals:true, coords:point({latitude:28.4071,longitude:83.8353})},
  {id:'LDG-DRL',  name:'Deurali Mountain Lodge',      altitude_m:3230, area_id:'A-ANAP',  price_low:8,  price_high:22, has_wifi:false, has_oxygen:true,  meals:true, coords:point({latitude:28.4453,longitude:83.8458})},
  {id:'LDG-MBC',  name:'MBC Alpine Lodge',            altitude_m:3700, area_id:'A-ANAP',  price_low:10, price_high:28, has_wifi:false, has_oxygen:true,  meals:true, coords:point({latitude:28.4852,longitude:83.8585})},
  {id:'LDG-ABC',  name:'ABC Annapurna Lodge',         altitude_m:4130, area_id:'A-ANAP',  price_low:12, price_high:30, has_wifi:false, has_oxygen:true,  meals:true, note:'Highest lodge on ABC route', coords:point({latitude:28.5307,longitude:83.8776})},
  {id:'LDG-SIN',  name:'Sinuwa View Lodge',           altitude_m:2340, area_id:'A-ANAP',  price_low:6,  price_high:18, has_wifi:false, has_oxygen:false, meals:true, coords:point({latitude:28.3975,longitude:83.8387})}
] AS l MERGE (ld:Lodge:Accommodation {id:l.id})
SET ld.name=l.name, ld.altitude_m=l.altitude_m,
    ld.price_usd_low=l.price_low, ld.price_usd_high=l.price_high,
    ld.has_wifi=l.has_wifi, ld.has_oxygen=l.has_oxygen, ld.meals_included=l.meals,
    ld.note=l.note, ld.coords=l.coords,
    ld.tmp_area_id=l.area_id, ld.tmp_city_id=l.city_id;

// ---- Annapurna Circuit Lodges ----
UNWIND [
  {id:'LDG-TAL',  name:'Tal Village Lodge',           altitude_m:1700, area_id:'A-ANAP', price_low:5, price_high:15, has_wifi:false, has_oxygen:false, meals:true, coords:point({latitude:28.3897,longitude:84.3200})},
  {id:'LDG-DRP',  name:'Dharapani Sherpa Lodge',      altitude_m:1920, area_id:'A-ANAP', price_low:5, price_high:15, has_wifi:false, has_oxygen:false, meals:true, coords:point({latitude:28.4367,longitude:84.3100})},
  {id:'LDG-CHA',  name:'Chame Dragon Hotel',          altitude_m:2670, city_id:'CT-CHA', price_low:8, price_high:22, has_wifi:true,  has_oxygen:false, meals:true, area_id:'A-ANAP', coords:point({latitude:28.5539,longitude:84.2381})},
  {id:'LDG-PIS',  name:'Pisang Annapurna Lodge',      altitude_m:3200, city_id:'CT-PIS', price_low:8, price_high:22, has_wifi:false, has_oxygen:false, meals:true, area_id:'A-ANAP', coords:point({latitude:28.6292,longitude:84.1581})},
  {id:'LDG-MAN2', name:'Manang Yeti Lodge',           altitude_m:3540, city_id:'CT-MAN', price_low:10, price_high:28, has_wifi:true,  has_oxygen:true,  meals:true, area_id:'A-ANAP', coords:point({latitude:28.6658,longitude:84.0206})},
  {id:'LDG-THO',  name:'Thorong Phedi High Camp',     altitude_m:4525, city_id:'CT-THO', price_low:12, price_high:30, has_wifi:false, has_oxygen:true,  meals:true, note:'Last stop before Thorong La', area_id:'A-ANAP', coords:point({latitude:28.7808,longitude:83.9250})},
  {id:'LDG-MUK2', name:'Muktinath Mountain View Lodge', altitude_m:3710, city_id:'CT-MUK', price_low:10, price_high:28, has_wifi:true, has_oxygen:true, meals:true, area_id:'A-ANAP', coords:point({latitude:28.8133,longitude:83.8667})},
  {id:'LDG-MAR',  name:'Marpha Paradise Guest House', altitude_m:2670, city_id:'CT-MAR', price_low:8, price_high:22, has_wifi:true,  has_oxygen:false, meals:true, note:'Famous apple brandy', area_id:'A-ANAP', coords:point({latitude:28.7531,longitude:83.6831})},
  {id:'LDG-KAG',  name:'Kagbeni Red House Lodge',     altitude_m:2810, city_id:'CT-KAG', price_low:8, price_high:22, has_wifi:true,  has_oxygen:false, meals:true, area_id:'A-ANAP', coords:point({latitude:28.8342,longitude:83.7803})},
  {id:'LDG-LTM',  name:'Letdar Mountain Lodge',       altitude_m:4200, area_id:'A-ANAP', price_low:10, price_high:25, has_wifi:false, has_oxygen:true,  meals:true, coords:point({latitude:28.7167,longitude:83.9500})},
  {id:'LDG-BRG2', name:'Braga Yak Lodge',             altitude_m:3439, area_id:'A-ANAP', price_low:8,  price_high:20, has_wifi:false, has_oxygen:false, meals:true, note:'Near Braga Monastery', coords:point({latitude:28.6700,longitude:84.0583})}
] AS l MERGE (ld:Lodge:Accommodation {id:l.id})
SET ld.name=l.name, ld.altitude_m=l.altitude_m,
    ld.price_usd_low=l.price_low, ld.price_usd_high=l.price_high,
    ld.has_wifi=l.has_wifi, ld.has_oxygen=l.has_oxygen, ld.meals_included=l.meals,
    ld.note=l.note, ld.coords=l.coords,
    ld.tmp_area_id=l.area_id, ld.tmp_city_id=l.city_id;

// ---- Langtang Route Lodges ----
UNWIND [
  {id:'LDG-SYB',  name:'Syabrubesi Tibetan Hotel',    altitude_m:1460, city_id:'CT-SYB', price_low:6, price_high:18, has_wifi:true,  has_oxygen:false, meals:true, area_id:'A-LANG', coords:point({latitude:28.1636,longitude:85.3364})},
  {id:'LDG-LAM',  name:'Lama Hotel Lodge',            altitude_m:2480, area_id:'A-LANG', price_low:6, price_high:15, has_wifi:false, has_oxygen:false, meals:true, coords:point({latitude:28.1868,longitude:85.3682})},
  {id:'LDG-LNG',  name:'Langtang View Lodge',         altitude_m:3430, city_id:'CT-LNG', price_low:8, price_high:20, has_wifi:false, has_oxygen:true,  meals:true, area_id:'A-LANG', coords:point({latitude:28.2100,longitude:85.5200})},
  {id:'LDG-KYG2', name:'Kyanjin Cheese Factory Lodge', altitude_m:3870, city_id:'CT-KYG', price_low:10, price_high:25, has_wifi:false, has_oxygen:true, meals:true, note:'Near famous yak cheese factory', area_id:'A-LANG', coords:point({latitude:28.2103,longitude:85.5711})},
  {id:'LDG-RMC',  name:'Rimche Guest House',          altitude_m:2400, area_id:'A-LANG', price_low:5, price_high:14, has_wifi:false, has_oxygen:false, meals:true, coords:point({latitude:28.1900,longitude:85.3800})}
] AS l MERGE (ld:Lodge:Accommodation {id:l.id})
SET ld.name=l.name, ld.altitude_m=l.altitude_m,
    ld.price_usd_low=l.price_low, ld.price_usd_high=l.price_high,
    ld.has_wifi=l.has_wifi, ld.has_oxygen=l.has_oxygen, ld.meals_included=l.meals,
    ld.note=l.note, ld.coords=l.coords,
    ld.tmp_area_id=l.area_id, ld.tmp_city_id=l.city_id;

// ---- Manaslu Circuit Lodges ----
UNWIND [
  {id:'LDG-SLR',  name:'Soti Khola Lodge',            altitude_m:710,  area_id:'A-MANA', price_low:5, price_high:12, has_wifi:false, has_oxygen:false, meals:true, coords:point({latitude:28.3333,longitude:84.8333})},
  {id:'LDG-JGT',  name:'Jagat Guest House',           altitude_m:1410, area_id:'A-MANA', price_low:5, price_high:12, has_wifi:false, has_oxygen:false, meals:true, coords:point({latitude:28.3833,longitude:84.7833})},
  {id:'LDG-DNG3', name:'Deng Valley Lodge',           altitude_m:1860, area_id:'A-MANA', price_low:5, price_high:12, has_wifi:false, has_oxygen:false, meals:true, coords:point({latitude:28.4200,longitude:84.7333})},
  {id:'LDG-NMR',  name:'Namrung Mountain Lodge',      altitude_m:2630, area_id:'A-MANA', price_low:6, price_high:15, has_wifi:false, has_oxygen:false, meals:true, coords:point({latitude:28.5000,longitude:84.7000})},
  {id:'LDG-SMG',  name:'Samagaun Valley Lodge',       altitude_m:3530, area_id:'A-MANA', price_low:8, price_high:22, has_wifi:false, has_oxygen:true,  meals:true, note:'Base for Manaslu BC side trip', coords:point({latitude:28.5833,longitude:84.6333})},
  {id:'LDG-LRK',  name:'Larkya Phedi Camp Lodge',     altitude_m:4460, area_id:'A-MANA', price_low:10, price_high:25, has_wifi:false, has_oxygen:true, meals:true, note:'Last stop before Larkya La', coords:point({latitude:28.6333,longitude:84.6000})},
  {id:'LDG-BHM',  name:'Bimthang Riverside Lodge',    altitude_m:3720, area_id:'A-MANA', price_low:8, price_high:20, has_wifi:false, has_oxygen:true,  meals:true, coords:point({latitude:28.6833,longitude:84.4167})}
] AS l MERGE (ld:Lodge:Accommodation {id:l.id})
SET ld.name=l.name, ld.altitude_m=l.altitude_m,
    ld.price_usd_low=l.price_low, ld.price_usd_high=l.price_high,
    ld.has_wifi=l.has_wifi, ld.has_oxygen=l.has_oxygen, ld.meals_included=l.meals,
    ld.note=l.note, ld.coords=l.coords,
    ld.tmp_area_id=l.area_id;

// ---- Upper Mustang Lodges ----
UNWIND [
  {id:'LDG-LMT',  name:'Lo Manthang Royal Guest House', altitude_m:3840, area_id:'A-LMNP', price_low:15, price_high:40, has_wifi:true,  has_oxygen:true,  meals:true, note:'Inside the walled city', coords:point({latitude:29.1796,longitude:83.9583})},
  {id:'LDG-TSA',  name:'Tsarang Heritage Lodge',      altitude_m:3560, area_id:'A-UMST', price_low:10, price_high:30, has_wifi:false, has_oxygen:true,  meals:true, coords:point({latitude:29.0833,longitude:83.9500})},
  {id:'LDG-GHM',  name:'Ghami Mountain Lodge',        altitude_m:3520, area_id:'A-UMST', price_low:8,  price_high:22, has_wifi:false, has_oxygen:false, meals:true, coords:point({latitude:29.0500,longitude:83.8833})},
  {id:'LDG-SYG2', name:'Syangboche Heritage Lodge',   altitude_m:3800, area_id:'A-UMST', price_low:10, price_high:25, has_wifi:false, has_oxygen:true,  meals:true, coords:point({latitude:29.1000,longitude:83.9167})}
] AS l MERGE (ld:Lodge:Accommodation {id:l.id})
SET ld.name=l.name, ld.altitude_m=l.altitude_m,
    ld.price_usd_low=l.price_low, ld.price_usd_high=l.price_high,
    ld.has_wifi=l.has_wifi, ld.has_oxygen=l.has_oxygen, ld.meals_included=l.meals,
    ld.note=l.note, ld.coords=l.coords,
    ld.tmp_area_id=l.area_id;

// ---- Upper Dolpo / Karnali Lodges ----
UNWIND [
  {id:'LDG-DPN',  name:'Dunai Guest House',           altitude_m:2140, city_id:'CT-DPN', price_low:5, price_high:12, has_wifi:false, has_oxygen:false, meals:true, area_id:'A-DOLP', coords:point({latitude:28.9500,longitude:82.8833})},
  {id:'LDG-RNP',  name:'Ringmo Phoksundo Lodge',      altitude_m:3611, area_id:'A-DOLP', price_low:8, price_high:20, has_wifi:false, has_oxygen:true,  meals:true, note:'Near Phoksundo Lake', coords:point({latitude:29.1970,longitude:82.9430})},
  {id:'LDG-JML',  name:'Jumla Karnali Lodge',         altitude_m:2370, city_id:'CT-JML', price_low:5, price_high:12, has_wifi:false, has_oxygen:false, meals:true, coords:point({latitude:29.2750,longitude:82.1940})},
  {id:'LDG-RRA',  name:'Rara Lake View Lodge',        altitude_m:2990, area_id:'A-DOLP', price_low:6, price_high:15, has_wifi:false, has_oxygen:false, meals:true, note:'Near Rara National Park', coords:point({latitude:29.5333,longitude:82.0833})}
] AS l MERGE (ld:Lodge:Accommodation {id:l.id})
SET ld.name=l.name, ld.altitude_m=l.altitude_m,
    ld.price_usd_low=l.price_low, ld.price_usd_high=l.price_high,
    ld.has_wifi=l.has_wifi, ld.has_oxygen=l.has_oxygen, ld.meals_included=l.meals,
    ld.note=l.note, ld.coords=l.coords,
    ld.tmp_area_id=l.area_id, ld.tmp_city_id=l.city_id;

// ---- Poon Hill / Ghorepani Lodges ----
UNWIND [
  {id:'LDG-GHP',  name:'Ghorepani Poon Hill Lodge',   altitude_m:2874, area_id:'A-ANAP', price_low:8, price_high:22, has_wifi:true,  has_oxygen:false, meals:true, note:'Start for pre-dawn Poon Hill hike', coords:point({latitude:28.3983,longitude:83.6983})},
  {id:'LDG-ULL',  name:'Ulleri Himalaya Lodge',        altitude_m:2070, area_id:'A-ANAP', price_low:5, price_high:15, has_wifi:false, has_oxygen:false, meals:true, coords:point({latitude:28.3600,longitude:83.7117})},
  {id:'LDG-HIL',  name:'Hile Mountain Lodge',          altitude_m:1490, area_id:'A-ANAP', price_low:5, price_high:12, has_wifi:false, has_oxygen:false, meals:true, coords:point({latitude:28.3417,longitude:83.7083})}
] AS l MERGE (ld:Lodge:Accommodation {id:l.id})
SET ld.name=l.name, ld.altitude_m=l.altitude_m,
    ld.price_usd_low=l.price_low, ld.price_usd_high=l.price_high,
    ld.has_wifi=l.has_wifi, ld.has_oxygen=l.has_oxygen, ld.meals_included=l.meals,
    ld.note=l.note, ld.coords=l.coords,
    ld.tmp_area_id=l.area_id;

// ---- Helambu Route Lodges ----
UNWIND [
  {id:'LDG-CHT2', name:'Chisopani Hill Lodge',        altitude_m:2194, area_id:'A-HMBU', price_low:5, price_high:14, has_wifi:false, has_oxygen:false, meals:true, coords:point({latitude:27.7917,longitude:85.4167})},
  {id:'LDG-KTJ',  name:'Kutumsang Tamang Lodge',      altitude_m:2470, area_id:'A-HMBU', price_low:5, price_high:14, has_wifi:false, has_oxygen:false, meals:true, coords:point({latitude:27.8333,longitude:85.4667})},
  {id:'LDG-THR',  name:'Tharepati Mountain Lodge',    altitude_m:3490, area_id:'A-HMBU', price_low:6, price_high:15, has_wifi:false, has_oxygen:false, meals:true, coords:point({latitude:27.9000,longitude:85.4833})},
  {id:'LDG-MLC',  name:'Melamchi Gaon Lodge',         altitude_m:2530, area_id:'A-HMBU', price_low:5, price_high:14, has_wifi:false, has_oxygen:false, meals:true, coords:point({latitude:27.9167,longitude:85.5333})},
  {id:'LDG-TRK',  name:'Tarke Ghyang Sherpa Lodge',   altitude_m:2590, area_id:'A-HMBU', price_low:6, price_high:15, has_wifi:false, has_oxygen:false, meals:true, note:'Historic Sherpa monastery', coords:point({latitude:27.9333,longitude:85.5500})}
] AS l MERGE (ld:Lodge:Accommodation {id:l.id})
SET ld.name=l.name, ld.altitude_m=l.altitude_m,
    ld.price_usd_low=l.price_low, ld.price_usd_high=l.price_high,
    ld.has_wifi=l.has_wifi, ld.has_oxygen=l.has_oxygen, ld.meals_included=l.meals,
    ld.note=l.note, ld.coords=l.coords,
    ld.tmp_area_id=l.area_id;

// ---- Kanchenjunga Route Lodges ----
UNWIND [
  {id:'LDG-TPL',  name:'Taplejung Base Lodge',        altitude_m:1820, city_id:'CT-TAP', price_low:5, price_high:12, has_wifi:true,  has_oxygen:false, meals:true, coords:point({latitude:27.3508,longitude:87.6697})},
  {id:'LDG-GNS',  name:'Ghunsa Valley Lodge',         altitude_m:3430, district_id:'D-TAP', price_low:6, price_high:15, has_wifi:false, has_oxygen:false, meals:true, coords:point({latitude:27.5667,longitude:87.9167})},
  {id:'LDG-KBC',  name:'Kanchenjunga BC Lodge',       altitude_m:5143, district_id:'D-TAP', price_low:10, price_high:25, has_wifi:false, has_oxygen:true, meals:true, note:'Highest lodge on KBC route', coords:point({latitude:27.6667,longitude:88.0500})}
] AS l MERGE (ld:Lodge:Accommodation {id:l.id})
SET ld.name=l.name, ld.altitude_m=l.altitude_m,
    ld.price_usd_low=l.price_low, ld.price_usd_high=l.price_high,
    ld.has_wifi=l.has_wifi, ld.has_oxygen=l.has_oxygen, ld.meals_included=l.meals,
    ld.note=l.note, ld.coords=l.coords,
    ld.tmp_area_id=l.area_id, ld.tmp_city_id=l.city_id, ld.tmp_district_id=l.district_id;


// ================================================================
//  SECTION 3: HOMESTAYS (22 new)
// ================================================================

UNWIND [
  // Kathmandu Valley
  {id:'HMS-PTN',  name:'Patan Newari Heritage Stay',   city_id:'CT-PAT',  focus:'Newari architecture & culture', price_low:30, price_high:60, meals:true, coords:point({latitude:27.6730,longitude:85.3260})},
  {id:'HMS-BKT',  name:'Bhaktapur Pottery Square Stay', area_id:'A-BKSQ', focus:'Pottery & Newari cuisine',     price_low:25, price_high:50, meals:true, coords:point({latitude:27.6718,longitude:85.4290})},

  // Pokhara / Gandaki
  {id:'HMS-GHN',  name:'Ghandruk Gurung Homestay',    city_id:'CT-GHN',  focus:'Gurung culture & organic food', price_low:20, price_high:40, meals:true, altitude_m:1940, coords:point({latitude:28.3740,longitude:83.8065})},
  {id:'HMS-LWN',  name:'Lwang Eco Homestay',          district_id:'D-KAS', focus:'Gurung tea village',          price_low:18, price_high:35, meals:true, coords:point({latitude:28.2800,longitude:84.0200})},
  {id:'HMS-BDP',  name:'Bandipur Newari Homestay',    city_id:'CT-BDP',  focus:'Heritage & hilltop life',       price_low:25, price_high:50, meals:true, coords:point({latitude:27.9370,longitude:84.4110})},
  {id:'HMS-TAT',  name:'Tatopani Hot Spring Stay',    city_id:'CT-TAT',  focus:'Hot springs & Thakali food',    price_low:15, price_high:30, meals:true, coords:point({latitude:28.4970,longitude:83.6490})},

  // Koshi / Eastern
  {id:'HMS-ILM',  name:'Ilam Tea Village Homestay',   city_id:'CT-ILM',  focus:'Tea plantations & Limbu culture', price_low:15, price_high:30, meals:true, coords:point({latitude:26.9120,longitude:87.9280})},
  {id:'HMS-PHD',  name:'Phidim Limbu Homestay',       district_id:'D-PAN', focus:'Limbu culture & Milke Danda views', price_low:12, price_high:25, meals:true, coords:point({latitude:27.1500,longitude:87.7600})},
  {id:'HMS-KHT',  name:'Khotang Rai Homestay',        district_id:'D-KHT', focus:'Rai tribal culture',          price_low:10, price_high:20, meals:true, coords:point({latitude:27.0170,longitude:86.8340})},

  // Lumbini / Terai
  {id:'HMS-TLW',  name:'Taulihawa Tharu Homestay',    city_id:'CT-TLW',  focus:'Tharu culture & Kapilvastu heritage', price_low:12, price_high:25, meals:true, coords:point({latitude:27.5510,longitude:83.0680})},
  {id:'HMS-CHT',  name:'Chitwan Tharu Village Stay',  city_id:'CT-SWR',  focus:'Tharu stick dance & organic farming', price_low:18, price_high:35, meals:true, coords:point({latitude:27.5860,longitude:84.4980})},
  {id:'HMS-BRD',  name:'Bardiya Tharu Community Stay', district_id:'D-BRD', focus:'Tharu culture & tiger safari', price_low:15, price_high:30, meals:true, coords:point({latitude:28.4333,longitude:81.3333})},

  // Karnali / Far West
  {id:'HMS-JML',  name:'Jumla Bazaar Homestay',       city_id:'CT-JML',  focus:'Karnali cuisine & apple orchards', price_low:8, price_high:18, meals:true, altitude_m:2370, coords:point({latitude:29.2750,longitude:82.1940})},
  {id:'HMS-SMK',  name:'Simikot Lama Homestay',       city_id:'CT-SMK',  focus:'Humla culture & pilgrimage',    price_low:8,  price_high:18, meals:true, altitude_m:2910, coords:point({latitude:29.9685,longitude:81.8190})},

  // Helambu / Bagmati
  {id:'HMS-HLB',  name:'Helambu Tamang Homestay',     area_id:'A-HMBU',  focus:'Tamang culture & views',        price_low:15, price_high:30, meals:true, coords:point({latitude:27.9000,longitude:85.5000})},
  {id:'HMS-DUL',  name:'Dhulikhel Farmstay',          city_id:'CT-DUL',  focus:'Organic farming & Himalayan views', price_low:30, price_high:60, meals:true, coords:point({latitude:27.6200,longitude:85.5540})},
  {id:'HMS-PNT',  name:'Panauti Heritage Homestay',   city_id:'CT-PAN',  focus:'Newari medieval town',          price_low:20, price_high:40, meals:true, coords:point({latitude:27.5850,longitude:85.5160})},

  // Khumbu
  {id:'HMS-PHK',  name:'Phakding Sherpa Homestay',    city_id:'CT-PHK',  focus:'Sherpa culture & monastery visits', price_low:15, price_high:30, meals:true, altitude_m:2610, coords:point({latitude:27.7447,longitude:86.7135})},
  {id:'HMS-NMC',  name:'Namche Sherpa House',         city_id:'CT-NMC',  focus:'Sherpa heritage & yak cheese',  price_low:20, price_high:45, meals:true, altitude_m:3440, coords:point({latitude:27.8050,longitude:86.7105})},

  // Manang
  {id:'HMS-MAN',  name:'Manang Gurung Homestay',      city_id:'CT-MAN',  focus:'Manangba culture & apple farming', price_low:12, price_high:25, meals:true, altitude_m:3540, coords:point({latitude:28.6660,longitude:84.0210})},

  // Mustang
  {id:'HMS-KAG',  name:'Kagbeni Thakali Homestay',    city_id:'CT-KAG',  focus:'Thakali cuisine & mud architecture', price_low:12, price_high:28, meals:true, altitude_m:2810, coords:point({latitude:28.8345,longitude:83.7810})},
  {id:'HMS-MAR',  name:'Marpha Apple House Homestay',  city_id:'CT-MAR',  focus:'Apple products & Thakali food', price_low:12, price_high:28, meals:true, altitude_m:2670, coords:point({latitude:28.7535,longitude:83.6835})}
] AS h MERGE (hs:Homestay:Accommodation {id:h.id})
SET hs.name=h.name, hs.focus=h.focus,
    hs.price_usd_low=h.price_low, hs.price_usd_high=h.price_high,
    hs.meals_included=h.meals, hs.altitude_m=h.altitude_m,
    hs.coords=h.coords,
    hs.tmp_area_id=h.area_id, hs.tmp_city_id=h.city_id, hs.tmp_district_id=h.district_id;


// ================================================================
//  SECTION 4: HOSTELS & GUESTHOUSES (12 new)
// ================================================================

UNWIND [
  // Kathmandu
  {id:'HOS-YER', name:'Yer Kathmandu Hostel',          price_low:6,  price_high:15, dorm_beds:8,  city_id:'CT-KTM', area_id:'A-THAM', amenities:['wifi','lounge','kitchen','lockers'], coords:point({latitude:27.7147,longitude:85.3118})},
  {id:'HOS-GIN', name:'Ginger Hostel Kathmandu',       price_low:7,  price_high:18, dorm_beds:6,  city_id:'CT-KTM', area_id:'A-THAM', amenities:['wifi','bar','rooftop','lockers'], coords:point({latitude:27.7152,longitude:85.3128})},
  {id:'HOS-OCS', name:'Oca Hostel Thamel',             price_low:5,  price_high:12, dorm_beds:10, city_id:'CT-KTM', area_id:'A-THAM', amenities:['wifi','lounge','kitchen'], coords:point({latitude:27.7155,longitude:85.3105})},
  {id:'HOS-BKT', name:'Backpackers Bhaktapur',         price_low:5,  price_high:12, dorm_beds:8,  area_id:'A-BKSQ',  amenities:['wifi','rooftop','kitchen'], coords:point({latitude:27.6720,longitude:85.4278})},

  // Pokhara
  {id:'HOS-PLK', name:'Zostel Pokhara',                price_low:5,  price_high:14, dorm_beds:8,  area_id:'A-LKSD', amenities:['wifi','lounge','bar','kitchen','lake-view'], coords:point({latitude:28.2100,longitude:83.9555})},
  {id:'HOS-FNC', name:'Funky Monkey Hostel Pokhara',   price_low:6,  price_high:16, dorm_beds:6,  area_id:'A-LKSD', amenities:['wifi','bar','pool','hammocks'], coords:point({latitude:28.2090,longitude:83.9570})},

  // Other cities
  {id:'HOS-BRT', name:'Biratnagar Backpackers',        price_low:4,  price_high:10, dorm_beds:8,  city_id:'CT-BRT', amenities:['wifi','kitchen'], coords:point({latitude:26.4528,longitude:87.2715})},
  {id:'HOS-CHT', name:'Sauraha Jungle Hostel',         price_low:5,  price_high:12, dorm_beds:8,  city_id:'CT-SWR', amenities:['wifi','garden','hammocks'], coords:point({latitude:27.5850,longitude:84.4975})}
] AS h MERGE (hs:Hostel:Accommodation {id:h.id})
SET hs.name=h.name, hs.dorm_beds=h.dorm_beds,
    hs.price_usd_low=h.price_low, hs.price_usd_high=h.price_high,
    hs.amenities=h.amenities, hs.coords=h.coords,
    hs.tmp_area_id=h.area_id, hs.tmp_city_id=h.city_id;

UNWIND [
  {id:'GH-FRK', name:'Freak Street Guest House',  price_low:8, price_high:25, area_id:'A-DBSQ', city_id:'CT-KTM', amenities:['wifi','heritage','rooftop'], coords:point({latitude:27.7040,longitude:85.3080})},
  {id:'GH-PTN', name:'Patan Guest House',          price_low:10, price_high:30, city_id:'CT-PAT', amenities:['wifi','heritage','garden'], coords:point({latitude:27.6725,longitude:85.3260})},
  {id:'GH-JIR', name:'Jiri Hill Guest House',      price_low:5, price_high:15, city_id:'CT-JIR', amenities:['wifi','restaurant'], coords:point({latitude:27.6320,longitude:86.2310})},
  {id:'GH-SYB', name:'Syabrubesi Mountain Guest House', price_low:6, price_high:16, city_id:'CT-SYB', amenities:['wifi','restaurant'], coords:point({latitude:28.1640,longitude:85.3370})}
] AS g MERGE (gh:Guesthouse:Accommodation {id:g.id})
SET gh.name=g.name,
    gh.price_usd_low=g.price_low, gh.price_usd_high=g.price_high,
    gh.amenities=g.amenities, gh.coords=g.coords,
    gh.tmp_area_id=g.area_id, gh.tmp_city_id=g.city_id;


// ================================================================
//  SECTION 5: CAMPING & GLAMPING SITES (10 new)
// ================================================================

UNWIND [
  {id:'CMP-EBC',  name:'EBC Base Camp Site',           altitude_m:5364, area_id:'A-KHMB', type:'Expedition', price_low:0,  price_high:0,  note:'No lodge; tent camping only at EBC', seasonal:'Mar-May, Sep-Nov', coords:point({latitude:28.0025,longitude:86.8528})},
  {id:'CMP-ABC',  name:'Annapurna BC Camping Ground',  altitude_m:4130, area_id:'A-ANAP', type:'Trekking',   price_low:0,  price_high:0,  note:'Supplementary to lodge area', seasonal:'Mar-May, Sep-Nov', coords:point({latitude:28.5310,longitude:83.8780})},
  {id:'CMP-TLC',  name:'Tilicho Lake Camp',            altitude_m:4919, area_id:'A-ANAP', type:'Trekking',   price_low:0,  price_high:0,  note:'No permanent lodge', seasonal:'Apr-Oct', coords:point({latitude:28.6840,longitude:83.8510})},
  {id:'CMP-MAK',  name:'Makalu Base Camp',             altitude_m:4870, district_id:'D-SNK', type:'Expedition', price_low:0, price_high:0, seasonal:'Mar-May, Sep-Nov', coords:point({latitude:27.8600,longitude:87.0833})},
  {id:'CMP-KBC',  name:'Kanchenjunga BC Campsite',     altitude_m:5143, district_id:'D-TAP', type:'Expedition', price_low:0, price_high:0, seasonal:'Mar-May, Sep-Nov', coords:point({latitude:27.6670,longitude:88.0500})},
  {id:'CMP-PHK',  name:'Shey Phoksundo Lakeside Camp', altitude_m:3611, area_id:'A-DOLP', type:'Trekking',   price_low:0,  price_high:0,  seasonal:'Apr-Oct', coords:point({latitude:29.1975,longitude:82.9435})},
  // Glamping
  {id:'CMP-GLM1', name:'Himalayan Glamping Nagarkot',  city_id:'CT-NAG',    type:'Glamping', price_low:80, price_high:200, amenities:['wifi','restaurant','mountain-view','hot-shower'], coords:point({latitude:27.7153,longitude:85.5199})},
  {id:'CMP-GLM2', name:'Riverside Glamping Chitwan',   district_id:'D-CHT', type:'Glamping', price_low:60, price_high:150, amenities:['wifi','safari','campfire','organic-food'], coords:point({latitude:27.5840,longitude:84.4970})},
  {id:'CMP-GLM3', name:'Lakeside Glamping Pokhara',    area_id:'A-LKSD',    type:'Glamping', price_low:50, price_high:130, amenities:['wifi','lake-access','campfire','yoga'], coords:point({latitude:28.2060,longitude:83.9535})},
  {id:'CMP-GLM4', name:'Sarangkot Sunrise Camp',       area_id:'A-SARK',    type:'Glamping', price_low:45, price_high:110, amenities:['wifi','mountain-view','campfire','telescope'], coords:point({latitude:28.2440,longitude:83.9470})}
] AS c MERGE (cs:Campsite:Accommodation {id:c.id})
SET cs.name=c.name, cs.altitude_m=c.altitude_m, cs.type=c.type,
    cs.price_usd_low=c.price_low, cs.price_usd_high=c.price_high,
    cs.amenities=c.amenities, cs.note=c.note, cs.seasonal=c.seasonal,
    cs.coords=c.coords,
    cs.tmp_area_id=c.area_id, cs.tmp_city_id=c.city_id, cs.tmp_district_id=c.district_id;


// ================================================================
//  SECTION 6: RESOLVE LOCATION EDGES
//  Wire all new accommodations to their geographic parents
// ================================================================

// --- Hotels: area_id ---
MATCH (h:Hotel) WHERE h.tmp_area_id IS NOT NULL
MATCH (a:Area {id: h.tmp_area_id})
MERGE (h)-[:LOCATED_IN]->(a)
WITH h SET h.tmp_area_id = null;

// --- Hotels: city_id ---
MATCH (h:Hotel) WHERE h.tmp_city_id IS NOT NULL
MATCH (c:City {id: h.tmp_city_id})
MERGE (h)-[:LOCATED_IN]->(c)
WITH h SET h.tmp_city_id = null;

// --- Hotels: district_id ---
MATCH (h:Hotel) WHERE h.tmp_district_id IS NOT NULL
MATCH (d:District {id: h.tmp_district_id})
MERGE (h)-[:LOCATED_IN]->(d)
WITH h SET h.tmp_district_id = null;

// --- Resorts (from 03 — resolve their tmp_* too) ---
MATCH (r:Resort) WHERE r.tmp_area_id IS NOT NULL
MATCH (a:Area {id: r.tmp_area_id})
MERGE (r)-[:LOCATED_IN]->(a)
WITH r SET r.tmp_area_id = null;

MATCH (r:Resort) WHERE r.tmp_district_id IS NOT NULL
MATCH (d:District {id: r.tmp_district_id})
MERGE (r)-[:LOCATED_IN]->(d)
WITH r SET r.tmp_district_id = null;

// --- Lodges: area_id ---
MATCH (l:Lodge) WHERE l.tmp_area_id IS NOT NULL
MATCH (a:Area {id: l.tmp_area_id})
MERGE (l)-[:LOCATED_IN]->(a)
WITH l SET l.tmp_area_id = null;

// --- Lodges: city_id ---
MATCH (l:Lodge) WHERE l.tmp_city_id IS NOT NULL
MATCH (c:City {id: l.tmp_city_id})
MERGE (l)-[:LOCATED_IN]->(c)
WITH l SET l.tmp_city_id = null;

// --- Lodges: district_id ---
MATCH (l:Lodge) WHERE l.tmp_district_id IS NOT NULL
MATCH (d:District {id: l.tmp_district_id})
MERGE (l)-[:LOCATED_IN]->(d)
WITH l SET l.tmp_district_id = null;

// --- Homestays: area_id ---
MATCH (hs:Homestay) WHERE hs.tmp_area_id IS NOT NULL
MATCH (a:Area {id: hs.tmp_area_id})
MERGE (hs)-[:LOCATED_IN]->(a)
WITH hs SET hs.tmp_area_id = null;

// --- Homestays: city_id ---
MATCH (hs:Homestay) WHERE hs.tmp_city_id IS NOT NULL
MATCH (c:City {id: hs.tmp_city_id})
MERGE (hs)-[:LOCATED_IN]->(c)
WITH hs SET hs.tmp_city_id = null;

// --- Homestays: district_id ---
MATCH (hs:Homestay) WHERE hs.tmp_district_id IS NOT NULL
MATCH (d:District {id: hs.tmp_district_id})
MERGE (hs)-[:LOCATED_IN]->(d)
WITH hs SET hs.tmp_district_id = null;

// --- Hostels: area_id ---
MATCH (ho:Hostel) WHERE ho.tmp_area_id IS NOT NULL
MATCH (a:Area {id: ho.tmp_area_id})
MERGE (ho)-[:LOCATED_IN]->(a)
WITH ho SET ho.tmp_area_id = null;

// --- Hostels: city_id ---
MATCH (ho:Hostel) WHERE ho.tmp_city_id IS NOT NULL
MATCH (c:City {id: ho.tmp_city_id})
MERGE (ho)-[:LOCATED_IN]->(c)
WITH ho SET ho.tmp_city_id = null;

// --- Guesthouses: area_id ---
MATCH (gh:Guesthouse) WHERE gh.tmp_area_id IS NOT NULL
MATCH (a:Area {id: gh.tmp_area_id})
MERGE (gh)-[:LOCATED_IN]->(a)
WITH gh SET gh.tmp_area_id = null;

// --- Guesthouses: city_id ---
MATCH (gh:Guesthouse) WHERE gh.tmp_city_id IS NOT NULL
MATCH (c:City {id: gh.tmp_city_id})
MERGE (gh)-[:LOCATED_IN]->(c)
WITH gh SET gh.tmp_city_id = null;

// --- Campsites: area_id ---
MATCH (cs:Campsite) WHERE cs.tmp_area_id IS NOT NULL
MATCH (a:Area {id: cs.tmp_area_id})
MERGE (cs)-[:LOCATED_IN]->(a)
WITH cs SET cs.tmp_area_id = null;

// --- Campsites: city_id ---
MATCH (cs:Campsite) WHERE cs.tmp_city_id IS NOT NULL
MATCH (c:City {id: cs.tmp_city_id})
MERGE (cs)-[:LOCATED_IN]->(c)
WITH cs SET cs.tmp_city_id = null;

// --- Campsites: district_id ---
MATCH (cs:Campsite) WHERE cs.tmp_district_id IS NOT NULL
MATCH (d:District {id: cs.tmp_district_id})
MERGE (cs)-[:LOCATED_IN]->(d)
WITH cs SET cs.tmp_district_id = null;


// ================================================================
//  SECTION 7: LODGE ↔ TRAIL RELATIONSHIPS
//  Wire lodges to nearest trail segments
// ================================================================

// EBC trail lodges
MATCH (l:Lodge {id:'LDG-LUK'}),  (t:Trail {id:'TRL-EBC-01'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-PHK'}),  (t:Trail {id:'TRL-EBC-01'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-NMC2'}), (t:Trail {id:'TRL-EBC-02'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-TNG'}),  (t:Trail {id:'TRL-EBC-03'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-DNG2'}), (t:Trail {id:'TRL-EBC-04'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-PHR'}),  (t:Trail {id:'TRL-EBC-04'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-LOB2'}), (t:Trail {id:'TRL-EBC-05'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-GRS'}),  (t:Trail {id:'TRL-EBC-06'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-KNJ'}),  (t:Trail {id:'TRL-EBC-02'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-CHK'}),  (t:Trail {id:'TRL-EBC-04'}) MERGE (l)-[:ON_TRAIL]->(t);

// Existing lodges from 03
MATCH (l:Lodge {id:'LDG-NMC'}),  (t:Trail {id:'TRL-EBC-02'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-DING'}), (t:Trail {id:'TRL-EBC-04'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-LOB'}),  (t:Trail {id:'TRL-EBC-05'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-GRP'}),  (t:Trail {id:'TRL-EBC-06'}) MERGE (l)-[:ON_TRAIL]->(t);

// ABC trail lodges
MATCH (l:Lodge {id:'LDG-NYP'}),  (t:Trail {id:'TRL-ABC-01'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-GHN'}),  (t:Trail {id:'TRL-ABC-01'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-CHM'}),  (t:Trail {id:'TRL-ABC-02'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-BMB'}),  (t:Trail {id:'TRL-ABC-03'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-SIN'}),  (t:Trail {id:'TRL-ABC-03'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-DRL'}),  (t:Trail {id:'TRL-ABC-04'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-MBC'}),  (t:Trail {id:'TRL-ABC-05'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-ABC'}),  (t:Trail {id:'TRL-ABC-06'}) MERGE (l)-[:ON_TRAIL]->(t);

// ANC trail lodges
MATCH (l:Lodge {id:'LDG-TAL'}),  (t:Trail {id:'TRL-ANC-01'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-DRP'}),  (t:Trail {id:'TRL-ANC-01'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-CHA'}),  (t:Trail {id:'TRL-ANC-01'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-PIS'}),  (t:Trail {id:'TRL-ANC-02'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-MAN2'}), (t:Trail {id:'TRL-ANC-03'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-BRG2'}), (t:Trail {id:'TRL-ANC-03'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-LTM'}),  (t:Trail {id:'TRL-ANC-04'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-THO'}),  (t:Trail {id:'TRL-ANC-04'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-MUK2'}), (t:Trail {id:'TRL-ANC-05'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-MAR'}),  (t:Trail {id:'TRL-ANC-06'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-KAG'}),  (t:Trail {id:'TRL-ANC-06'}) MERGE (l)-[:ON_TRAIL]->(t);

// Existing lodge from 03
MATCH (l:Lodge {id:'LDG-MAN'}),  (t:Trail {id:'TRL-ANC-03'}) MERGE (l)-[:ON_TRAIL]->(t);

// Langtang trail lodges
MATCH (l:Lodge {id:'LDG-SYB'}),  (t:Trail {id:'TRL-LNG-01'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-LAM'}),  (t:Trail {id:'TRL-LNG-01'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-RMC'}),  (t:Trail {id:'TRL-LNG-01'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-LNG'}),  (t:Trail {id:'TRL-LNG-02'}) MERGE (l)-[:ON_TRAIL]->(t);
MATCH (l:Lodge {id:'LDG-KYG2'}), (t:Trail {id:'TRL-LNG-03'}) MERGE (l)-[:ON_TRAIL]->(t);

// Existing lodge from 03
MATCH (l:Lodge {id:'LDG-KGY'}),  (t:Trail {id:'TRL-LNG-03'}) MERGE (l)-[:ON_TRAIL]->(t);


// ================================================================
//  SECTION 8: ACCOMMODATION → LIFECYCLE STAGE
// ================================================================
MATCH (acc:Accommodation), (stg:LifecycleStage {id:'STG-ACC'})
MERGE (acc)-[:BELONGS_TO_STAGE]->(stg);


// ================================================================
//  SUMMARY
// ================================================================
MATCH (h:Hotel)      WITH count(h) AS hotels
MATCH (r:Resort)     WITH hotels, count(r) AS resorts
MATCH (l:Lodge)      WITH hotels, resorts, count(l) AS lodges
MATCH (hs:Homestay)  WITH hotels, resorts, lodges, count(hs) AS homestays
MATCH (ho:Hostel)    WITH hotels, resorts, lodges, homestays, count(ho) AS hostels
MATCH (gh:Guesthouse) WITH hotels, resorts, lodges, homestays, hostels, count(gh) AS guesthouses
MATCH (cs:Campsite)  WITH hotels, resorts, lodges, homestays, hostels, guesthouses, count(cs) AS campsites
RETURN
  "09_accommodation_expanded loaded" AS status,
  hotels, resorts, lodges, homestays, hostels, guesthouses, campsites,
  hotels + resorts + lodges + homestays + hostels + guesthouses + campsites AS total_accommodations;
