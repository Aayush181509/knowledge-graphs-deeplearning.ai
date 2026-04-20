// =============================================================
// 03_catalog.cypher — Catalog of entities (no rels to geography yet)
// Hotels, Restaurants, Activities, Permits, Insurance, Transport,
// Safety/Rescue, Comms, Cuisines, DietaryOptions, Seasons, Risks,
// LifecycleStages, etc.
// =============================================================

// -------------------- LIFECYCLE STAGES --------------------
UNWIND [
  {id:'STG-PRE', name:'Pre-Arrival',                seq:1},
  {id:'STG-ENT', name:'Entry & Immigration',        seq:2},
  {id:'STG-TRA', name:'Transportation & Mobility',  seq:3},
  {id:'STG-ACC', name:'Accommodation',              seq:4},
  {id:'STG-FOO', name:'Food & Dining',              seq:5},
  {id:'STG-ACT', name:'Activities & Experiences',   seq:6},
  {id:'STG-SAF', name:'Safety & Emergency',         seq:7},
  {id:'STG-FIN', name:'Financial & Insurance',      seq:8},
  {id:'STG-COM', name:'Communication & Connectivity', seq:9},
  {id:'STG-LOC', name:'Local Services',             seq:10},
  {id:'STG-CUL', name:'Cultural & Spiritual',       seq:11},
  {id:'STG-EXT', name:'Exit / Departure',           seq:12}
] AS s
MERGE (st:LifecycleStage {id:s.id})
SET st.name=s.name, st.seq=s.seq;

// -------------------- SEASONS --------------------
UNWIND [
  {id:'SEA-SPR', name:'Spring',  months:'Mar-May'},
  {id:'SEA-SUM', name:'Summer / Monsoon', months:'Jun-Aug'},
  {id:'SEA-AUT', name:'Autumn',  months:'Sep-Nov'},
  {id:'SEA-WIN', name:'Winter',  months:'Dec-Feb'}
] AS s
MERGE (se:Season {id:s.id}) SET se.name=s.name, se.months=s.months;

// -------------------- RISK FACTORS --------------------
UNWIND [
  {id:'RSK-AMS',  name:'Acute Mountain Sickness',  severity:'Moderate', altitude_threshold_m:2500},
  {id:'RSK-HAPE', name:'High Altitude Pulmonary Edema', severity:'Severe', altitude_threshold_m:3500},
  {id:'RSK-HACE', name:'High Altitude Cerebral Edema',  severity:'Critical', altitude_threshold_m:3500},
  {id:'RSK-HYPO', name:'Hypothermia',              severity:'Severe'},
  {id:'RSK-FROST',name:'Frostbite',                severity:'Severe'},
  {id:'RSK-SNOW', name:'Snow Blindness',           severity:'Moderate'},
  {id:'RSK-AVAL', name:'Avalanche',                severity:'Critical'},
  {id:'RSK-LAND', name:'Landslide',                severity:'Severe', season:'Monsoon'},
  {id:'RSK-FLOOD',name:'Flash Flood',              severity:'Severe', season:'Monsoon'},
  {id:'RSK-WLD',  name:'Wildlife Encounter',       severity:'Variable'},
  {id:'RSK-LEECH',name:'Leech Bites',              severity:'Mild',   season:'Monsoon'},
  {id:'RSK-WEAT', name:'Flight Cancellation (Weather)', severity:'Disruptive'}
] AS r
MERGE (rf:RiskFactor {id:r.id})
SET rf.name=r.name, rf.severity=r.severity,
    rf.altitude_threshold_m=r.altitude_threshold_m,
    rf.season=r.season;

// -------------------- CUISINES & DIETARY OPTIONS --------------------
UNWIND [
  {id:'CUI-NEP',name:'Nepali (Dal Bhat, Momo, Sel Roti)'},
  {id:'CUI-NEW',name:'Newari (Yomari, Bara, Choila)'},
  {id:'CUI-THA',name:'Thakali (Black Dal, Buckwheat)'},
  {id:'CUI-TIB',name:'Tibetan (Thukpa, Tingmo, Tsampa)'},
  {id:'CUI-IND',name:'Indian'},
  {id:'CUI-CON',name:'Continental / Western'},
  {id:'CUI-ITA',name:'Italian'},
  {id:'CUI-CHN',name:'Chinese'},
  {id:'CUI-JPN',name:'Japanese'},
  {id:'CUI-KOR',name:'Korean'},
  {id:'CUI-CFE',name:'Cafe / Bakery'}
] AS c MERGE (cu:Cuisine {id:c.id}) SET cu.name=c.name;

UNWIND [
  {id:'DT-VEG', name:'Vegetarian'},
  {id:'DT-VGN', name:'Vegan'},
  {id:'DT-HAL', name:'Halal'},
  {id:'DT-KOS', name:'Kosher'},
  {id:'DT-GLF', name:'Gluten-Free'},
  {id:'DT-JAI', name:'Jain'},
  {id:'DT-NUT', name:'Nut-Free'}
] AS d MERGE (do:DietaryOption {id:d.id}) SET do.name=d.name;

