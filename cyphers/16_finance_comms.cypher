// =============================================================
// 16_finance_comms.cypher — Phase 9: Finance & Communication
// Adds ~90+ new nodes:
//   - 12 ATMs (new)
//   - 8  Money Exchanges (new)
//   - 10 Bank Branches
//   - 15 WiFi Hotspots (incl. Everest Link towers)
//   - 6  Internet Cafes
//   - 4  Satellite Phone Rentals
//   - SIM coverage mapping (HAS_COVERAGE relationships)
//   - Full relationship wiring
// All MERGE-based, idempotent.
// =============================================================
// DOES NOT duplicate existing from 03_catalog.cypher:
//   ATMs:     ATM-NAB-THA, ATM-SBL-LKS, ATM-LUM-NB
//   FX:       EXC-HFX-THA, EXC-LKS-FX
//   Wallets:  WAL-ESW, WAL-KHL, WAL-IME
//   SIMs:     SIM-NCE, SIM-NTC, SIM-SMR
// =============================================================


// ============ SCHEMA ============
CREATE CONSTRAINT bankbranch_id      IF NOT EXISTS FOR (n:BankBranch)          REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT wifihotspot_id     IF NOT EXISTS FOR (n:WiFiHotspot)         REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT internetcafe_id    IF NOT EXISTS FOR (n:InternetCafe)        REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT satphonerent_id    IF NOT EXISTS FOR (n:SatellitePhoneRental) REQUIRE n.id IS UNIQUE;


// ================================================================
//  SECTION 1: ATMs (12 new)
// ================================================================

UNWIND [
  // Kathmandu — Thamel (2 more)
  {id:'ATM-HBL-THA', name:'Himalayan Bank ATM Thamel',        city_id:'CT-KTM', area_id:'A-THAM',
   bank_name:'Himalayan Bank', accepts:['Visa','Mastercard','UnionPay'],
   max_withdrawal_npr:35000, working_hours:'24/7',
   coords:point({latitude:27.7152,longitude:85.3118}),
   note:'Reliable, rarely out of cash'},
  {id:'ATM-GBL-THA', name:'Global IME ATM Thamel',            city_id:'CT-KTM', area_id:'A-THAM',
   bank_name:'Global IME Bank', accepts:['Visa','Mastercard'],
   max_withdrawal_npr:35000, working_hours:'24/7',
   coords:point({latitude:27.7148,longitude:85.3125}),
   note:'Near Thamel Chowk, convenient location'},

  // Kathmandu — Boudhanath
  {id:'ATM-NAB-BOU', name:'Nabil Bank ATM Boudhanath',        city_id:'CT-KTM', area_id:'A-BOUD',
   bank_name:'Nabil Bank', accepts:['Visa','Mastercard','JCB'],
   max_withdrawal_npr:35000, working_hours:'24/7',
   coords:point({latitude:27.7215,longitude:85.3618})},

  // Patan
  {id:'ATM-NIC-PAT', name:'NIC Asia ATM Patan',               city_id:'CT-PAT',
   bank_name:'NIC Asia Bank', accepts:['Visa','Mastercard'],
   max_withdrawal_npr:35000, working_hours:'24/7',
   coords:point({latitude:27.6715,longitude:85.3245})},

  // Pokhara (2 more)
  {id:'ATM-NAB-LKS', name:'Nabil Bank ATM Lakeside',          city_id:'CT-POK', area_id:'A-LKSD',
   bank_name:'Nabil Bank', accepts:['Visa','Mastercard','JCB','Amex'],
   max_withdrawal_npr:35000, working_hours:'24/7',
   coords:point({latitude:28.2100,longitude:83.9560})},
  {id:'ATM-HBL-PKR', name:'Himalayan Bank ATM Pokhara New Rd', city_id:'CT-POK',
   bank_name:'Himalayan Bank', accepts:['Visa','Mastercard'],
   max_withdrawal_npr:35000, working_hours:'24/7',
   coords:point({latitude:28.2160,longitude:83.9870})},

  // Sauraha (Chitwan)
  {id:'ATM-NAB-SWR', name:'Nabil Bank ATM Sauraha',           city_id:'CT-SWR',
   bank_name:'Nabil Bank', accepts:['Visa','Mastercard'],
   max_withdrawal_npr:35000, working_hours:'24/7',
   coords:point({latitude:27.5835,longitude:84.4965}),
   note:'Only reliable ATM in Sauraha; bring cash backup'},

  // Namche Bazaar — highest altitude ATM
  {id:'ATM-NAB-NMC', name:'Nabil Bank ATM Namche Bazaar',     city_id:'CT-NMC', area_id:'A-KHMB',
   bank_name:'Nabil Bank', accepts:['Visa','Mastercard'],
   max_withdrawal_npr:20000, working_hours:'9AM-4PM',
   coords:point({latitude:27.8060,longitude:86.7105}),
   note:'Highest altitude ATM in Nepal (3440m). Frequently out of cash in peak season. Max 20,000 NPR/txn'},

  // Lukla
  {id:'ATM-LUK', name:'Lukla ATM (Khumbu Rural)',             city_id:'CT-LKL', area_id:'A-KHMB',
   bank_name:'Khumbu Rural', accepts:['Visa'],
   max_withdrawal_npr:10000, working_hours:'9AM-3PM',
   coords:point({latitude:27.6868,longitude:86.7300}),
   note:'Very unreliable. Do NOT depend on this — bring cash from Kathmandu'},

  // Jomsom
  {id:'ATM-JOM', name:'Agricultural Dev Bank ATM Jomsom',     city_id:'CT-JOM',
   bank_name:'Agricultural Dev Bank', accepts:['Visa'],
   max_withdrawal_npr:10000, working_hours:'10AM-3PM',
   coords:point({latitude:28.7802,longitude:83.7305}),
   note:'Often non-functional. Cash from Pokhara is essential for Mustang trek'},

  // Bhairahawa (Lumbini gateway)
  {id:'ATM-NAB-BHW', name:'Nabil Bank ATM Bhairahawa',       city_id:'CT-BHW',
   bank_name:'Nabil Bank', accepts:['Visa','Mastercard'],
   max_withdrawal_npr:35000, working_hours:'24/7',
   coords:point({latitude:27.5050,longitude:83.4510})},

  // Birgunj (India border)
  {id:'ATM-SBL-BRG', name:'Standard Chartered ATM Birgunj',  city_id:'CT-BRG',
   bank_name:'Standard Chartered', accepts:['Visa','Mastercard','Amex'],
   max_withdrawal_npr:35000, working_hours:'24/7',
   coords:point({latitude:27.0170,longitude:84.8840}),
   note:'Last ATM before India border crossing at Raxaul'}
] AS a MERGE (at:ATM {id:a.id})
SET at.name=a.name, at.bank_name=a.bank_name, at.accepts=a.accepts,
    at.max_withdrawal_npr=a.max_withdrawal_npr, at.working_hours=a.working_hours,
    at.coords=a.coords, at.note=a.note,
    at.tmp_city_id=a.city_id, at.tmp_area_id=a.area_id;


