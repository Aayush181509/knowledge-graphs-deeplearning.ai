// =============================================================
// 10_dining_expanded.cypher — Phase 3: Food & Dining Expansion
// Adds ~80 new dining nodes across Nepal:
//   - 45+ Restaurants (fine dining to local eateries)
//   - 18+ Cafés (including chains)
//   - 6  Street Food Zones
//   - 5  New Cuisines
//   - Relationship wiring: SERVES, SUPPORTS, LOCATED_IN, RELEVANT_TO_STAGE
// All MERGE-based, idempotent.
// =============================================================
// DOES NOT duplicate existing from 03_catalog.cypher:
//   R-OR2K, R-KGN, R-THAM-MMO, R-BHO, R-NEW, R-MOD, R-KOP,
//   R-LKS-FISH, R-CHT-EAT, R-LUM-SHA
//   CUI-NEP, CUI-NEW, CUI-THA, CUI-TIB, CUI-IND, CUI-CON,
//   CUI-ITA, CUI-CHN, CUI-JPN, CUI-KOR, CUI-CFE
//   DT-VEG, DT-VGN, DT-HAL, DT-KOS, DT-GLF, DT-JAI, DT-NUT
// =============================================================


// ============ SCHEMA ============
CREATE CONSTRAINT cafe_id       IF NOT EXISTS FOR (n:Cafe)           REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT streetfood_id IF NOT EXISTS FOR (n:StreetFoodZone) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT bakery_id     IF NOT EXISTS FOR (n:Bakery)         REQUIRE n.id IS UNIQUE;


// ============ NEW CUISINES ============
UNWIND [
  {id:'CUI-MXN', name:'Mexican'},
  {id:'CUI-FRN', name:'French'},
  {id:'CUI-MED', name:'Mediterranean / Middle Eastern'},
  {id:'CUI-SEA', name:'Seafood / Fish'},
  {id:'CUI-BBQ', name:'BBQ / Grill'}
] AS c MERGE (cu:Cuisine {id:c.id})
SET cu.name=c.name;


// ================================================================
//  SECTION 1: RESTAURANTS (46 new)
// ================================================================

// ---- Thamel, Kathmandu ----
UNWIND [
  {id:'R-FNI',  name:'Fire & Ice Pizzeria',        area_id:'A-THAM', cuisine_id:'CUI-ITA', diets:['DT-VEG'],              rating:4.5, price:'$$',   has_wifi:true,  coords:point({latitude:27.7155,longitude:85.3126}), note:'Legendary pizza since 1995'},
  {id:'R-RDH',  name:'Roadhouse Cafe',             area_id:'A-THAM', cuisine_id:'CUI-ITA', diets:['DT-VEG','DT-GLF'],     rating:4.4, price:'$$',   has_wifi:true,  coords:point({latitude:27.7148,longitude:85.3118})},
  {id:'R-THH',  name:'Thamel House Restaurant',    area_id:'A-THAM', cuisine_id:'CUI-NEW', diets:['DT-VEG'],              rating:4.5, price:'$$$',  has_wifi:true,  coords:point({latitude:27.7162,longitude:85.3115}), note:'Traditional Newari feast set'},
  {id:'R-BOT',  name:'Bota Seafood & Bar',         area_id:'A-THAM', cuisine_id:'CUI-SEA', diets:[],                       rating:4.3, price:'$$$',  has_wifi:true,  coords:point({latitude:27.7160,longitude:85.3130})},
  {id:'R-RSM',  name:'Rosemary Kitchen & Coffee',  area_id:'A-THAM', cuisine_id:'CUI-CON', diets:['DT-VEG','DT-VGN'],     rating:4.6, price:'$$',   has_wifi:true,  coords:point({latitude:27.7153,longitude:85.3110})},
  {id:'R-YNG',  name:'Yangling Momo Zone',         area_id:'A-THAM', cuisine_id:'CUI-TIB', diets:['DT-VEG'],              rating:4.3, price:'$',    has_wifi:false, coords:point({latitude:27.7145,longitude:85.3120}), note:'Best steamed momos in Thamel'},
  {id:'R-HLN',  name:'Helena Restaurant & Bar',    area_id:'A-THAM', cuisine_id:'CUI-MED', diets:['DT-VEG','DT-HAL'],     rating:4.4, price:'$$',   has_wifi:true,  coords:point({latitude:27.7158,longitude:85.3122})},
  {id:'R-PLM',  name:'Plums Cafe',                 area_id:'A-THAM', cuisine_id:'CUI-CON', diets:['DT-VEG','DT-VGN','DT-GLF'], rating:4.5, price:'$$', has_wifi:true, coords:point({latitude:27.7150,longitude:85.3115})},
  {id:'R-DEK',  name:'Dechenling Restaurant',      area_id:'A-THAM', cuisine_id:'CUI-TIB', diets:['DT-VEG'],              rating:4.2, price:'$$',   has_wifi:true,  coords:point({latitude:27.7147,longitude:85.3127})},
  {id:'R-NWS',  name:'Yin Yang Restaurant',        area_id:'A-THAM', cuisine_id:'CUI-CHN', diets:['DT-VEG'],              rating:4.3, price:'$$',   has_wifi:true,  coords:point({latitude:27.7156,longitude:85.3119})}
] AS r MERGE (re:Restaurant {id:r.id})
SET re.name=r.name, re.rating=r.rating, re.price_range=r.price,
    re.has_wifi=r.has_wifi, re.note=r.note, re.coords=r.coords,
    re.tmp_area_id=r.area_id, re.tmp_city_id=r.city_id,
    re.tmp_cuisine_id=r.cuisine_id, re.tmp_diets=r.diets;