// -------------------- VISAS --------------------
UNWIND [
  {id:'V-T15',name:'Tourist Visa 15-day',  cost_usd:30,  validity_days:15, multi_entry:true},
  {id:'V-T30',name:'Tourist Visa 30-day',  cost_usd:50,  validity_days:30, multi_entry:true},
  {id:'V-T90',name:'Tourist Visa 90-day',  cost_usd:125, validity_days:90, multi_entry:true},
  {id:'V-GRT',name:'Gratis Visa (SAARC, Chinese, etc.)', cost_usd:0, validity_days:30, multi_entry:true},
  {id:'V-INX',name:'India - No Visa Required', cost_usd:0, validity_days:0, multi_entry:true, note:'Indian nationals exempt'}
] AS v MERGE (vi:Visa {id:v.id})
SET vi.name=v.name, vi.cost_usd=v.cost_usd, vi.validity_days=v.validity_days,
    vi.multi_entry=v.multi_entry, vi.note=v.note;

// -------------------- PERMITS --------------------
UNWIND [
  {id:'PMT-TIMS', name:'TIMS Card (Trekkers Information Management System)', region:'All trek zones', cost_npr:2000, mandatory:true, issued_by:'Nepal Tourism Board'},
  {id:'PMT-SNP',  name:'Sagarmatha National Park Entry',                     region:'Khumbu',          cost_npr:3000, issued_by:'DNPWC'},
  {id:'PMT-KPL',  name:'Khumbu Pasang Lhamu Rural Municipality Entry',       region:'Khumbu',          cost_npr:2000, issued_by:'KPLRM'},
  {id:'PMT-ACAP', name:'Annapurna Conservation Area Permit',                 region:'Annapurna',       cost_npr:3000, issued_by:'NTNC'},
  {id:'PMT-MCAP', name:'Manaslu Conservation Area Permit',                   region:'Manaslu',         cost_npr:3000, issued_by:'NTNC'},
  {id:'PMT-LNP',  name:'Langtang National Park Entry',                       region:'Langtang',        cost_npr:3000, issued_by:'DNPWC'},
  {id:'PMT-CNP',  name:'Chitwan National Park Entry',                        region:'Chitwan',         cost_npr:2000, issued_by:'DNPWC'},
  {id:'PMT-RAP-UM',name:'Restricted Area Permit - Upper Mustang',            region:'Upper Mustang',   cost_usd:500,  validity_days:10, min_group_size:2, guide_required:true, issued_by:'Dept. of Immigration'},
  {id:'PMT-RAP-MN',name:'Restricted Area Permit - Manaslu',                  region:'Manaslu',         cost_usd:100,  validity_days:7,  min_group_size:2, guide_required:true, issued_by:'Dept. of Immigration'},
  {id:'PMT-RAP-DO',name:'Restricted Area Permit - Upper Dolpo',              region:'Upper Dolpo',     cost_usd:500,  validity_days:10, min_group_size:2, guide_required:true, issued_by:'Dept. of Immigration'},
  {id:'PMT-CLB-EV',name:'Climbing Permit - Mt. Everest',                     region:'Khumbu',          cost_usd:11000, issued_by:'Dept. of Tourism'},
  {id:'PMT-CLB-NMA',name:'NMA Peak Climbing Permit (Group A)',               region:'Various',         cost_usd:250,  issued_by:'Nepal Mountaineering Association'},
  {id:'PMT-DRN',  name:'Drone Permit (CAAN)',                                region:'Nepal-wide',      cost_npr:5000, issued_by:'CAAN'}
] AS p MERGE (pe:Permit {id:p.id})
SET pe.name=p.name, pe.region=p.region, pe.cost_npr=p.cost_npr, pe.cost_usd=p.cost_usd,
    pe.validity_days=p.validity_days, pe.min_group_size=p.min_group_size,
    pe.guide_required=p.guide_required, pe.issued_by=p.issued_by, pe.mandatory=p.mandatory;

// -------------------- INSURANCE PROVIDERS --------------------
UNWIND [
  {id:'INS-WN', name:'World Nomads',         country:'Australia', covers_helo_to_m:6000, covers_climb:true},
  {id:'INS-IMG',name:'IMG Patriot Adventure',country:'USA',       covers_helo_to_m:6500, covers_climb:true},
  {id:'INS-SW', name:'SafetyWing Nomad Insurance', country:'USA', covers_helo_to_m:4500, covers_climb:false},
  {id:'INS-AXA',name:'AXA Schengen / Travel',country:'France',    covers_helo_to_m:5000, covers_climb:false},
  {id:'INS-GLO',name:'Global Rescue',        country:'USA',       covers_helo_to_m:8848, covers_climb:true},
  {id:'INS-NEP',name:'Nepal Tourist Insurance Pool', country:'Nepal', covers_helo_to_m:3000, covers_climb:false}
] AS i MERGE (ip:InsuranceProvider {id:i.id})
SET ip.name=i.name, ip.country=i.country,
    ip.covers_helo_to_m=i.covers_helo_to_m, ip.covers_climb=i.covers_climb;

// -------------------- AIRLINES --------------------
UNWIND [
  {id:'AL-QR', name:'Qatar Airways',  type:'International'},
  {id:'AL-EK', name:'Emirates',       type:'International'},
  {id:'AL-AI', name:'Air India',      type:'International'},
  {id:'AL-CA', name:'Air China',      type:'International'},
  {id:'AL-TG', name:'Thai Airways',   type:'International'},
  {id:'AL-RA', name:'Nepal Airlines (RNAC)', type:'Both'},
  {id:'AL-BU', name:'Buddha Air',     type:'Domestic'},
  {id:'AL-YT', name:'Yeti Airlines',  type:'Domestic'},
  {id:'AL-TR', name:'Tara Air',       type:'Domestic'},
  {id:'AL-SS', name:'Shree Airlines', type:'Domestic'}
] AS a MERGE (al:Airline {id:a.id}) SET al.name=a.name, al.type=a.type;