// ================================================================
//  SECTION 2: MONEY EXCHANGES (8 new)
// ================================================================

UNWIND [
  // Airport counters
  {id:'EXC-TIA-ARR', name:'TIA Airport Exchange (Arrivals)',  city_id:'CT-KTM',
   type:'Airport Counter', currencies:['USD','EUR','GBP','AUD','JPY','CNY','INR','THB'],
   spread_pct:3.5, open_hours:'All arrivals flights',
   coords:point({latitude:27.6966,longitude:85.3591}),
   note:'Worst rates — use only for taxi fare. Better rates in Thamel'},
  {id:'EXC-TIA-DEP', name:'TIA Airport Exchange (Departures)', city_id:'CT-KTM',
   type:'Airport Counter', currencies:['USD','EUR','GBP','AUD','JPY','CNY','INR'],
   spread_pct:3.0, open_hours:'All departure flights',
   coords:point({latitude:27.6969,longitude:85.3594}),
   note:'Buy-back NPR to foreign currency. Keep exchange receipts for reconversion'},

  // Thamel (3 more — different operators)
  {id:'EXC-CNT-THA', name:'Central Money Exchange Thamel',    city_id:'CT-KTM', area_id:'A-THAM',
   type:'Licensed Exchange', currencies:['USD','EUR','GBP','AUD','CAD','JPY','CHF','INR','THB','MYR','SGD'],
   spread_pct:1.0, open_hours:'8AM-8PM',
   coords:point({latitude:27.7150,longitude:85.3115}),
   note:'Best rates in Thamel, compare with Himalayan FX nearby'},
  {id:'EXC-UNI-THA', name:'United FX Thamel',                 city_id:'CT-KTM', area_id:'A-THAM',
   type:'Licensed Exchange', currencies:['USD','EUR','GBP','AUD','INR','THB','CNY','KRW'],
   spread_pct:1.2, open_hours:'8AM-8PM',
   coords:point({latitude:27.7155,longitude:85.3122})},
  {id:'EXC-EVR-THA', name:'Everest Money Exchange Thamel',    city_id:'CT-KTM', area_id:'A-THAM',
   type:'Licensed Exchange', currencies:['USD','EUR','GBP','INR','JPY','AUD','CAD'],
   spread_pct:1.5, open_hours:'7AM-9PM',
   coords:point({latitude:27.7145,longitude:85.3128}),
   note:'Longest operating hours among Thamel exchanges'},

  // Pokhara Lakeside
  {id:'EXC-LKS-CNT', name:'Lakeside Central Money Exchange',  city_id:'CT-POK', area_id:'A-LKSD',
   type:'Licensed Exchange', currencies:['USD','EUR','GBP','AUD','INR','THB'],
   spread_pct:1.5, open_hours:'8AM-7PM',
   coords:point({latitude:28.2095,longitude:83.9558})},

  // Bhairahawa (Lumbini visitors, India border)
  {id:'EXC-BHW', name:'Bhairahawa Money Exchange',            city_id:'CT-BHW',
   type:'Licensed Exchange', currencies:['USD','EUR','INR'],
   spread_pct:2.0, open_hours:'9AM-5PM',
   coords:point({latitude:27.5055,longitude:83.4505}),
   note:'Good INR/NPR rates for travelers from India; near Belahiya border'},

  // Birgunj (India border)
  {id:'EXC-BRG', name:'Birgunj Border Exchange',              city_id:'CT-BRG',
   type:'Licensed Exchange', currencies:['INR','USD','EUR'],
   spread_pct:2.0, open_hours:'8AM-6PM',
   coords:point({latitude:27.0165,longitude:84.8835}),
   note:'INR freely exchangeable. No receipt needed for INR ↔ NPR'}
] AS e MERGE (ex:MoneyExchange {id:e.id})
SET ex.name=e.name, ex.type=e.type, ex.currencies=e.currencies,
    ex.spread_pct=e.spread_pct, ex.open_hours=e.open_hours,
    ex.coords=e.coords, ex.note=e.note,
    ex.tmp_city_id=e.city_id, ex.tmp_area_id=e.area_id;