// ---- Patan / Lalitpur ----
UNWIND [
  {id:'R-SWO',  name:'Cafe Swotha',               area_id:'A-PTSQ', cuisine_id:'CUI-CON', diets:['DT-VEG','DT-VGN'],     rating:4.5, price:'$$$',  has_wifi:true,  coords:point({latitude:27.6727,longitude:85.3256}), note:'Heritage boutique dining'},
  {id:'R-TEY',  name:'Third Eye Restaurant',       area_id:'A-PTSQ', cuisine_id:'CUI-IND', diets:['DT-VEG','DT-HAL'],     rating:4.5, price:'$$$',  has_wifi:true,  coords:point({latitude:27.6740,longitude:85.3260})},
  {id:'R-DKM',  name:'Dhokaima Cafe',              area_id:'A-PTSQ', cuisine_id:'CUI-CON', diets:['DT-VEG','DT-VGN'],     rating:4.4, price:'$$',   has_wifi:true,  coords:point({latitude:27.6730,longitude:85.3268}), note:'Art gallery + cafe in heritage building'},
  {id:'R-HOP',  name:'Honacha (Newari Set)',       area_id:'A-PTSQ', cuisine_id:'CUI-NEW', diets:['DT-VEG'],              rating:4.3, price:'$$',   has_wifi:false, coords:point({latitude:27.6735,longitude:85.3250})},
  {id:'R-IMG',  name:'Imago Dei Cafe',             city_id:'CT-PAT', cuisine_id:'CUI-CON', diets:['DT-VEG','DT-VGN'],     rating:4.4, price:'$$',   has_wifi:true,  coords:point({latitude:27.6780,longitude:85.3170}), note:'Jhamsikhel area, artisan coffee'}
] AS r MERGE (re:Restaurant {id:r.id})
SET re.name=r.name, re.rating=r.rating, re.price_range=r.price,
    re.has_wifi=r.has_wifi, re.note=r.note, re.coords=r.coords,
    re.tmp_area_id=r.area_id, re.tmp_city_id=r.city_id,
    re.tmp_cuisine_id=r.cuisine_id, re.tmp_diets=r.diets;

// ---- Boudhanath / Swayambhunath ----
UNWIND [
  {id:'R-GRK',  name:'Garden Kitchen Boudha',     area_id:'A-BOUD', cuisine_id:'CUI-TIB', diets:['DT-VEG','DT-VGN'],     rating:4.3, price:'$$',   has_wifi:true,  coords:point({latitude:27.7215,longitude:85.3612}), note:'Stupa view rooftop'},
  {id:'R-STV',  name:'Stupa View Restaurant',     area_id:'A-BOUD', cuisine_id:'CUI-NEP', diets:['DT-VEG'],              rating:4.2, price:'$$',   has_wifi:true,  coords:point({latitude:27.7220,longitude:85.3618})},
  {id:'R-DBL',  name:'Double Dorje Restaurant',   area_id:'A-BOUD', cuisine_id:'CUI-TIB', diets:['DT-VEG'],              rating:4.1, price:'$',    has_wifi:true,  coords:point({latitude:27.7210,longitude:85.3605})},
  {id:'R-SWY',  name:'Peace Garden Swayambhu',    area_id:'A-SWYM', cuisine_id:'CUI-NEP', diets:['DT-VEG','DT-VGN'],     rating:4.0, price:'$',    has_wifi:false, coords:point({latitude:27.7148,longitude:85.2903})}
] AS r MERGE (re:Restaurant {id:r.id})
SET re.name=r.name, re.rating=r.rating, re.price_range=r.price,
    re.has_wifi=r.has_wifi, re.note=r.note, re.coords=r.coords,
    re.tmp_area_id=r.area_id, re.tmp_city_id=r.city_id,
    re.tmp_cuisine_id=r.cuisine_id, re.tmp_diets=r.diets;

// ---- Durbar Square / New Road (KTM) ----
UNWIND [
  {id:'R-BBM',  name:'Baber Mahal Revisited',     area_id:'A-DBSQ', cuisine_id:'CUI-CON', diets:['DT-VEG'],              rating:4.5, price:'$$$$', has_wifi:true,  coords:point({latitude:27.6962,longitude:85.3192}), note:'Heritage courtyard fine dining'},
  {id:'R-KSR',  name:'Kaiser Cafe',               area_id:'A-DBSQ', cuisine_id:'CUI-CON', diets:['DT-VEG','DT-VGN'],     rating:4.4, price:'$$$',  has_wifi:true,  coords:point({latitude:27.7052,longitude:85.3143}), note:'In Garden of Dreams'}
] AS r MERGE (re:Restaurant {id:r.id})
SET re.name=r.name, re.rating=r.rating, re.price_range=r.price,
    re.has_wifi=r.has_wifi, re.note=r.note, re.coords=r.coords,
    re.tmp_area_id=r.area_id, re.tmp_city_id=r.city_id,
    re.tmp_cuisine_id=r.cuisine_id, re.tmp_diets=r.diets;