// -------------------- HELICOPTER OPERATORS --------------------
UNWIND [
  {id:'HEL-SIM', name:'Simrik Air',           rescue_capable:true,  fleet:6, hub:'Kathmandu'},
  {id:'HEL-AD',  name:'Air Dynasty',           rescue_capable:true,  fleet:4, hub:'Kathmandu'},
  {id:'HEL-KAI', name:'Kailash Helicopter Services', rescue_capable:true, fleet:5, hub:'Kathmandu'},
  {id:'HEL-MTN', name:'Mountain Helicopters',  rescue_capable:true,  fleet:3, hub:'Kathmandu'},
  {id:'HEL-FSH', name:'Fishtail Air',          rescue_capable:true,  fleet:5, hub:'Kathmandu'},
  {id:'HEL-PRA', name:'Prabhu Helicopter',     rescue_capable:false, fleet:2, hub:'Kathmandu'}
] AS h MERGE (he:HelicopterOperator {id:h.id})
SET he.name=h.name, he.rescue_capable=h.rescue_capable, he.fleet=h.fleet, he.hub=h.hub;

// -------------------- BUS / GROUND TRANSPORT --------------------
UNWIND [
  {id:'TR-GLN',  name:'Greenline Tours',    type:'TouristBus',  routes:['KTM-POK','KTM-CHT']},
  {id:'TR-JGD',  name:'Jagadamba Travels',  type:'TouristBus',  routes:['KTM-POK','POK-CHT']},
  {id:'TR-LCL',  name:'Local Microbus',     type:'LocalBus'},
  {id:'TR-PTH',  name:'Pathao Ride Hail',   type:'TaxiHail',    cities:['Kathmandu','Pokhara']},
  {id:'TR-IND',  name:'inDrive Nepal',      type:'TaxiHail',    cities:['Kathmandu','Pokhara','Bharatpur']},
  {id:'TR-MTBR', name:'Hearts & Tears Royal Enfield Rentals', type:'MotorbikeRental', city:'Pokhara'},
  {id:'TR-EVK',  name:'EV Rental Kathmandu', type:'EVRental',   city:'Kathmandu'}
] AS t MERGE (tp:Transportation {id:t.id})
SET tp.name=t.name, tp.type=t.type, tp.routes=t.routes, tp.cities=t.cities, tp.city=t.city;

// -------------------- ACCOMMODATIONS --------------------
// Hotels (no APOC dependency: :Hotel and :Resort handled in two separate UNWINDs)
UNWIND [
  {id:'H-YAK', name:'Hotel Yak & Yeti',          stars:5, low:120, high:300, area_id:'A-THAM',  amenities:['wifi','pool','spa','restaurant']},
  {id:'H-DWK', name:"Dwarika's Hotel",           stars:5, low:280, high:600, area_id:'A-PASH',  amenities:['heritage','wifi','spa','restaurant']},
  {id:'H-EVR', name:'Hotel Everest Kathmandu',   stars:5, low:140, high:280, area_id:'A-THAM',  amenities:['wifi','pool','restaurant']},
  {id:'H-KGH', name:'Kathmandu Guest House',     stars:3, low:35,  high:90,  area_id:'A-THAM',  amenities:['wifi','garden','restaurant']},
  {id:'H-FFB', name:'Fairfield by Marriott Kathmandu', stars:4, low:90, high:160, area_id:'A-THAM', amenities:['wifi','restaurant','gym']},
  {id:'H-PHE', name:'Hotel Pokhara Grande',      stars:5, low:100, high:200, area_id:'A-LKSD',  amenities:['wifi','pool','restaurant']},
  {id:'H-KAS', name:'Hotel Kasthamandap Lumbini',stars:3, low:40,  high:90,  city_id:'CT-LUM',  amenities:['wifi','restaurant']}
] AS h
MERGE (n:Hotel:Accommodation {id:h.id})
SET n.name=h.name, n.star_rating=h.stars,
    n.price_usd_low=h.low, n.price_usd_high=h.high,
    n.amenities=h.amenities,
    n.tmp_area_id=h.area_id, n.tmp_city_id=h.city_id, n.tmp_district_id=h.district_id;

UNWIND [
  {id:'H-FSH', name:'Fishtail Lodge Pokhara',    stars:4, low:130, high:240, area_id:'A-LKSD',    amenities:['wifi','lake-access','restaurant']},
  {id:'H-TGR', name:'Tiger Tops Tharu Lodge',    stars:5, low:250, high:500, district_id:'D-CHT', amenities:['safari','pool','restaurant']},
  {id:'H-BTL', name:'Barahi Jungle Lodge',       stars:4, low:180, high:300, district_id:'D-CHT', amenities:['safari','pool']}
] AS h
MERGE (n:Resort:Accommodation {id:h.id})
SET n.name=h.name, n.star_rating=h.stars,
    n.price_usd_low=h.low, n.price_usd_high=h.high,
    n.amenities=h.amenities,
    n.tmp_area_id=h.area_id, n.tmp_city_id=h.city_id, n.tmp_district_id=h.district_id;