// ================================================================
//  SECTION 3: BANK BRANCHES (10)
// ================================================================

UNWIND [
  // Kathmandu
  {id:'BNK-SCB-KTM', name:'Standard Chartered Kathmandu (Naya Baneshwar)',
   bank_name:'Standard Chartered Nepal', city_id:'CT-KTM',
   services:['wire_transfer','forex','card_replacement','safe_deposit','travel_advisory'],
   languages:['EN','NP','HI'],
   coords:point({latitude:27.6925,longitude:85.3415}),
   note:'Can issue emergency Visa/MC replacements. SWIFT transfers available'},
  {id:'BNK-NAB-KTM', name:'Nabil Bank HQ Kathmandu',
   bank_name:'Nabil Bank', city_id:'CT-KTM',
   services:['wire_transfer','forex','card_replacement','travelers_cheque'],
   languages:['EN','NP'],
   coords:point({latitude:27.7010,longitude:85.3195})},
  {id:'BNK-HBL-KTM', name:'Himalayan Bank Thamel Branch',
   bank_name:'Himalayan Bank', city_id:'CT-KTM', area_id:'A-THAM',
   services:['wire_transfer','forex','card_replacement'],
   languages:['EN','NP'],
   coords:point({latitude:27.7150,longitude:85.3130}),
   note:'Walking distance from most Thamel hotels'},
  {id:'BNK-GBL-KTM', name:'Global IME Bank Durbar Marg',
   bank_name:'Global IME Bank', city_id:'CT-KTM',
   services:['wire_transfer','forex'],
   languages:['EN','NP','HI'],
   coords:point({latitude:27.7120,longitude:85.3195})},

  // Patan
  {id:'BNK-NAB-PAT', name:'Nabil Bank Patan',
   bank_name:'Nabil Bank', city_id:'CT-PAT',
   services:['wire_transfer','forex'],
   languages:['EN','NP'],
   coords:point({latitude:27.6700,longitude:85.3250})},

  // Pokhara
  {id:'BNK-SCB-POK', name:'Standard Chartered Pokhara',
   bank_name:'Standard Chartered Nepal', city_id:'CT-POK',
   services:['wire_transfer','forex','card_replacement'],
   languages:['EN','NP'],
   coords:point({latitude:28.2150,longitude:83.9880}),
   note:'Full forex desk; emergency card replacement within 3-5 days'},
  {id:'BNK-NAB-POK', name:'Nabil Bank Pokhara',
   bank_name:'Nabil Bank', city_id:'CT-POK',
   services:['wire_transfer','forex'],
   languages:['EN','NP'],
   coords:point({latitude:28.2170,longitude:83.9875})},

  // Bharatpur (Chitwan)
  {id:'BNK-NAB-BPR', name:'Nabil Bank Bharatpur',
   bank_name:'Nabil Bank', city_id:'CT-BPR',
   services:['wire_transfer','forex'],
   languages:['EN','NP','HI'],
   coords:point({latitude:27.6760,longitude:84.4320})},

  // Bhairahawa
  {id:'BNK-HBL-BHW', name:'Himalayan Bank Bhairahawa',
   bank_name:'Himalayan Bank', city_id:'CT-BHW',
   services:['wire_transfer','forex'],
   languages:['EN','NP','HI'],
   coords:point({latitude:27.5050,longitude:83.4515})},

  // Biratnagar
  {id:'BNK-SCB-BRT', name:'Standard Chartered Biratnagar',
   bank_name:'Standard Chartered Nepal', city_id:'CT-BRT',
   services:['wire_transfer','forex','card_replacement'],
   languages:['EN','NP','HI'],
   coords:point({latitude:26.4465,longitude:87.2720})}
] AS b MERGE (bk:BankBranch {id:b.id})
SET bk.name=b.name, bk.bank_name=b.bank_name, bk.services=b.services,
    bk.languages=b.languages, bk.coords=b.coords, bk.note=b.note,
    bk.tmp_city_id=b.city_id, bk.tmp_area_id=b.area_id;


// ================================================================
//  SECTION 4: WiFi HOTSPOTS (15)
// ================================================================