// ---- Bhaktapur ----
UNWIND [
  {id:'R-KGJ',  name:'King Yogurt Cafe Bhaktapur', area_id:'A-BKSQ', cuisine_id:'CUI-NEW', diets:['DT-VEG'],             rating:4.5, price:'$',    has_wifi:false, coords:point({latitude:27.6721,longitude:85.4282}), note:'Famous juju dhau (king yogurt)'},
  {id:'R-NYT',  name:'Nyatapola Cafe',            area_id:'A-BKSQ', cuisine_id:'CUI-NEP', diets:['DT-VEG'],              rating:4.2, price:'$',    has_wifi:true,  coords:point({latitude:27.6718,longitude:85.4295}), note:'Taumadhi Square view'},
  {id:'R-PKE',  name:'Peacock Window Restaurant', area_id:'A-BKSQ', cuisine_id:'CUI-NEW', diets:['DT-VEG'],              rating:4.3, price:'$$',   has_wifi:true,  coords:point({latitude:27.6725,longitude:85.4288})},
  {id:'R-CDT',  name:'Cafe du Temple Bhaktapur',  area_id:'A-BKSQ', cuisine_id:'CUI-CFE', diets:['DT-VEG','DT-VGN'],     rating:4.4, price:'$$',   has_wifi:true,  coords:point({latitude:27.6715,longitude:85.4279}), note:'Heritage courtyard, pottery square view'}
] AS r MERGE (re:Restaurant {id:r.id})
SET re.name=r.name, re.rating=r.rating, re.price_range=r.price,
    re.has_wifi=r.has_wifi, re.note=r.note, re.coords=r.coords,
    re.tmp_area_id=r.area_id, re.tmp_city_id=r.city_id,
    re.tmp_cuisine_id=r.cuisine_id, re.tmp_diets=r.diets;

// ---- Pokhara Lakeside ----
UNWIND [
  {id:'R-BBE',  name:'Busy Bee Cafe',             area_id:'A-LKSD', cuisine_id:'CUI-CON', diets:['DT-VEG','DT-VGN'],     rating:4.4, price:'$$',   has_wifi:true,  coords:point({latitude:28.2100,longitude:83.9560})},
  {id:'R-GDF',  name:"Godfather's Pizzeria",      area_id:'A-LKSD', cuisine_id:'CUI-ITA', diets:['DT-VEG'],              rating:4.3, price:'$$',   has_wifi:true,  coords:point({latitude:28.2092,longitude:83.9575})},
  {id:'R-MIK',  name:"Mike's Restaurant",         area_id:'A-LKSD', cuisine_id:'CUI-CON', diets:['DT-VEG','DT-GLF'],     rating:4.5, price:'$$$',  has_wifi:true,  coords:point({latitude:28.2105,longitude:83.9545}), note:'Longest-running Western restaurant in Pokhara'},
  {id:'R-AMR',  name:'Am/Pm Organic Cafe',        area_id:'A-LKSD', cuisine_id:'CUI-NEP', diets:['DT-VEG','DT-VGN','DT-GLF'], rating:4.4, price:'$$', has_wifi:true, coords:point({latitude:28.2095,longitude:83.9552}), note:'100% organic menu'},
  {id:'R-FLK',  name:'Cafe Olive Pokhara',        area_id:'A-LKSD', cuisine_id:'CUI-MED', diets:['DT-VEG','DT-HAL'],     rating:4.3, price:'$$',   has_wifi:true,  coords:point({latitude:28.2088,longitude:83.9562})},
  {id:'R-BTR',  name:'Byanjan Restaurant Pokhara',area_id:'A-LKSD', cuisine_id:'CUI-NEP', diets:['DT-VEG'],              rating:4.5, price:'$$',   has_wifi:true,  coords:point({latitude:28.2075,longitude:83.9570}), note:'Authentic Thakali thali set'},
  {id:'R-PKD',  name:'Pokhara Kitchen',           area_id:'A-LKSD', cuisine_id:'CUI-NEP', diets:['DT-VEG'],              rating:4.2, price:'$',    has_wifi:true,  coords:point({latitude:28.2080,longitude:83.9548})},
  {id:'R-FRB',  name:'French Creperie Pokhara',   area_id:'A-LKSD', cuisine_id:'CUI-FRN', diets:['DT-VEG'],              rating:4.3, price:'$$',   has_wifi:true,  coords:point({latitude:28.2098,longitude:83.9558})}
] AS r MERGE (re:Restaurant {id:r.id})
SET re.name=r.name, re.rating=r.rating, re.price_range=r.price,
    re.has_wifi=r.has_wifi, re.note=r.note, re.coords=r.coords,
    re.tmp_area_id=r.area_id, re.tmp_city_id=r.city_id,
    re.tmp_cuisine_id=r.cuisine_id, re.tmp_diets=r.diets;

// ---- Chitwan / Sauraha ----
UNWIND [
  {id:'R-JRV',  name:'Jungle River View Restaurant', city_id:'CT-SWR', cuisine_id:'CUI-NEP', diets:['DT-VEG'],           rating:4.2, price:'$$',   has_wifi:true,  coords:point({latitude:27.5856,longitude:84.4965}), note:'Rapti river sunset view'},
  {id:'R-THR',  name:'Tharu Kitchen Chitwan',     city_id:'CT-SWR',   cuisine_id:'CUI-NEP', diets:['DT-VEG'],              rating:4.4, price:'$$',   has_wifi:true,  coords:point({latitude:27.5862,longitude:84.4980}), note:'Authentic Tharu cuisine, stick dance shows'}
] AS r MERGE (re:Restaurant {id:r.id})
SET re.name=r.name, re.rating=r.rating, re.price_range=r.price,
    re.has_wifi=r.has_wifi, re.note=r.note, re.coords=r.coords,
    re.tmp_area_id=r.area_id, re.tmp_city_id=r.city_id,
    re.tmp_cuisine_id=r.cuisine_id, re.tmp_diets=r.diets;