// -------------------- LODGES (Trekking tea-houses) --------------------
UNWIND [
  {id:'LDG-NMC', name:'Namche Panorama Lodge',  altitude_m:3440, area_id:'A-KHMB', price_usd_low:15, price_usd_high:40, has_wifi:true, has_oxygen:true},
  {id:'LDG-DING',name:'Dingboche Sun Rise Lodge',altitude_m:4410, area_id:'A-KHMB', price_usd_low:10, price_usd_high:30, has_wifi:true, has_oxygen:true},
  {id:'LDG-LOB', name:'Lobuche Eco Lodge',       altitude_m:4940, area_id:'A-KHMB', price_usd_low:15, price_usd_high:35, has_wifi:false, has_oxygen:true},
  {id:'LDG-GRP', name:'Gorak Shep Buddha Lodge', altitude_m:5164, area_id:'A-KHMB', price_usd_low:20, price_usd_high:50, has_wifi:false, has_oxygen:true},
  {id:'LDG-MAN', name:'Manang Yak Hotel',        altitude_m:3540, area_id:'A-ANAP', price_usd_low:12, price_usd_high:30, has_wifi:true,  has_oxygen:true},
  {id:'LDG-KGY', name:'Kyanjin Gompa Eco Lodge', altitude_m:3870, area_id:'A-LANG', price_usd_low:10, price_usd_high:25, has_wifi:false, has_oxygen:true}
] AS l MERGE (ld:Lodge:Accommodation {id:l.id})
SET ld.name=l.name, ld.altitude_m=l.altitude_m, ld.tmp_area_id=l.area_id,
    ld.price_usd_low=l.price_usd_low, ld.price_usd_high=l.price_usd_high,
    ld.has_wifi=l.has_wifi, ld.has_oxygen=l.has_oxygen;

// -------------------- HOMESTAYS --------------------
UNWIND [
  {id:'HMS-SIRU', name:'Sirubari Homestay',     district_id:'D-KAS', focus:'Gurung culture', price_usd_low:25, price_usd_high:45},
  {id:'HMS-GHAL', name:'Ghale Gaun Homestay',   district_id:'D-GOR', focus:'Gurung village', price_usd_low:25, price_usd_high:45},
  {id:'HMS-BTH',  name:'Bandipur Old House',    district_id:'D-GOR', focus:'Newari heritage', price_usd_low:30, price_usd_high:60}
] AS h MERGE (hs:Homestay:Accommodation {id:h.id})
SET hs.name=h.name, hs.tmp_district_id=h.district_id, hs.focus=h.focus,
    hs.price_usd_low=h.price_usd_low, hs.price_usd_high=h.price_usd_high;

// -------------------- RESTAURANTS --------------------
UNWIND [
  {id:'R-OR2K', name:'OR2K',                   area_id:'A-THAM', cuisine_id:'CUI-CON', diets:['DT-VEG','DT-VGN'], rating:4.5, price:'$$'},
  {id:'R-KGN',  name:"Krishnarpan (Dwarika's)", area_id:'A-PASH', cuisine_id:'CUI-NEW', diets:['DT-VEG'],         rating:4.7, price:'$$$$'},
  {id:'R-THAM-MMO', name:'Yangling Tibetan Restaurant', area_id:'A-THAM', cuisine_id:'CUI-TIB', diets:['DT-VEG'], rating:4.4, price:'$$'},
  {id:'R-BHO',  name:'Bhojan Griha',           area_id:'A-PASH', cuisine_id:'CUI-NEP', diets:['DT-VEG'],          rating:4.6, price:'$$$'},
  {id:'R-NEW',  name:'Newa Lahana (Patan)',    area_id:'A-PTSQ', cuisine_id:'CUI-NEW', diets:['DT-VEG'],          rating:4.4, price:'$$'},
  {id:'R-MOD',  name:'Moondance Restaurant Pokhara', area_id:'A-LKSD', cuisine_id:'CUI-CON', diets:['DT-VEG','DT-VGN','DT-GLF'], rating:4.5, price:'$$'},
  {id:'R-KOP',  name:'Caffe Concerto Pokhara', area_id:'A-LKSD', cuisine_id:'CUI-ITA', diets:['DT-VEG'],          rating:4.4, price:'$$'},
  {id:'R-LKS-FISH', name:'Lakeside Fish House',area_id:'A-LKSD', cuisine_id:'CUI-NEP', diets:[],                   rating:4.2, price:'$$'},
  {id:'R-CHT-EAT',  name:'Sauraha Riverside BBQ', city_id:'CT-SWR', cuisine_id:'CUI-NEP', diets:['DT-HAL'],        rating:4.3, price:'$$'},
  {id:'R-LUM-SHA',  name:'Sacred Garden Cafe Lumbini', city_id:'CT-LUM', cuisine_id:'CUI-IND', diets:['DT-VEG','DT-JAI'], rating:4.4, price:'$$'}
] AS r MERGE (re:Restaurant {id:r.id})
SET re.name=r.name, re.rating=r.rating, re.price_range=r.price,
    re.tmp_area_id=r.area_id, re.tmp_city_id=r.city_id,
    re.tmp_cuisine_id=r.cuisine_id, re.tmp_diets=r.diets;