UNWIND [
  // Everest Link towers — Khumbu region
  {id:'WIFI-EL-LUK',  name:'Everest Link WiFi — Lukla',             area_id:'A-KHMB',
   provider:'Everest Link', speed_mbps:2, cost_per_hour_npr:null, cost_per_day_npr:600,
   coverage_area:'Lukla village', altitude_m:2860,
   coords:point({latitude:27.6870,longitude:86.7300}),
   note:'First Everest Link tower on EBC route. Buy card at lodge reception'},
  {id:'WIFI-EL-PHK',  name:'Everest Link WiFi — Phakding',          area_id:'A-KHMB',
   provider:'Everest Link', speed_mbps:2, cost_per_day_npr:600,
   coverage_area:'Phakding village', altitude_m:2610,
   coords:point({latitude:27.7460,longitude:86.7140})},
  {id:'WIFI-EL-NMC',  name:'Everest Link WiFi — Namche Bazaar',     area_id:'A-KHMB',
   provider:'Everest Link', speed_mbps:5, cost_per_day_npr:600,
   coverage_area:'Namche Bazaar village', altitude_m:3440,
   coords:point({latitude:27.8060,longitude:86.7105}),
   note:'Strongest signal in Khumbu. Multi-day passes available at better rates'},
  {id:'WIFI-EL-TNG',  name:'Everest Link WiFi — Tengboche',         area_id:'A-KHMB',
   provider:'Everest Link', speed_mbps:1, cost_per_day_npr:700,
   coverage_area:'Tengboche monastery area', altitude_m:3867,
   coords:point({latitude:27.8368,longitude:86.7640})},
  {id:'WIFI-EL-DIN',  name:'Everest Link WiFi — Dingboche',         area_id:'A-KHMB',
   provider:'Everest Link', speed_mbps:1, cost_per_day_npr:700,
   coverage_area:'Dingboche village', altitude_m:4410,
   coords:point({latitude:27.8930,longitude:86.8320})},
  {id:'WIFI-EL-LBJ',  name:'Everest Link WiFi — Lobuche',           area_id:'A-KHMB',
   provider:'Everest Link', speed_mbps:0.5, cost_per_day_npr:800,
   coverage_area:'Lobuche settlement', altitude_m:4940,
   coords:point({latitude:27.9490,longitude:86.8110}),
   note:'Weak signal, intermittent. Last WiFi before EBC'},
  {id:'WIFI-EL-GOR',  name:'Everest Link WiFi — Gorak Shep',        area_id:'A-KHMB',
   provider:'Everest Link', speed_mbps:0.3, cost_per_day_npr:900,
   coverage_area:'Gorak Shep settlement', altitude_m:5164,
   coords:point({latitude:27.9800,longitude:86.8290}),
   note:'Highest altitude WiFi in the world. Very slow, mainly messaging'},

  // Nepal Telecom WiFi zones
  {id:'WIFI-NTC-TIA', name:'Nepal Telecom WiFi — TIA Airport',      city_id:'CT-KTM',
   provider:'Nepal Telecom', speed_mbps:10, cost_per_hour_npr:0,
   coverage_area:'TIA domestic + international terminals', altitude_m:1338,
   coords:point({latitude:27.6966,longitude:85.3591}),
   note:'Free 30-min WiFi with NTC SIM activation. Slow during peak hours'},
  {id:'WIFI-NTC-PKR', name:'Nepal Telecom WiFi — Pokhara Airport',  city_id:'CT-POK',
   provider:'Nepal Telecom', speed_mbps:5, cost_per_hour_npr:0,
   coverage_area:'Pokhara Regional Airport terminal',
   coords:point({latitude:28.2001,longitude:83.9820}),
   note:'Free WiFi, limited bandwidth'},

  // Hotel/area based WiFi zones
  {id:'WIFI-THA-ZN',  name:'Thamel WiFi Zone (Municipality)',       city_id:'CT-KTM', area_id:'A-THAM',
   provider:'KMC Smart City', speed_mbps:5, cost_per_hour_npr:0,
   coverage_area:'Main Thamel strip (300m radius)',
   coords:point({latitude:27.7152,longitude:85.3120}),
   note:'Free municipal WiFi — requires phone number registration. Spotty coverage'},
  {id:'WIFI-LKS-ZN',  name:'Lakeside WiFi Zone',                    city_id:'CT-POK', area_id:'A-LKSD',
   provider:'Pokhara Metro', speed_mbps:3, cost_per_hour_npr:0,
   coverage_area:'Lakeside main road (500m stretch)',
   coords:point({latitude:28.2095,longitude:83.9555}),
   note:'Free but very slow. Most cafes have better WiFi'},

  // Annapurna Circuit — limited WiFi
  {id:'WIFI-MAN-AC',   name:'WiFi — Manang Village',                area_id:'A-ANAP',
   provider:'Local ISP', speed_mbps:1, cost_per_day_npr:500,
   coverage_area:'Manang village center', altitude_m:3540,
   coords:point({latitude:28.6660,longitude:84.0190}),
   note:'Best WiFi on Annapurna Circuit. Satellite backhaul'},
  {id:'WIFI-JOM',      name:'WiFi — Jomsom',                        city_id:'CT-JOM',
   provider:'NTC Broadband', speed_mbps:3, cost_per_day_npr:300,
   coverage_area:'Jomsom town', altitude_m:2720,
   coords:point({latitude:28.7800,longitude:83.7300}),
   note:'Decent speeds via fiber to Jomsom. Available at most guesthouses'},

  // Lumbini
  {id:'WIFI-LUM',      name:'WiFi — Lumbini Sacred Garden',         city_id:'CT-LUM',
   provider:'Nepal Telecom', speed_mbps:5, cost_per_hour_npr:0,
   coverage_area:'Lumbini Development Trust zone',
   coords:point({latitude:27.4830,longitude:83.2760}),
   note:'Free WiFi in main pilgrim areas'}
] AS w MERGE (wf:WiFiHotspot {id:w.id})
SET wf:Location,
    wf.name=w.name, wf.provider=w.provider, wf.speed_mbps=w.speed_mbps,
    wf.cost_per_hour_npr=w.cost_per_hour_npr, wf.cost_per_day_npr=w.cost_per_day_npr,
    wf.coverage_area=w.coverage_area, wf.altitude_m=w.altitude_m,
    wf.coords=w.coords, wf.note=w.note,
    wf.tmp_city_id=w.city_id, wf.tmp_area_id=w.area_id;