// ---- Nagarkot / Dhulikhel ----
UNWIND [
  {id:'R-NGV',  name:'Nagarkot View Restaurant',  city_id:'CT-NAG', cuisine_id:'CUI-NEP', diets:['DT-VEG'],              rating:4.3, price:'$$',   has_wifi:true,  coords:point({latitude:27.7155,longitude:85.5195}), note:'Himalayan sunrise dining'},
  {id:'R-DHL',  name:'Dhulikhel Organic Farm Cafe', city_id:'CT-DUL', cuisine_id:'CUI-NEP', diets:['DT-VEG','DT-VGN'],   rating:4.4, price:'$$',   has_wifi:true,  coords:point({latitude:27.6200,longitude:85.5535}), note:'Farm-to-table organic'}
] AS r MERGE (re:Restaurant {id:r.id})
SET re.name=r.name, re.rating=r.rating, re.price_range=r.price,
    re.has_wifi=r.has_wifi, re.note=r.note, re.coords=r.coords,
    re.tmp_area_id=r.area_id, re.tmp_city_id=r.city_id,
    re.tmp_cuisine_id=r.cuisine_id, re.tmp_diets=r.diets;

// ---- Bandipur / Tansen / Hill Towns ----
UNWIND [
  {id:'R-BDP',  name:'Old Inn Restaurant Bandipur', city_id:'CT-BDP', cuisine_id:'CUI-NEW', diets:['DT-VEG'],            rating:4.4, price:'$$',   has_wifi:true,  coords:point({latitude:27.9370,longitude:84.4105}), note:'Newari heritage cuisine'},
  {id:'R-TNS',  name:'Nanglo West Restaurant Tansen', city_id:'CT-TNS', cuisine_id:'CUI-NEP', diets:['DT-VEG'],          rating:4.1, price:'$',    has_wifi:true,  coords:point({latitude:27.8700,longitude:83.5450})}
] AS r MERGE (re:Restaurant {id:r.id})
SET re.name=r.name, re.rating=r.rating, re.price_range=r.price,
    re.has_wifi=r.has_wifi, re.note=r.note, re.coords=r.coords,
    re.tmp_area_id=r.area_id, re.tmp_city_id=r.city_id,
    re.tmp_cuisine_id=r.cuisine_id, re.tmp_diets=r.diets;

// ---- Mustang / Thakali Region ----
UNWIND [
  {id:'R-MAR',  name:'Marpha Thakali Bhanchha',   city_id:'CT-MAR', cuisine_id:'CUI-THA', diets:['DT-VEG'],              rating:4.3, price:'$',    has_wifi:true,  coords:point({latitude:28.7531,longitude:83.6835}), note:'Best dal bhat thali on circuit, apple brandy'},
  {id:'R-KAG',  name:'Kagbeni Thakali Kitchen',   city_id:'CT-KAG', cuisine_id:'CUI-THA', diets:['DT-VEG'],              rating:4.2, price:'$',    has_wifi:true,  coords:point({latitude:28.8340,longitude:83.7800})},
  {id:'R-JOM',  name:'Jomsom Himalayan Kitchen',  city_id:'CT-JOM', cuisine_id:'CUI-NEP', diets:['DT-VEG'],              rating:4.1, price:'$',    has_wifi:true,  coords:point({latitude:28.7828,longitude:83.7397})}
] AS r MERGE (re:Restaurant {id:r.id})
SET re.name=r.name, re.rating=r.rating, re.price_range=r.price,
    re.has_wifi=r.has_wifi, re.note=r.note, re.coords=r.coords,
    re.tmp_area_id=r.area_id, re.tmp_city_id=r.city_id,
    re.tmp_cuisine_id=r.cuisine_id, re.tmp_diets=r.diets;

// ---- Khumbu / Trek Route Dining ----
UNWIND [
  {id:'R-NMC',  name:'Namche Bakery & Cafe',      city_id:'CT-NMC', cuisine_id:'CUI-CFE', diets:['DT-VEG'],              rating:4.4, price:'$$',   has_wifi:true,  coords:point({latitude:27.8047,longitude:86.7105}), note:'Best cinnamon rolls on EBC route'},
  {id:'R-LUK',  name:'Lukla Starbucks Nepal (Local)', city_id:'CT-LKL', cuisine_id:'CUI-CFE', diets:['DT-VEG'],          rating:4.0, price:'$$',   has_wifi:true,  coords:point({latitude:27.6870,longitude:86.7315}), note:'Tongue-in-cheek naming, great coffee'}
] AS r MERGE (re:Restaurant {id:r.id})
SET re.name=r.name, re.rating=r.rating, re.price_range=r.price,
    re.has_wifi=r.has_wifi, re.note=r.note, re.coords=r.coords,
    re.tmp_area_id=r.area_id, re.tmp_city_id=r.city_id,
    re.tmp_cuisine_id=r.cuisine_id, re.tmp_diets=r.diets;