// -------------------- ACTIVITIES --------------------
UNWIND [
  // Trekking
  {id:'ACT-EBC',   name:'Everest Base Camp Trek', cat:'Trekking',  difficulty:'Strenuous', max_alt:5545, days:14, guide_required:true,  best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-TIMS','PMT-SNP','PMT-KPL'], risks:['RSK-AMS','RSK-HAPE','RSK-HACE','RSK-HYPO','RSK-WEAT'], price_usd:1400, area_id:'A-KHMB'},
  {id:'ACT-ANC',   name:'Annapurna Circuit Trek', cat:'Trekking',  difficulty:'Strenuous', max_alt:5416, days:16, guide_required:true,  best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-TIMS','PMT-ACAP'], risks:['RSK-AMS','RSK-HAPE','RSK-HYPO'], price_usd:1100, area_id:'A-ANAP'},
  {id:'ACT-ABC',   name:'Annapurna Base Camp Trek', cat:'Trekking', difficulty:'Moderate',  max_alt:4130, days:10, guide_required:true,  best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-TIMS','PMT-ACAP'], risks:['RSK-AMS','RSK-WEAT'], price_usd:850, area_id:'A-ANAP'},
  {id:'ACT-LANG',  name:'Langtang Valley Trek',   cat:'Trekking',  difficulty:'Moderate',  max_alt:4984, days:9,  guide_required:true,  best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-TIMS','PMT-LNP'],  risks:['RSK-AMS','RSK-AVAL'], price_usd:700, area_id:'A-LANG'},
  {id:'ACT-MAN',   name:'Manaslu Circuit Trek',   cat:'Trekking',  difficulty:'Strenuous', max_alt:5106, days:14, guide_required:true,  best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-TIMS','PMT-MCAP','PMT-RAP-MN'], risks:['RSK-AMS','RSK-HAPE'], price_usd:1500, area_id:'A-MANA'},
  {id:'ACT-UMS',   name:'Upper Mustang Trek',     cat:'Trekking',  difficulty:'Moderate',  max_alt:3840, days:12, guide_required:true,  best_seasons:['SEA-SPR','SEA-SUM','SEA-AUT'], permits:['PMT-TIMS','PMT-ACAP','PMT-RAP-UM'], risks:['RSK-AMS','RSK-WEAT'], price_usd:2500, area_id:'A-UMST'},
  {id:'ACT-DOL',   name:'Upper Dolpo Trek',       cat:'Trekking',  difficulty:'Extreme',   max_alt:5360, days:24, guide_required:true,  best_seasons:['SEA-SUM','SEA-AUT'], permits:['PMT-TIMS','PMT-RAP-DO'], risks:['RSK-AMS','RSK-HAPE','RSK-HYPO'], price_usd:4000, area_id:'A-DOLP'},
  {id:'ACT-POON',  name:'Ghorepani Poon Hill Trek', cat:'Trekking',difficulty:'Easy',      max_alt:3210, days:5,  guide_required:true,  best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], permits:['PMT-TIMS','PMT-ACAP'], risks:[], price_usd:400, area_id:'A-ANAP'},

  // Climbing
  {id:'ACT-EVE',   name:'Everest Expedition',     cat:'Mountaineering', difficulty:'Extreme', max_alt:8848, days:60, guide_required:true, best_seasons:['SEA-SPR'], permits:['PMT-CLB-EV','PMT-SNP'], risks:['RSK-AMS','RSK-HAPE','RSK-HACE','RSK-HYPO','RSK-FROST','RSK-AVAL'], price_usd:55000, area_id:'A-KHMB'},
  {id:'ACT-ISLP',  name:'Island Peak Climbing',   cat:'PeakClimbing',   difficulty:'Strenuous', max_alt:6189, days:18, guide_required:true, best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-CLB-NMA','PMT-SNP'], risks:['RSK-AMS','RSK-HAPE','RSK-HYPO'], price_usd:2800, area_id:'A-KHMB'},

  // Adventure
  {id:'ACT-PARA',  name:'Paragliding Sarangkot',  cat:'Adventure', difficulty:'Easy',     max_alt:1600, duration_min:30, best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], price_usd:90, area_id:'A-SARK', risks:['RSK-WEAT']},
  {id:'ACT-BUNG',  name:'Bungee Jump (The Last Resort)', cat:'Adventure', difficulty:'Moderate', duration_min:15, best_seasons:['SEA-SPR','SEA-AUT'], price_usd:120, district_id:'D-SDP'},
  {id:'ACT-RAFT-TR',name:'Trishuli River Rafting (1-2 day)', cat:'Adventure', difficulty:'Easy',  duration_min:480, best_seasons:['SEA-SPR','SEA-AUT'], price_usd:60,  district_id:'D-MKN'},
  {id:'ACT-RAFT-SK',name:'Sun Koshi River Rafting (8 day)', cat:'Adventure', difficulty:'Strenuous', duration_min:5760, best_seasons:['SEA-AUT'], price_usd:600, district_id:'D-SDP'},
  {id:'ACT-RAFT-BK',name:'Bhote Koshi Rafting (1 day)', cat:'Adventure', difficulty:'Moderate', duration_min:360, best_seasons:['SEA-SPR','SEA-AUT'], price_usd:75, district_id:'D-SDP'},
  {id:'ACT-ZIP',   name:'ZipFlyer Pokhara',       cat:'Adventure', difficulty:'Easy',     duration_min:5,  best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], price_usd:80, area_id:'A-SARK'},
  {id:'ACT-MTB-PK',name:'Mountain Biking Pokhara loop', cat:'Adventure', difficulty:'Moderate', days:3, best_seasons:['SEA-SPR','SEA-AUT'], price_usd:250, district_id:'D-KAS'},

  // Wildlife
  {id:'ACT-CHT-SAF', name:'Chitwan Jungle Safari (3D2N)', cat:'Wildlife', difficulty:'Easy', days:3, best_seasons:['SEA-AUT','SEA-WIN','SEA-SPR'], permits:['PMT-CNP'], risks:['RSK-WLD','RSK-LEECH'], price_usd:250, district_id:'D-CHT'},
  {id:'ACT-BRD-SAF', name:'Bardiya Tiger Safari (4D3N)',  cat:'Wildlife', difficulty:'Moderate', days:4, best_seasons:['SEA-AUT','SEA-WIN','SEA-SPR'], risks:['RSK-WLD'], price_usd:450, district_id:'D-BRD'},
  {id:'ACT-BIRD-KO', name:'Koshi Tappu Bird Watching',   cat:'Wildlife', difficulty:'Easy', days:2, best_seasons:['SEA-WIN'], price_usd:180, district_id:'D-SNK'},

  // Cultural / Spiritual
  {id:'ACT-COOK', name:'Newari Cooking Class',        cat:'Cultural', difficulty:'Easy', duration_min:240, best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN','SEA-SUM'], price_usd:45, area_id:'A-DBSQ'},
  {id:'ACT-HER-VAL', name:'Kathmandu Valley Heritage Tour', cat:'Cultural', difficulty:'Easy', days:1, best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], price_usd:60, city_id:'CT-KTM'},
  {id:'ACT-MED-KOP', name:'Kopan Monastery 10-day Meditation', cat:'Spiritual', difficulty:'Moderate', days:10, best_seasons:['SEA-AUT','SEA-WIN','SEA-SPR'], price_usd:300, area_id:'A-BOUD'},
  {id:'ACT-YOG-POK', name:'Purna Yoga Retreat (5-day)',cat:'Spiritual', difficulty:'Easy', days:5, best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], price_usd:450, area_id:'A-LKSD'},
  {id:'ACT-AYR-POK', name:'Ayurveda Treatment Pokhara', cat:'Spiritual', difficulty:'Easy', days:7, best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], price_usd:600, city_id:'CT-POK'},
  {id:'ACT-PIL-MUKT',name:'Muktinath Pilgrimage Tour',cat:'Spiritual', difficulty:'Moderate', days:5, best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-ACAP'], risks:['RSK-AMS'], price_usd:550, area_id:'A-ANAP'},

  // Leisure
  {id:'ACT-BOAT-PHE', name:'Phewa Lake Boating',     cat:'Leisure', difficulty:'Easy', duration_min:60, best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], price_usd:8, area_id:'A-LKSD'},
  {id:'ACT-CABLE-MN', name:'Manakamana Cable Car Ride', cat:'Leisure', difficulty:'Easy', duration_min:10, best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], price_usd:25, district_id:'D-GOR'}
] AS a
MERGE (act:Activity {id:a.id})
SET act.name=a.name, act.category=a.cat, act.difficulty=a.difficulty,
    act.max_altitude_m=a.max_alt, act.duration_days=a.days, act.duration_min=a.duration_min,
    act.guide_required=a.guide_required, act.price_usd=a.price_usd,
    act.tmp_best_seasons=a.best_seasons, act.tmp_permits=a.permits, act.tmp_risks=a.risks,
    act.tmp_area_id=a.area_id, act.tmp_district_id=a.district_id, act.tmp_city_id=a.city_id;