// ================================================================
//  SECTION 5: INTERNET CAFES (6)
// ================================================================

UNWIND [
  {id:'IC-THA1', name:'Thamel Internet & Print Hub',       city_id:'CT-KTM', area_id:'A-THAM',
   services:['internet','printing','scanning','phone_charging','passport_photo'],
   speed_mbps:20, price_per_hour_npr:100,
   coords:point({latitude:27.7150,longitude:85.3118}),
   note:'A4 color print NPR 30/page. Passport photos NPR 200/set'},
  {id:'IC-THA2', name:'Cyber Zone Thamel',                 city_id:'CT-KTM', area_id:'A-THAM',
   services:['internet','printing','scanning','fax','lamination'],
   speed_mbps:15, price_per_hour_npr:80,
   coords:point({latitude:27.7155,longitude:85.3125})},
  {id:'IC-BOU',  name:'Boudha Net Cafe',                   city_id:'CT-KTM', area_id:'A-BOUD',
   services:['internet','printing','scanning'],
   speed_mbps:10, price_per_hour_npr:100,
   coords:point({latitude:27.7218,longitude:85.3622})},
  {id:'IC-LKS1', name:'Lakeside Internet Pokhara',         city_id:'CT-POK', area_id:'A-LKSD',
   services:['internet','printing','scanning','phone_charging','SIM_activation'],
   speed_mbps:15, price_per_hour_npr:100,
   coords:point({latitude:28.2092,longitude:83.9560}),
   note:'Also helps tourists activate SIM cards and register for permits online'},
  {id:'IC-LKS2', name:'Pokhara Digital Center',            city_id:'CT-POK', area_id:'A-LKSD',
   services:['internet','printing','scanning','photocopy','passport_photo'],
   speed_mbps:20, price_per_hour_npr:80,
   coords:point({latitude:28.2098,longitude:83.9555})},
  {id:'IC-NMC',  name:'Namche Internet Cafe',              city_id:'CT-NMC', area_id:'A-KHMB',
   services:['internet','phone_charging','printing'],
   speed_mbps:2, price_per_hour_npr:500,
   coords:point({latitude:27.8058,longitude:86.7110}),
   note:'Slowest and most expensive — uses Everest Link backhaul. Bring patience'}
] AS ic MERGE (cafe:InternetCafe {id:ic.id})
SET cafe.name=ic.name, cafe.services=ic.services, cafe.speed_mbps=ic.speed_mbps,
    cafe.price_per_hour_npr=ic.price_per_hour_npr,
    cafe.coords=ic.coords, cafe.note=ic.note,
    cafe.tmp_city_id=ic.city_id, cafe.tmp_area_id=ic.area_id;


// ================================================================
//  SECTION 6: SATELLITE PHONE RENTALS (4)
// ================================================================