// ---- Terai Cities ----
UNWIND [
  {id:'R-BRT',  name:'Hotel Amrapali Dining',     city_id:'CT-BRT', cuisine_id:'CUI-IND', diets:['DT-VEG','DT-HAL'],     rating:4.0, price:'$$',   has_wifi:true,  coords:point({latitude:26.4530,longitude:87.2710})},
  {id:'R-JNK',  name:'Ram Janaki Bhoj',           city_id:'CT-JNK', cuisine_id:'CUI-IND', diets:['DT-VEG','DT-JAI'],     rating:4.1, price:'$',    has_wifi:false, coords:point({latitude:26.7300,longitude:85.9250}), note:'Near Janaki Mandir, pure veg'},
  {id:'R-BHW',  name:'Buddha Garden Restaurant',  city_id:'CT-BHW', cuisine_id:'CUI-NEP', diets:['DT-VEG'],              rating:4.0, price:'$',    has_wifi:true,  coords:point({latitude:27.5050,longitude:83.4510})}
] AS r MERGE (re:Restaurant {id:r.id})
SET re.name=r.name, re.rating=r.rating, re.price_range=r.price,
    re.has_wifi=r.has_wifi, re.note=r.note, re.coords=r.coords,
    re.tmp_area_id=r.area_id, re.tmp_city_id=r.city_id,
    re.tmp_cuisine_id=r.cuisine_id, re.tmp_diets=r.diets;


// ================================================================
//  SECTION 2: CAFÉS (18 new)
// ================================================================

// ---- Himalayan Java Coffee (chain — multiple locations) ----
UNWIND [
  {id:'CF-HJT',  name:'Himalayan Java Thamel',          area_id:'A-THAM',  cuisine_id:'CUI-CFE', diets:['DT-VEG'], has_wifi:true, has_workspace:true, rating:4.3, price:'$$', coords:point({latitude:27.7150,longitude:85.3115})},
  {id:'CF-HJB',  name:'Himalayan Java Boudha',          area_id:'A-BOUD',  cuisine_id:'CUI-CFE', diets:['DT-VEG'], has_wifi:true, has_workspace:false, rating:4.2, price:'$$', coords:point({latitude:27.7218,longitude:85.3608})},
  {id:'CF-HJP',  name:'Himalayan Java Pokhara',         area_id:'A-LKSD',  cuisine_id:'CUI-CFE', diets:['DT-VEG'], has_wifi:true, has_workspace:true,  rating:4.3, price:'$$', coords:point({latitude:28.2095,longitude:83.9565})},
  {id:'CF-HJJ',  name:'Himalayan Java Jhamsikhel',      city_id:'CT-PAT',  cuisine_id:'CUI-CFE', diets:['DT-VEG'], has_wifi:true, has_workspace:true,  rating:4.3, price:'$$', coords:point({latitude:27.6765,longitude:85.3175})}
] AS c MERGE (cf:Cafe:Restaurant {id:c.id})
SET cf.name=c.name, cf.chain='Himalayan Java Coffee',
    cf.rating=c.rating, cf.price_range=c.price,
    cf.has_wifi=c.has_wifi, cf.has_workspace=c.has_workspace,
    cf.coords=c.coords,
    cf.tmp_area_id=c.area_id, cf.tmp_city_id=c.city_id,
    cf.tmp_cuisine_id=c.cuisine_id, cf.tmp_diets=c.diets;