// -------------------- FESTIVALS --------------------
UNWIND [
  {id:'FES-DAS', name:'Dashain',                  season_id:'SEA-AUT', month:'Sep-Oct', religion:'Hindu', national:true},
  {id:'FES-TIH', name:'Tihar (Deepawali)',        season_id:'SEA-AUT', month:'Oct-Nov', religion:'Hindu', national:true},
  {id:'FES-HOL', name:'Holi',                     season_id:'SEA-SPR', month:'Mar',     religion:'Hindu'},
  {id:'FES-IND', name:'Indra Jatra',              season_id:'SEA-AUT', month:'Sep',     religion:'Hindu/Newari', city_id:'CT-KTM'},
  {id:'FES-LOS', name:'Losar (Tibetan New Year)', season_id:'SEA-WIN', month:'Feb-Mar', religion:'Buddhist'},
  {id:'FES-BUD', name:'Buddha Jayanti',           season_id:'SEA-SPR', month:'May',     religion:'Buddhist', city_id:'CT-LUM'},
  {id:'FES-MAH', name:'Maha Shivaratri',          season_id:'SEA-SPR', month:'Feb-Mar', religion:'Hindu', poi_id:'POI-PASH'},
  {id:'FES-EVT', name:'Tenzing-Hillary Everest Marathon', season_id:'SEA-SPR', month:'May 29', sport:true, area_id:'A-KHMB'},
  {id:'FES-HAR', name:'Pokhara Street Festival',  season_id:'SEA-WIN', month:'Dec 28-Jan 1', area_id:'A-LKSD'}
] AS f MERGE (fe:Festival {id:f.id})
SET fe.name=f.name, fe.month=f.month, fe.religion=f.religion, fe.national=f.national,
    fe.tmp_season_id=f.season_id, fe.tmp_city_id=f.city_id, fe.tmp_area_id=f.area_id,
    fe.tmp_poi_id=f.poi_id, fe.sport=f.sport;