UNWIND [
  {id:'SAT-HGT', name:'Himalayan Glacier Sat-Phone Rental',
   city_id:'CT-KTM', area_id:'A-THAM',
   device_types:['Thuraya XT-Lite','Iridium 9555'],
   cost_per_day_usd:8, deposit_usd:500, call_cost_per_min_usd:1.5,
   coverage_type:'Global (Iridium) / Asia-Pacific (Thuraya)',
   coords:point({latitude:27.7148,longitude:85.3115}),
   note:'Available from Himalayan Glacier trekking agency. Book 2 days in advance'},
  {id:'SAT-NTR', name:'Nepal Trekking Routes Sat-Phone',
   city_id:'CT-KTM', area_id:'A-THAM',
   device_types:['Iridium 9575 Extreme'],
   cost_per_day_usd:10, deposit_usd:600, call_cost_per_min_usd:1.2,
   coverage_type:'Global (Iridium)',
   coords:point({latitude:27.7152,longitude:85.3120}),
   note:'Waterproof Iridium model, ideal for mountaineering expeditions'},
  {id:'SAT-MNT', name:'Mountain Monarch Expedition Comms',
   city_id:'CT-KTM',
   device_types:['Iridium 9555','Garmin inReach Mini'],
   cost_per_day_usd:12, deposit_usd:700, call_cost_per_min_usd:1.0,
   coverage_type:'Global (Iridium + Garmin)',
   coords:point({latitude:27.7120,longitude:85.3140}),
   note:'Garmin inReach for SOS tracking — popular for Everest expeditions'},
  {id:'SAT-GLO', name:'Global Rescue Communication Kit',
   city_id:'CT-KTM',
   device_types:['Iridium 9575','Personal Locator Beacon (PLB)'],
   cost_per_day_usd:15, deposit_usd:800, call_cost_per_min_usd:0,
   coverage_type:'Global (Iridium) + PLB emergency',
   coords:point({latitude:27.7150,longitude:85.3120}),
   note:'Includes PLB for direct rescue alert. Premium but safest option for 8000m peaks'}
] AS sp MERGE (sr:SatellitePhoneRental {id:sp.id})
SET sr.name=sp.name, sr.device_types=sp.device_types,
    sr.cost_per_day_usd=sp.cost_per_day_usd, sr.deposit_usd=sp.deposit_usd,
    sr.call_cost_per_min_usd=sp.call_cost_per_min_usd,
    sr.coverage_type=sp.coverage_type, sr.coords=sp.coords, sr.note=sp.note,
    sr.tmp_city_id=sp.city_id, sr.tmp_area_id=sp.area_id;


// ================================================================
//  SECTION 7: RESOLVE RELATIONSHIPS — Geography
// ================================================================

// ATMs → Cities
MATCH (at:ATM) WHERE at.tmp_city_id IS NOT NULL
MATCH (c:City {id:at.tmp_city_id})
MERGE (at)-[:LOCATED_IN]->(c)
WITH at SET at.tmp_city_id = null;

// ATMs → Areas
MATCH (at:ATM) WHERE at.tmp_area_id IS NOT NULL
MATCH (a:Area {id:at.tmp_area_id})
MERGE (at)-[:LOCATED_IN]->(a)
WITH at SET at.tmp_area_id = null;

// Money Exchanges → Cities
MATCH (ex:MoneyExchange) WHERE ex.tmp_city_id IS NOT NULL
MATCH (c:City {id:ex.tmp_city_id})
MERGE (ex)-[:LOCATED_IN]->(c)
WITH ex SET ex.tmp_city_id = null;

// Money Exchanges → Areas
MATCH (ex:MoneyExchange) WHERE ex.tmp_area_id IS NOT NULL
MATCH (a:Area {id:ex.tmp_area_id})
MERGE (ex)-[:LOCATED_IN]->(a)
WITH ex SET ex.tmp_area_id = null;

// Bank Branches → Cities
MATCH (bk:BankBranch) WHERE bk.tmp_city_id IS NOT NULL
MATCH (c:City {id:bk.tmp_city_id})
MERGE (bk)-[:LOCATED_IN]->(c)
WITH bk SET bk.tmp_city_id = null;

// Bank Branches → Areas
MATCH (bk:BankBranch) WHERE bk.tmp_area_id IS NOT NULL
MATCH (a:Area {id:bk.tmp_area_id})
MERGE (bk)-[:LOCATED_IN]->(a)
WITH bk SET bk.tmp_area_id = null;

// WiFi Hotspots → Cities
MATCH (wf:WiFiHotspot) WHERE wf.tmp_city_id IS NOT NULL
MATCH (c:City {id:wf.tmp_city_id})
MERGE (wf)-[:LOCATED_IN]->(c)
WITH wf SET wf.tmp_city_id = null;

// WiFi Hotspots → Areas
MATCH (wf:WiFiHotspot) WHERE wf.tmp_area_id IS NOT NULL
MATCH (a:Area {id:wf.tmp_area_id})
MERGE (wf)-[:LOCATED_IN]->(a)
WITH wf SET wf.tmp_area_id = null;

// Internet Cafes → Cities
MATCH (ic:InternetCafe) WHERE ic.tmp_city_id IS NOT NULL
MATCH (c:City {id:ic.tmp_city_id})
MERGE (ic)-[:LOCATED_IN]->(c)
WITH ic SET ic.tmp_city_id = null;

// Internet Cafes → Areas
MATCH (ic:InternetCafe) WHERE ic.tmp_area_id IS NOT NULL
MATCH (a:Area {id:ic.tmp_area_id})
MERGE (ic)-[:LOCATED_IN]->(a)
WITH ic SET ic.tmp_area_id = null;

// Satellite Phone Rentals → Cities
MATCH (sr:SatellitePhoneRental) WHERE sr.tmp_city_id IS NOT NULL
MATCH (c:City {id:sr.tmp_city_id})
MERGE (sr)-[:LOCATED_IN]->(c)
WITH sr SET sr.tmp_city_id = null;