// ---- Independent Cafés ----
UNWIND [
  {id:'CF-KBN',  name:'Kar.ma Coffee Jhamsikhel',  city_id:'CT-PAT',  cuisine_id:'CUI-CFE', diets:['DT-VEG','DT-VGN'], has_wifi:true, has_workspace:true,  rating:4.6, price:'$$', coords:point({latitude:27.6775,longitude:85.3185}), note:'Best specialty coffee in Nepal'},
  {id:'CF-BKB',  name:'Bakery Cafe Boudha',        area_id:'A-BOUD',  cuisine_id:'CUI-CFE', diets:['DT-VEG'],           has_wifi:true, has_workspace:false, rating:4.1, price:'$',  coords:point({latitude:27.7212,longitude:85.3600})},
  {id:'CF-YAL',  name:'Yala Cafe Patan',            area_id:'A-PTSQ',  cuisine_id:'CUI-CFE', diets:['DT-VEG','DT-VGN'], has_wifi:true, has_workspace:true,  rating:4.5, price:'$$', coords:point({latitude:27.6728,longitude:85.3262}), note:'Art + coffee in Patan Durbar area'},
  {id:'CF-SWT',  name:'Civil Coffee Thamel',        area_id:'A-THAM',  cuisine_id:'CUI-CFE', diets:['DT-VEG'],           has_wifi:true, has_workspace:false, rating:4.2, price:'$',  coords:point({latitude:27.7143,longitude:85.3112})},
  {id:'CF-DBR',  name:'Durbar Square Coffee Bhaktapur', area_id:'A-BKSQ', cuisine_id:'CUI-CFE', diets:['DT-VEG'],      has_wifi:true, has_workspace:false, rating:4.3, price:'$',  coords:point({latitude:27.6720,longitude:85.4287}), note:'Views of 55-window palace'},
  {id:'CF-PWA',  name:'Pumpernickel Bakery Pokhara', area_id:'A-LKSD', cuisine_id:'CUI-CFE', diets:['DT-VEG'],           has_wifi:true, has_workspace:false, rating:4.4, price:'$$', coords:point({latitude:28.2090,longitude:83.9550}), note:'German-style bakery since 1990s'},
  {id:'CF-FRE',  name:'French Bakery Pokhara',      area_id:'A-LKSD',  cuisine_id:'CUI-FRN', diets:['DT-VEG'],           has_wifi:true, has_workspace:false, rating:4.3, price:'$$', coords:point({latitude:28.2085,longitude:83.9558}), note:'Croissants, baguettes, crêpes'},
  {id:'CF-VTS',  name:'Vivace Cafe Freak Street',   area_id:'A-DBSQ',  cuisine_id:'CUI-CFE', diets:['DT-VEG'],           has_wifi:true, has_workspace:true,  rating:4.1, price:'$',  coords:point({latitude:27.7040,longitude:85.3078})},
  {id:'CF-NMB',  name:'Namche Bazaar Bakery',       city_id:'CT-NMC',  cuisine_id:'CUI-CFE', diets:['DT-VEG'],            has_wifi:true, has_workspace:false, rating:4.3, price:'$$', coords:point({latitude:27.8050,longitude:86.7100}), note:'Best cinnamon rolls at 3440m'},
  // Bakery / specialty
  {id:'CF-BRK',  name:'Bricks Cafe Battisputali',   city_id:'CT-KTM', cuisine_id:'CUI-CFE', diets:['DT-VEG','DT-VGN'],  has_wifi:true, has_workspace:true,  rating:4.4, price:'$$', coords:point({latitude:27.6980,longitude:85.3350}), note:'Popular with digital nomads'},
  {id:'CF-ILM',  name:'Ilam Tea House',              city_id:'CT-ILM', cuisine_id:'CUI-CFE', diets:['DT-VEG'],            has_wifi:true, has_workspace:false, rating:4.1, price:'$',  coords:point({latitude:26.9120,longitude:87.9280}), note:'Nepal-grown orthodox tea tasting'},
  {id:'CF-LUM',  name:'Maya Devi Cafe Lumbini',     city_id:'CT-LUM',  cuisine_id:'CUI-CFE', diets:['DT-VEG','DT-JAI'],  has_wifi:true, has_workspace:false, rating:4.0, price:'$',  coords:point({latitude:27.4685,longitude:83.2770}), note:'Vegetarian only, near sacred garden'},
  {id:'CF-BDP',  name:'Ke Garne Cafe Bandipur',     city_id:'CT-BDP',  cuisine_id:'CUI-CFE', diets:['DT-VEG'],            has_wifi:true, has_workspace:false, rating:4.2, price:'$',  coords:point({latitude:27.9368,longitude:84.4110}), note:'Mountain views from hilltop cafe'}
] AS c MERGE (cf:Cafe:Restaurant {id:c.id})
SET cf.name=c.name, cf.chain=c.chain,
    cf.rating=c.rating, cf.price_range=c.price,
    cf.has_wifi=c.has_wifi, cf.has_workspace=c.has_workspace,
    cf.note=c.note, cf.coords=c.coords,
    cf.tmp_area_id=c.area_id, cf.tmp_city_id=c.city_id,
    cf.tmp_cuisine_id=c.cuisine_id, cf.tmp_diets=c.diets;


// ================================================================
//  SECTION 3: BAKERIES (4 new — standalone)
// ================================================================

UNWIND [
  {id:'BK-EBB',  name:'European Bakery Thamel',    area_id:'A-THAM', price:'$', coords:point({latitude:27.7148,longitude:85.3116}), specialties:['sourdough','baguette','croissant','pastries']},
  {id:'BK-HBC',  name:'Helena Bakery & Confectionery', city_id:'CT-KTM', price:'$', coords:point({latitude:27.7070,longitude:85.3120}), specialties:['birthday-cake','cupcakes','brownies']},
  {id:'BK-TFC',  name:'The Loaf Pokhara',          area_id:'A-LKSD', price:'$', coords:point({latitude:28.2093,longitude:83.9553}), specialties:['cinnamon-roll','banana-bread','muesli']},
  {id:'BK-NMB',  name:'Khumbu Bakery Namche',      city_id:'CT-NMC', price:'$$', coords:point({latitude:27.8048,longitude:86.7098}), specialties:['apple-pie','cinnamon-roll','garlic-bread'], note:'Highest bakery on EBC route'}
] AS b MERGE (bk:Bakery:Restaurant {id:b.id})
SET bk.name=b.name, bk.price_range=b.price, bk.specialties=b.specialties,
    bk.note=b.note, bk.coords=b.coords,
    bk.tmp_area_id=b.area_id, bk.tmp_city_id=b.city_id,
    bk.tmp_cuisine_id='CUI-CFE';


// ================================================================
//  SECTION 4: STREET FOOD ZONES (6 new)
// ================================================================