// -------------------- HOSPITALS / CLINICS --------------------
UNWIND [
  {id:'HSP-CIWEC', name:'CIWEC Hospital',          area_id:'A-THAM', city_id:'CT-KTM', services:['Trauma','Altitude','Travel Medicine','ICU'], helipad:true,  open_24x7:true,
   accepts:['INS-WN','INS-IMG','INS-SW','INS-AXA','INS-GLO'], coords:point({latitude:27.7224,longitude:85.3164})},
  {id:'HSP-NORV', name:'Norvic International Hospital', city_id:'CT-KTM', services:['Cardiology','Trauma','ICU'], helipad:true, open_24x7:true,
   accepts:['INS-WN','INS-IMG','INS-AXA'], coords:point({latitude:27.6957,longitude:85.3151})},
  {id:'HSP-GRD',  name:'Grande International Hospital', city_id:'CT-KTM', services:['Multi-specialty','Trauma','ICU'], helipad:true, open_24x7:true,
   accepts:['INS-WN','INS-IMG','INS-AXA','INS-GLO'], coords:point({latitude:27.7430,longitude:85.3165})},
  {id:'HSP-MAN-POK',name:'Manipal Teaching Hospital Pokhara', city_id:'CT-POK', services:['Multi-specialty','Trauma'], helipad:false, open_24x7:true,
   accepts:['INS-WN','INS-IMG'], coords:point({latitude:28.2010,longitude:83.9890})},
  {id:'HSP-CHT-MED',name:'Chitwan Medical College', city_id:'CT-BPR', services:['Multi-specialty','Trauma'], helipad:true, open_24x7:true,
   accepts:['INS-WN'], coords:point({latitude:27.6680,longitude:84.4180})},
  // High-altitude aid posts (HRA)
  {id:'HRA-PHE', name:'HRA Aid Post Pheriche',    altitude_m:4371, services:['Altitude Sickness','First Aid'], open_24x7:true, helipad:true,
   coords:point({latitude:27.8950,longitude:86.8200}), area_id:'A-KHMB'},
  {id:'HRA-MAN', name:'HRA Aid Post Manang',      altitude_m:3540, services:['Altitude Sickness','First Aid'], open_24x7:true, helipad:true,
   coords:point({latitude:28.6670,longitude:84.0167}), area_id:'A-ANAP'}
] AS h MERGE (hsp:Hospital {id:h.id})
SET hsp.name=h.name, hsp.services=h.services, hsp.helipad=h.helipad, hsp.open_24x7=h.open_24x7,
    hsp.altitude_m=h.altitude_m, hsp.coords=h.coords,
    hsp.tmp_city_id=h.city_id, hsp.tmp_area_id=h.area_id, hsp.tmp_accepts=h.accepts;

// -------------------- RESCUE SERVICES (separate node) --------------------
UNWIND [
  {id:'RSC-HEL-SIM', name:'Simrik Air Helicopter Rescue', type:'HelicopterRescue', operator_id:'HEL-SIM', radius_km:300, weather_dependent:true, hub:'KTM'},
  {id:'RSC-HEL-AD',  name:'Air Dynasty Helicopter Rescue', type:'HelicopterRescue', operator_id:'HEL-AD',  radius_km:300, weather_dependent:true, hub:'KTM'},
  {id:'RSC-HEL-FSH', name:'Fishtail Air Mountain Rescue',  type:'HelicopterRescue', operator_id:'HEL-FSH', radius_km:300, weather_dependent:true, hub:'KTM'},
  {id:'RSC-HRA',     name:'Himalayan Rescue Association (Mountain Medics)', type:'MountainRescue', radius_km:50, weather_dependent:false, hub:'Pheriche/Manang'},
  {id:'RSC-RIV',     name:'Nepal River Conservation Trust River Rescue',     type:'RiverRescue', radius_km:50, weather_dependent:true, hub:'Trishuli'}
] AS r MERGE (rs:RescueService {id:r.id})
SET rs.name=r.name, rs.type=r.type, rs.radius_km=r.radius_km,
    rs.weather_dependent=r.weather_dependent, rs.hub=r.hub,
    rs.tmp_operator_id=r.operator_id;

// -------------------- POLICE / TOURIST POLICE --------------------
UNWIND [
  {id:'POL-BHK', name:'Tourist Police Bhrikutimandap', city_id:'CT-KTM', languages:['EN','NP','ZH','HI'], contact:'1144'},
  {id:'POL-POK', name:'Tourist Police Pokhara',         city_id:'CT-POK', languages:['EN','NP','ZH','HI'], contact:'+977-61-461022'},
  {id:'POL-TIA', name:'Airport Police Unit TIA',         city_id:'CT-KTM'}
] AS p MERGE (po:PoliceUnit {id:p.id})
SET po.name=p.name, po.languages=p.languages, po.contact=p.contact, po.tmp_city_id=p.city_id;

// -------------------- EMBASSIES (sample) --------------------
UNWIND [
  {id:'EMB-US',  name:'U.S. Embassy Kathmandu',    country:'United States',   contact:'+977-1-4234000'},
  {id:'EMB-UK',  name:'British Embassy Kathmandu', country:'United Kingdom',  contact:'+977-1-4237100'},
  {id:'EMB-IN',  name:'Embassy of India',          country:'India',           contact:'+977-1-4410900'},
  {id:'EMB-CN',  name:'Embassy of China',          country:'China',           contact:'+977-1-4419053'},
  {id:'EMB-AU',  name:'Australian Embassy',        country:'Australia',       contact:'+977-1-4371678'},
  {id:'EMB-JP',  name:'Embassy of Japan',          country:'Japan',           contact:'+977-1-4426680'},
  {id:'EMB-DE',  name:'German Embassy',            country:'Germany',         contact:'+977-1-4217200'},
  {id:'EMB-FR',  name:'French Embassy',            country:'France',          contact:'+977-1-4412332'}
] AS e MERGE (em:Embassy {id:e.id})
SET em.name=e.name, em.country=e.country, em.contact=e.contact, em.tmp_city_id='CT-KTM';