// Satellite Phone Rentals → Areas
MATCH (sr:SatellitePhoneRental) WHERE sr.tmp_area_id IS NOT NULL
MATCH (a:Area {id:sr.tmp_area_id})
MERGE (sr)-[:LOCATED_IN]->(a)
WITH sr SET sr.tmp_area_id = null;


// ================================================================
//  SECTION 8: SIM COVERAGE MAPPING
// ================================================================

// NTC — good coverage to 4500m
// Khumbu — 4G in Lukla/Namche, 3G to Tengboche, 2G to Dingboche, none above
MATCH (ntc:SIMProvider {id:'SIM-NTC'})
MATCH (c:City) WHERE c.id IN ['CT-KTM','CT-PAT','CT-BKT','CT-POK','CT-BPR','CT-SWR',
  'CT-LUM','CT-BHW','CT-BRG','CT-JOM','CT-LKL','CT-NMC','CT-BRT','CT-NPG']
MERGE (ntc)-[:HAS_COVERAGE {level:'4G'}]->(c);

// NTC 3G in trekking areas up to ~3800m
MATCH (ntc:SIMProvider {id:'SIM-NTC'})
MATCH (wf:WiFiHotspot) WHERE wf.id IN ['WIFI-EL-TNG']
MERGE (ntc)-[:HAS_COVERAGE {level:'3G', note:'Weak signal, voice only above Tengboche'}]->(wf);

// NTC 2G in high Khumbu
MATCH (ntc:SIMProvider {id:'SIM-NTC'})
MATCH (wf:WiFiHotspot) WHERE wf.id IN ['WIFI-EL-DIN']
MERGE (ntc)-[:HAS_COVERAGE {level:'2G', note:'SMS only, no data'}]->(wf);

// NTC no coverage above Dingboche
MATCH (ntc:SIMProvider {id:'SIM-NTC'})
MATCH (wf:WiFiHotspot) WHERE wf.id IN ['WIFI-EL-LBJ','WIFI-EL-GOR']
MERGE (ntc)-[:HAS_COVERAGE {level:'none', note:'No NTC signal — satellite phone or Everest Link WiFi only'}]->(wf);

// NTC on Annapurna Circuit
MATCH (ntc:SIMProvider {id:'SIM-NTC'})
MATCH (wf:WiFiHotspot {id:'WIFI-MAN-AC'})
MERGE (ntc)-[:HAS_COVERAGE {level:'2G', note:'Intermittent 2G in Manang village'}]->(wf);

MATCH (ntc:SIMProvider {id:'SIM-NTC'})
MATCH (wf:WiFiHotspot {id:'WIFI-JOM'})
MERGE (ntc)-[:HAS_COVERAGE {level:'4G', note:'Good NTC coverage in Jomsom — fiber link'}]->(wf);

// Ncell — good in cities, poor above 3500m
MATCH (ncell:SIMProvider {id:'SIM-NCE'})
MATCH (c:City) WHERE c.id IN ['CT-KTM','CT-PAT','CT-BKT','CT-POK','CT-BPR','CT-SWR',
  'CT-LUM','CT-BHW','CT-BRG','CT-BRT','CT-NPG']
MERGE (ncell)-[:HAS_COVERAGE {level:'4G'}]->(c);

// Ncell limited in trekking gateways
MATCH (ncell:SIMProvider {id:'SIM-NCE'})
MATCH (c:City) WHERE c.id IN ['CT-LKL','CT-NMC','CT-JOM']
MERGE (ncell)-[:HAS_COVERAGE {level:'3G', note:'Ncell weak in mountain gateways'}]->(c);

// Ncell — no coverage above Namche
MATCH (ncell:SIMProvider {id:'SIM-NCE'})
MATCH (wf:WiFiHotspot) WHERE wf.id IN ['WIFI-EL-TNG','WIFI-EL-DIN','WIFI-EL-LBJ','WIFI-EL-GOR']
MERGE (ncell)-[:HAS_COVERAGE {level:'none', note:'No Ncell signal above Namche Bazaar'}]->(wf);

// Smart Cell — cities only
MATCH (sc:SIMProvider {id:'SIM-SMR'})
MATCH (c:City) WHERE c.id IN ['CT-KTM','CT-PAT','CT-BKT','CT-POK','CT-BPR','CT-BRT']
MERGE (sc)-[:HAS_COVERAGE {level:'4G'}]->(c);


// ================================================================
//  SECTION 9: DIGITAL WALLET ACCEPTANCE
// ================================================================

// Wire digital wallets to places that commonly accept them
// Most restaurants, cafes, hotels in major cities accept eSewa/Khalti
MATCH (w:DigitalWallet) WHERE w.id IN ['WAL-ESW','WAL-KHL']
MATCH (c:City) WHERE c.id IN ['CT-KTM','CT-PAT','CT-BKT','CT-POK','CT-BPR']
MERGE (w)-[:ACCEPTED_IN]->(c);

// IME Pay broader reach (remittance network)
MATCH (w:DigitalWallet {id:'WAL-IME'})
MATCH (c:City) WHERE c.id IN ['CT-KTM','CT-PAT','CT-BKT','CT-POK','CT-BPR','CT-SWR',
  'CT-LUM','CT-BHW','CT-BRG','CT-BRT','CT-NPG']