UNWIND [
  {id:'SFZ-ASN', name:'Ason Bazaar Street Food Lane',     area_id:'A-DBSQ', city_id:'CT-KTM', specialties:['chatamari','yomari','bara','sel-roti','pani-puri','samosa'], coords:point({latitude:27.7078,longitude:85.3117}), note:'Oldest market, Newari street food hub'},
  {id:'SFZ-IND', name:'Indra Chowk Snack Row',            area_id:'A-DBSQ', city_id:'CT-KTM', specialties:['lakhamari','chatpate','momo','kwati'], coords:point({latitude:27.7062,longitude:85.3108}), note:'Famous for glass bead shops + snacks'},
  {id:'SFZ-NRD', name:'New Road Snack Alley',             area_id:'A-DBSQ', city_id:'CT-KTM', specialties:['ice-cream','mithai','chatpate','samosa','jalebi'], coords:point({latitude:27.7035,longitude:85.3098})},
  {id:'SFZ-PTN', name:'Manga Hiti Street Food Patan',     area_id:'A-PTSQ', city_id:'CT-PAT', specialties:['chatamari','bara','aloo-tama','momo'], coords:point({latitude:27.6728,longitude:85.3255}), note:'Near ancient water spout'},
  {id:'SFZ-BKT', name:'Taumadhi Square Food Stalls',      area_id:'A-BKSQ', specialties:['juju-dhau','yomari','sel-roti','momo','samay-baji'], coords:point({latitude:27.6718,longitude:85.4295}), note:'Under Nyatapola Temple'},
  {id:'SFZ-PKR', name:'Pokhara Lakeside Street Food',     area_id:'A-LKSD', specialties:['momo','thukpa','chatpate','corn-on-cob','fresh-juice'], coords:point({latitude:28.2095,longitude:83.9560})}
] AS s MERGE (sfz:StreetFoodZone:Location {id:s.id})
SET sfz.name=s.name, sfz.specialties=s.specialties,
    sfz.note=s.note, sfz.coords=s.coords,
    sfz.tmp_area_id=s.area_id, sfz.tmp_city_id=s.city_id;


// ================================================================
//  SECTION 5: RESOLVE LOCATION EDGES
// ================================================================

// --- Restaurants: area_id ---
MATCH (r:Restaurant) WHERE r.tmp_area_id IS NOT NULL
MATCH (a:Area {id: r.tmp_area_id})
MERGE (r)-[:LOCATED_IN]->(a)
WITH r SET r.tmp_area_id = null;

// --- Restaurants: city_id ---
MATCH (r:Restaurant) WHERE r.tmp_city_id IS NOT NULL
MATCH (c:City {id: r.tmp_city_id})
MERGE (r)-[:LOCATED_IN]->(c)
WITH r SET r.tmp_city_id = null;

// --- Bakeries: area_id ---
MATCH (b:Bakery) WHERE b.tmp_area_id IS NOT NULL
MATCH (a:Area {id: b.tmp_area_id})
MERGE (b)-[:LOCATED_IN]->(a)
WITH b SET b.tmp_area_id = null;

// --- Bakeries: city_id ---
MATCH (b:Bakery) WHERE b.tmp_city_id IS NOT NULL
MATCH (c:City {id: b.tmp_city_id})
MERGE (b)-[:LOCATED_IN]->(c)
WITH b SET b.tmp_city_id = null;

// --- StreetFoodZones: area_id ---
MATCH (sfz:StreetFoodZone) WHERE sfz.tmp_area_id IS NOT NULL
MATCH (a:Area {id: sfz.tmp_area_id})
MERGE (sfz)-[:LOCATED_IN]->(a)
WITH sfz SET sfz.tmp_area_id = null;

// --- StreetFoodZones: city_id ---
MATCH (sfz:StreetFoodZone) WHERE sfz.tmp_city_id IS NOT NULL
MATCH (c:City {id: sfz.tmp_city_id})
MERGE (sfz)-[:LOCATED_IN]->(c)
WITH sfz SET sfz.tmp_city_id = null;


// ================================================================
//  SECTION 6: CUISINE RELATIONSHIPS — [:SERVES]
// ================================================================

// All restaurants (existing + new) with tmp_cuisine_id
MATCH (r:Restaurant) WHERE r.tmp_cuisine_id IS NOT NULL
MATCH (cu:Cuisine {id: r.tmp_cuisine_id})
MERGE (r)-[:SERVES]->(cu)
WITH r SET r.tmp_cuisine_id = null;

// Bakeries cuisine
MATCH (b:Bakery) WHERE b.tmp_cuisine_id IS NOT NULL
MATCH (cu:Cuisine {id: b.tmp_cuisine_id})
MERGE (b)-[:SERVES]->(cu)
WITH b SET b.tmp_cuisine_id = null;

// Street food zones serve Nepali + Newari cuisines
MATCH (sfz:StreetFoodZone {id:'SFZ-ASN'}), (c:Cuisine {id:'CUI-NEW'}) MERGE (sfz)-[:SERVES]->(c);
MATCH (sfz:StreetFoodZone {id:'SFZ-ASN'}), (c:Cuisine {id:'CUI-NEP'}) MERGE (sfz)-[:SERVES]->(c);
MATCH (sfz:StreetFoodZone {id:'SFZ-IND'}), (c:Cuisine {id:'CUI-NEW'}) MERGE (sfz)-[:SERVES]->(c);
MATCH (sfz:StreetFoodZone {id:'SFZ-IND'}), (c:Cuisine {id:'CUI-NEP'}) MERGE (sfz)-[:SERVES]->(c);
MATCH (sfz:StreetFoodZone {id:'SFZ-NRD'}), (c:Cuisine {id:'CUI-IND'}) MERGE (sfz)-[:SERVES]->(c);
MATCH (sfz:StreetFoodZone {id:'SFZ-NRD'}), (c:Cuisine {id:'CUI-NEP'}) MERGE (sfz)-[:SERVES]->(c);
MATCH (sfz:StreetFoodZone {id:'SFZ-PTN'}), (c:Cuisine {id:'CUI-NEW'}) MERGE (sfz)-[:SERVES]->(c);
MATCH (sfz:StreetFoodZone {id:'SFZ-BKT'}), (c:Cuisine {id:'CUI-NEW'}) MERGE (sfz)-[:SERVES]->(c);
MATCH (sfz:StreetFoodZone {id:'SFZ-PKR'}), (c:Cuisine {id:'CUI-NEP'}) MERGE (sfz)-[:SERVES]->(c);
MATCH (sfz:StreetFoodZone {id:'SFZ-PKR'}), (c:Cuisine {id:'CUI-TIB'}) MERGE (sfz)-[:SERVES]->(c);