// -------------------- SIM PROVIDERS --------------------
UNWIND [
  {id:'SIM-NCE', name:'Ncell',           coverage_pct:90, supports_4G:true, esim:true,
   tourist_pack_npr:1500, tourist_pack_data_gb:30},
  {id:'SIM-NTC', name:'Nepal Telecom (NTC)', coverage_pct:95, supports_4G:true, esim:false,
   tourist_pack_npr:1200, tourist_pack_data_gb:25, note:'Better coverage in mountains'},
  {id:'SIM-SMR', name:'Smart Cell',       coverage_pct:60, supports_4G:true, esim:false}
] AS s MERGE (sp:SIMProvider {id:s.id})
SET sp.name=s.name, sp.coverage_pct=s.coverage_pct, sp.supports_4G=s.supports_4G,
    sp.esim=s.esim, sp.tourist_pack_npr=s.tourist_pack_npr,
    sp.tourist_pack_data_gb=s.tourist_pack_data_gb, sp.note=s.note;

// -------------------- ATMs / EXCHANGES / WALLETS --------------------
UNWIND [
  {id:'ATM-NAB-THA', name:'Nabil Bank ATM Thamel', city_id:'CT-KTM', area_id:'A-THAM', accepts:['Visa','Mastercard'], max_withdrawal_npr:35000},
  {id:'ATM-SBL-LKS', name:'Standard Chartered ATM Lakeside', city_id:'CT-POK', area_id:'A-LKSD', accepts:['Visa','Mastercard','Amex'], max_withdrawal_npr:35000},
  {id:'ATM-LUM-NB',  name:'Nepal Bank Lumbini', city_id:'CT-LUM'}
] AS a MERGE (at:ATM {id:a.id})
SET at.name=a.name, at.accepts=a.accepts, at.max_withdrawal_npr=a.max_withdrawal_npr,
    at.tmp_city_id=a.city_id, at.tmp_area_id=a.area_id;

UNWIND [
  {id:'EXC-HFX-THA', name:'Himalayan FX Thamel', city_id:'CT-KTM', area_id:'A-THAM'},
  {id:'EXC-LKS-FX',  name:'Lakeside FX Pokhara', city_id:'CT-POK', area_id:'A-LKSD'}
] AS e MERGE (ex:MoneyExchange {id:e.id})
SET ex.name=e.name, ex.tmp_city_id=e.city_id, ex.tmp_area_id=e.area_id;

UNWIND [
  {id:'WAL-ESW',name:'eSewa',  requires_local_kyc:true},
  {id:'WAL-KHL',name:'Khalti', requires_local_kyc:true},
  {id:'WAL-IME',name:'IME Pay',requires_local_kyc:true}
] AS w MERGE (dw:DigitalWallet {id:w.id})
SET dw.name=w.name, dw.requires_local_kyc=w.requires_local_kyc;

// -------------------- TRAVEL AGENCIES --------------------
UNWIND [
  {id:'TA-HG',  name:'Himalayan Glacier Trekking', city_id:'CT-KTM', specialty:'Trekking & Climbing', license:'TAAN'},
  {id:'TA-NTR', name:'Nepal Trekking Routes',      city_id:'CT-KTM', specialty:'Trekking',            license:'TAAN'},
  {id:'TA-MNT', name:'Mountain Monarch',           city_id:'CT-KTM', specialty:'Mountaineering',      license:'NMA'},
  {id:'TA-AET', name:'Asian Eco Trips',            city_id:'CT-POK', specialty:'Adventure & Wildlife',license:'NATTA'},
  {id:'TA-PLG', name:'Pilgrimage Tours Nepal',     city_id:'CT-KTM', specialty:'Pilgrimage',          license:'NATTA'}
] AS ta MERGE (t:TravelAgency {id:ta.id})
SET t.name=ta.name, t.specialty=ta.specialty, t.license=ta.license, t.tmp_city_id=ta.city_id;

// -------------------- GUIDES & PORTERS (sample roster) --------------------
UNWIND [
  {id:'GUI-PEM', name:'Pemba Sherpa',     license:'NMA Climbing', languages:['EN','NP','SHE'], specialties:['Mountaineering','EBC','Island Peak']},
  {id:'GUI-DAW', name:'Dawa Tamang',      license:'TAAN Trekking', languages:['EN','NP','TIB'], specialties:['Annapurna','Manaslu']},
  {id:'GUI-RAM', name:'Ram Bahadur Gurung', license:'TAAN Trekking', languages:['EN','NP'],     specialties:['Annapurna','Mustang']},
  {id:'GUI-CUL', name:'Sushila Maharjan', license:'NATTA Cultural', languages:['EN','NP','NEW'],specialties:['Heritage','Cultural Tours']}
] AS g MERGE (gu:Guide {id:g.id})
SET gu.name=g.name, gu.license=g.license, gu.languages=g.languages, gu.specialties=g.specialties;

UNWIND [
  {id:'POR-TEN', name:'Tenzing Sherpa', max_load_kg:25, region:'Khumbu'},
  {id:'POR-MIN', name:'Mingma Sherpa',  max_load_kg:25, region:'Khumbu'},
  {id:'POR-BIR', name:'Bir Bahadur',    max_load_kg:25, region:'Annapurna'}
] AS p MERGE (po:Porter {id:p.id})
SET po.name=p.name, po.max_load_kg=p.max_load_kg, po.region=p.region;

MATCH (a:Activity)       WITH count(a) AS activities
MATCH (p:Permit)         WITH activities, count(p) AS permits
MATCH (h:Hospital)       WITH activities, permits, count(h) AS hospitals
MATCH (r:RescueService)  WITH activities, permits, hospitals, count(r) AS rescue_services
RETURN "catalog loaded" AS status, activities, permits, hospitals, rescue_services;