MERGE (w)-[:ACCEPTED_IN]->(c);


// ================================================================
//  SECTION 10: LIFECYCLE STAGE BINDINGS
// ================================================================

// ATMs, exchanges, banks → STG-FIN (financial planning)
MATCH (at:ATM), (stg:LifecycleStage {id:'STG-FIN'})
MERGE (at)-[:RELEVANT_TO_STAGE]->(stg);

MATCH (ex:MoneyExchange), (stg:LifecycleStage {id:'STG-FIN'})
MERGE (ex)-[:RELEVANT_TO_STAGE]->(stg);

MATCH (bk:BankBranch), (stg:LifecycleStage {id:'STG-FIN'})
MERGE (bk)-[:RELEVANT_TO_STAGE]->(stg);

// Digital wallets → STG-FIN
MATCH (w:DigitalWallet), (stg:LifecycleStage {id:'STG-FIN'})
MERGE (w)-[:RELEVANT_TO_STAGE]->(stg);

// WiFi, internet cafes, SIMs, sat-phones → STG-COM (communication)
MATCH (wf:WiFiHotspot), (stg:LifecycleStage {id:'STG-COM'})
MERGE (wf)-[:RELEVANT_TO_STAGE]->(stg);

MATCH (ic:InternetCafe), (stg:LifecycleStage {id:'STG-COM'})
MERGE (ic)-[:RELEVANT_TO_STAGE]->(stg);

MATCH (sp:SIMProvider), (stg:LifecycleStage {id:'STG-COM'})
MERGE (sp)-[:RELEVANT_TO_STAGE]->(stg);

MATCH (sr:SatellitePhoneRental), (stg:LifecycleStage {id:'STG-COM'})
MERGE (sr)-[:RELEVANT_TO_STAGE]->(stg);

// Airport exchange → STG-ENT (entry stage)
MATCH (ex:MoneyExchange) WHERE ex.id IN ['EXC-TIA-ARR','EXC-TIA-DEP']
MATCH (stg:LifecycleStage {id:'STG-ENT'})
MERGE (ex)-[:RELEVANT_TO_STAGE]->(stg);

// Sat-phone rentals → STG-SAF (safety — emergency comms)
MATCH (sr:SatellitePhoneRental), (stg:LifecycleStage {id:'STG-SAF'})
MERGE (sr)-[:RELEVANT_TO_STAGE]->(stg);


// ================================================================
//  SECTION 11: CROSS-LINKS
// ================================================================

// Sat-phone rentals linked to corresponding travel agencies
MATCH (sr:SatellitePhoneRental {id:'SAT-HGT'}), (ta:TravelAgency {id:'TA-HG'})
MERGE (sr)-[:PROVIDED_BY]->(ta);

MATCH (sr:SatellitePhoneRental {id:'SAT-NTR'}), (ta:TravelAgency {id:'TA-NTR'})
MERGE (sr)-[:PROVIDED_BY]->(ta);

MATCH (sr:SatellitePhoneRental {id:'SAT-MNT'}), (ta:TravelAgency {id:'TA-MNT'})
MERGE (sr)-[:PROVIDED_BY]->(ta);

MATCH (sr:SatellitePhoneRental {id:'SAT-GLO'}), (rs:RescueService {id:'RSC-GLO'})
MERGE (sr)-[:PROVIDED_BY]->(rs);

// Everest Link WiFi serves Khumbu trekkers
MATCH (wf:WiFiHotspot) WHERE wf.provider = 'Everest Link'
MATCH (a:Area {id:'A-KHMB'})
MERGE (wf)-[:SERVES_TREKKERS_TO]->(a);

// Bank branches that do card replacement → useful for safety/emergency
MATCH (bk:BankBranch) WHERE 'card_replacement' IN bk.services
MATCH (stg:LifecycleStage {id:'STG-SAF'})
MERGE (bk)-[:RELEVANT_TO_STAGE]->(stg);


// ================================================================
//  SUMMARY
// ================================================================
MATCH (at:ATM)                  WITH count(at) AS atms
MATCH (ex:MoneyExchange)        WITH atms, count(ex) AS exchanges
MATCH (bk:BankBranch)           WITH atms, exchanges, count(bk) AS banks
MATCH (wf:WiFiHotspot)          WITH atms, exchanges, banks, count(wf) AS wifi
MATCH (ic:InternetCafe)         WITH atms, exchanges, banks, wifi, count(ic) AS cafes
MATCH (sr:SatellitePhoneRental) WITH atms, exchanges, banks, wifi, cafes, count(sr) AS satphones
MATCH (sp:SIMProvider)          WITH atms, exchanges, banks, wifi, cafes, satphones, count(sp) AS sims
MATCH (dw:DigitalWallet)        WITH atms, exchanges, banks, wifi, cafes, satphones, sims, count(dw) AS wallets
RETURN
  "16_finance_comms loaded" AS status,
  atms, exchanges, banks, wifi, cafes, satphones, sims, wallets,
  atms + exchanges + banks + wifi + cafes + satphones + sims + wallets AS total_finance_comms_nodes;