// ================================================================
//  SECTION 7: DIETARY OPTION RELATIONSHIPS — [:SUPPORTS]
// ================================================================

MATCH (r:Restaurant) WHERE r.tmp_diets IS NOT NULL AND size(r.tmp_diets) > 0
UNWIND r.tmp_diets AS diet_id
MATCH (dt:DietaryOption {id: diet_id})
MERGE (r)-[:SUPPORTS]->(dt)
WITH r SET r.tmp_diets = null;

// Street food zones — mostly vegetarian-friendly
MATCH (sfz:StreetFoodZone), (dt:DietaryOption {id:'DT-VEG'})
MERGE (sfz)-[:SUPPORTS]->(dt);


// ================================================================
//  SECTION 8: LIFECYCLE STAGE BINDING
// ================================================================

MATCH (r:Restaurant), (stg:LifecycleStage {id:'STG-FOO'})
MERGE (r)-[:RELEVANT_TO_STAGE]->(stg);

MATCH (sfz:StreetFoodZone), (stg:LifecycleStage {id:'STG-FOO'})
MERGE (sfz)-[:RELEVANT_TO_STAGE]->(stg);


// ================================================================
//  SECTION 9: NOTABLE FOOD EXPERIENCES → ACTIVITY LINKS
// ================================================================
// Wire key dining experiences as activities themselves
MERGE (act:Activity {id:'ACT-NEWF'})
SET act.name='Newari Feast Experience (Bhoj Set)', act.category='Cultural',
    act.difficulty='Easy', act.duration_hours=3, act.price_usd=25,
    act.description='Traditional Newari feast with 20+ dishes, brass plates, served in heritage setting',
    act.tmp_area_id='A-PTSQ';

MERGE (act:Activity {id:'ACT-THKL'})
SET act.name='Thakali Thali Dining Trail', act.category='Cultural',
    act.difficulty='Easy', act.duration_hours=2, act.price_usd=8,
    act.description='Sample authentic Thakali cuisine on Annapurna Circuit — Marpha, Kagbeni, Jomsom',
    act.tmp_area_id='A-ANAP';

MERGE (act:Activity {id:'ACT-MOMO'})
SET act.name='Kathmandu Momo Tasting Walk', act.category='Cultural',
    act.difficulty='Easy', act.duration_hours=3, act.price_usd=20,
    act.description='Guided street food walk sampling momos across 6+ shops in Thamel and Ason',
    act.tmp_area_id='A-THAM';

MERGE (act:Activity {id:'ACT-JDHAU'})
SET act.name='Bhaktapur Juju Dhau (King Yogurt) Tour', act.category='Cultural',
    act.difficulty='Easy', act.duration_hours=2, act.price_usd=15,
    act.description='Visit clay-pot yogurt makers and taste the famous King Yogurt in Bhaktapur',
    act.tmp_area_id='A-BKSQ';

// Wire food activities to lifecycle
MATCH (act:Activity) WHERE act.id IN ['ACT-NEWF','ACT-THKL','ACT-MOMO','ACT-JDHAU']
MATCH (stg:LifecycleStage {id:'STG-FOO'})
MERGE (act)-[:RELEVANT_TO_STAGE]->(stg);

// Wire food activities to locations
MATCH (act:Activity) WHERE act.tmp_area_id IS NOT NULL AND act.id IN ['ACT-NEWF','ACT-THKL','ACT-MOMO','ACT-JDHAU']
MATCH (a:Area {id: act.tmp_area_id})
MERGE (act)-[:LOCATED_IN]->(a)
WITH act SET act.tmp_area_id = null;

// Wire food activities to best seasons (year-round except monsoon)
MATCH (act:Activity) WHERE act.id IN ['ACT-NEWF','ACT-THKL','ACT-MOMO','ACT-JDHAU']
MATCH (s:Season) WHERE s.id IN ['SEA-SPR','SEA-AUT','SEA-WIN']
MERGE (act)-[:BEST_DURING]->(s);


// ================================================================
//  SUMMARY
// ================================================================
MATCH (r:Restaurant) WHERE NOT r:Cafe AND NOT r:Bakery WITH count(r) AS restaurants
MATCH (cf:Cafe)       WITH restaurants, count(cf) AS cafes
MATCH (bk:Bakery)     WITH restaurants, cafes, count(bk) AS bakeries
MATCH (sfz:StreetFoodZone) WITH restaurants, cafes, bakeries, count(sfz) AS streetfood_zones
MATCH (cu:Cuisine)    WITH restaurants, cafes, bakeries, streetfood_zones, count(cu) AS cuisines
RETURN
  "10_dining_expanded loaded" AS status,
  restaurants, cafes, bakeries, streetfood_zones, cuisines,
  restaurants + cafes + bakeries + streetfood_zones AS total_dining_venues;
