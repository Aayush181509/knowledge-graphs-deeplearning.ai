// =============================================================
// 11_activities_expanded.cypher — Phase 4: Activities & Experiences
// Adds ~120 new nodes:
//   - 15 Trekking activities
//   - 10 Peak Climbing / Mountaineering
//   - 5  Rafting / Kayaking
//   - 10 Adventure Sports
//   - 5  Wildlife
//   - 12 Cultural experiences
//   - 8  Spiritual / Healing
//   - 3  Casino activities
//   - 4  Marathons / Races
//   - 5  Event Venues
//   - 15 Festivals
// All MERGE-based, idempotent.
// =============================================================
// DOES NOT duplicate existing activities from 03_catalog.cypher:
//   ACT-EBC, ACT-ANC, ACT-ABC, ACT-LANG, ACT-MAN, ACT-UMS, ACT-DOL,
//   ACT-POON, ACT-EVE, ACT-ISLP, ACT-PARA, ACT-BUNG, ACT-RAFT-TR,
//   ACT-RAFT-SK, ACT-RAFT-BK, ACT-ZIP, ACT-MTB-PK, ACT-CHT-SAF,
//   ACT-BRD-SAF, ACT-BIRD-KO, ACT-COOK, ACT-HER-VAL, ACT-MED-KOP,
//   ACT-YOG-POK, ACT-AYR-POK, ACT-PIL-MUKT, ACT-BOAT-PHE, ACT-CABLE-MN
// DOES NOT duplicate from 10_dining_expanded.cypher:
//   ACT-NEWF, ACT-THKL, ACT-MOMO, ACT-JDHAU
// Existing festivals: FES-DAS, FES-TIH, FES-HOL, FES-IND, FES-LOS,
//   FES-BUD, FES-MAH, FES-EVT, FES-HAR
// =============================================================


// ============ SCHEMA ============
CREATE CONSTRAINT eventvenue_id IF NOT EXISTS FOR (n:EventVenue) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT casino_id    IF NOT EXISTS FOR (n:Casino)     REQUIRE n.id IS UNIQUE;


// ================================================================
//  SECTION 1: TREKKING (15 new)
// ================================================================

UNWIND [
  {id:'ACT-KBC',  name:'Kanchenjunga Base Camp Trek',     cat:'Trekking', difficulty:'Strenuous', max_alt:5143, days:22, guide_required:true,
   best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-TIMS','PMT-RAP-KN'], risks:['RSK-AMS','RSK-HAPE','RSK-HYPO','RSK-WEAT'],
   price_usd:2200, district_id:'D-TAP', description:'Remote trek to Kanchenjunga North/South base camps through pristine forests'},

  {id:'ACT-MKL',  name:'Makalu Base Camp Trek',           cat:'Trekking', difficulty:'Strenuous', max_alt:5000, days:18, guide_required:true,
   best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-TIMS','PMT-RAP-MK'], risks:['RSK-AMS','RSK-HAPE','RSK-HYPO'],
   price_usd:1800, district_id:'D-SNK', description:'Wild and remote trek to the base of the fifth highest mountain'},

  {id:'ACT-MARD', name:'Mardi Himal Trek',                cat:'Trekking', difficulty:'Moderate', max_alt:4500, days:6, guide_required:true,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], permits:['PMT-TIMS','PMT-ACAP'], risks:['RSK-AMS'],
   price_usd:450, area_id:'A-ANAP', description:'Short & stunning ridge trek with close Machhapuchhre views'},

  {id:'ACT-MOHA', name:'Mohare Danda Trek',               cat:'Trekking', difficulty:'Easy', max_alt:3300, days:5, guide_required:true,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], permits:['PMT-TIMS','PMT-ACAP'], risks:[],
   price_usd:350, area_id:'A-ANAP', description:'Community-run trek with panoramic Annapurna/Dhaulagiri views'},

  {id:'ACT-PIKE', name:'Pikey Peak Trek',                  cat:'Trekking', difficulty:'Moderate', max_alt:4065, days:7, guide_required:true,
   best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-TIMS'], risks:['RSK-AMS'],
   price_usd:500, district_id:'D-SLK', description:'Classic Sherpa country with Everest views from a lower altitude'},

  {id:'ACT-TAMT', name:'Tamang Heritage Trail',            cat:'Trekking', difficulty:'Easy', max_alt:3165, days:7, guide_required:true,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], permits:['PMT-TIMS','PMT-LNP'], risks:[],
   price_usd:400, area_id:'A-LANG', description:'Tamang villages, monasteries, and Langtang National Park'},

  {id:'ACT-HELM', name:'Helambu Circuit Trek',             cat:'Trekking', difficulty:'Easy', max_alt:3490, days:6, guide_required:true,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], permits:['PMT-TIMS','PMT-LNP'], risks:[],
   price_usd:380, area_id:'A-HMBU', description:'Close to Kathmandu, Tamang/Sherpa culture, rhododendron forests'},

  {id:'ACT-RARA', name:'Rara Lake Trek',                   cat:'Trekking', difficulty:'Moderate', max_alt:3710, days:12, guide_required:true,
   best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-TIMS','PMT-RNP'], risks:['RSK-AMS'],
   price_usd:1200, area_id:'A-DOLP', description:'Nepal\'s largest lake, remote western region, pristine wilderness'},

  {id:'ACT-TSUM', name:'Tsum Valley Trek',                 cat:'Trekking', difficulty:'Moderate', max_alt:3700, days:14, guide_required:true,
   best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-TIMS','PMT-MCAP','PMT-RAP-TS'], risks:['RSK-AMS'],
   price_usd:1600, area_id:'A-MANA', description:'Sacred Himalayan valley, Tibetan Buddhist culture, restricted area'},

  {id:'ACT-KHOP', name:'Khopra Danda Trek',                cat:'Trekking', difficulty:'Moderate', max_alt:3660, days:6, guide_required:true,
   best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-TIMS','PMT-ACAP'], risks:['RSK-AMS'],
   price_usd:400, area_id:'A-ANAP', description:'Community lodge trek with Annapurna/Dhaulagiri panorama, Khayer Lake'},

  {id:'ACT-RUBY', name:'Ruby Valley Trek',                 cat:'Trekking', difficulty:'Moderate', max_alt:4200, days:10, guide_required:true,
   best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-TIMS'], risks:['RSK-AMS'],
   price_usd:600, district_id:'D-DHD', description:'Off-the-beaten-path through Dhading, Tamang culture, hot springs'},

  {id:'ACT-JIRI', name:'Jiri to Everest Base Camp Trek',   cat:'Trekking', difficulty:'Strenuous', max_alt:5545, days:24, guide_required:true,
   best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-TIMS','PMT-SNP','PMT-KPL'], risks:['RSK-AMS','RSK-HAPE','RSK-HACE','RSK-HYPO'],
   price_usd:1800, area_id:'A-KHMB', description:'Classic Hillary route — the original EBC approach through Solu-Khumbu'},

  {id:'ACT-3PAS', name:'Three Passes Trek (Kongma La, Cho La, Renjo La)', cat:'Trekking', difficulty:'Extreme', max_alt:5535, days:19, guide_required:true,
   best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-TIMS','PMT-SNP','PMT-KPL'], risks:['RSK-AMS','RSK-HAPE','RSK-HACE','RSK-HYPO','RSK-AVAL'],
   price_usd:2200, area_id:'A-KHMB', description:'The ultimate Khumbu challenge — three 5300m+ passes in one trek'},

  {id:'ACT-GGSL', name:'Gosaikunda Lake Trek',             cat:'Trekking', difficulty:'Moderate', max_alt:4380, days:7, guide_required:true,
   best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-TIMS','PMT-LNP'], risks:['RSK-AMS'],
   price_usd:450, area_id:'A-LANG', description:'Sacred alpine lake, Hindu pilgrimage, connect to Helambu'},

  {id:'ACT-NFAN', name:'Naar-Phu Valley Trek',             cat:'Trekking', difficulty:'Strenuous', max_alt:5300, days:14, guide_required:true,
   best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-TIMS','PMT-ACAP','PMT-RAP-NP'], risks:['RSK-AMS','RSK-HAPE'],
   price_usd:1800, area_id:'A-ANAP', description:'Restricted Tibetan valley off the Annapurna Circuit'}
] AS a MERGE (act:Activity {id:a.id})
SET act.name=a.name, act.category=a.cat, act.difficulty=a.difficulty,
    act.max_altitude_m=a.max_alt, act.duration_days=a.days,
    act.guide_required=a.guide_required, act.price_usd=a.price_usd,
    act.description=a.description,
    act.tmp_best_seasons=a.best_seasons, act.tmp_permits=a.permits, act.tmp_risks=a.risks,
    act.tmp_area_id=a.area_id, act.tmp_district_id=a.district_id;


// ================================================================
//  SECTION 2: PEAK CLIMBING & MOUNTAINEERING (10 new)
// ================================================================

UNWIND [
  {id:'ACT-MERA', name:'Mera Peak Climbing',               cat:'PeakClimbing', difficulty:'Strenuous', max_alt:6476, days:18, guide_required:true,
   best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-CLB-NMA','PMT-SNP'], risks:['RSK-AMS','RSK-HAPE','RSK-HYPO','RSK-FROST'],
   price_usd:3200, area_id:'A-KHMB', description:'Highest NMA trekking peak, non-technical summit'},

  {id:'ACT-LOBE', name:'Lobuche East Peak Climbing',       cat:'PeakClimbing', difficulty:'Strenuous', max_alt:6119, days:16, guide_required:true,
   best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-CLB-NMA','PMT-SNP'], risks:['RSK-AMS','RSK-HAPE','RSK-FROST'],
   price_usd:2500, area_id:'A-KHMB', description:'Technical climb near EBC, stunning Nuptse wall views'},

  {id:'ACT-PISP', name:'Pisang Peak Climbing',             cat:'PeakClimbing', difficulty:'Strenuous', max_alt:6091, days:16, guide_required:true,
   best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-CLB-NMA','PMT-ACAP'], risks:['RSK-AMS','RSK-HAPE','RSK-FROST'],
   price_usd:2200, area_id:'A-ANAP', description:'Accessible from Annapurna Circuit, moderate technical difficulty'},

  {id:'ACT-CHUW', name:'Chulu West Peak Climbing',         cat:'PeakClimbing', difficulty:'Strenuous', max_alt:6419, days:18, guide_required:true,
   best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-CLB-NMA','PMT-ACAP'], risks:['RSK-AMS','RSK-HAPE','RSK-HYPO','RSK-FROST'],
   price_usd:2800, area_id:'A-ANAP', description:'Challenging NMA peak off the Annapurna Circuit'},

  {id:'ACT-YALA', name:'Yala Peak Climbing',               cat:'PeakClimbing', difficulty:'Moderate', max_alt:5520, days:12, guide_required:true,
   best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-CLB-NMA','PMT-LNP'], risks:['RSK-AMS','RSK-HYPO'],
   price_usd:1500, area_id:'A-LANG', description:'Easiest NMA trekking peak, accessible from Langtang Valley'},

  {id:'ACT-TENT', name:'Tent Peak (Tharpu Chuli) Climbing', cat:'PeakClimbing', difficulty:'Strenuous', max_alt:5663, days:14, guide_required:true,
   best_seasons:['SEA-SPR','SEA-AUT'], permits:['PMT-CLB-NMA','PMT-ACAP'], risks:['RSK-AMS','RSK-HAPE','RSK-FROST'],
   price_usd:2000, area_id:'A-ANAP', description:'Near ABC, accessible peak with ice/snow climbing experience'},

  {id:'ACT-AMAD', name:'Ama Dablam Expedition',            cat:'Mountaineering', difficulty:'Extreme', max_alt:6812, days:30, guide_required:true,
   best_seasons:['SEA-AUT'], permits:['PMT-CLB-EV','PMT-SNP'], risks:['RSK-AMS','RSK-HAPE','RSK-HACE','RSK-HYPO','RSK-FROST','RSK-AVAL'],
   price_usd:8500, area_id:'A-KHMB', description:'The Matterhorn of the Himalaya — technical and stunning'},

  {id:'ACT-CHOYU',name:'Cho Oyu Expedition',               cat:'Mountaineering', difficulty:'Extreme', max_alt:8188, days:45, guide_required:true,
   best_seasons:['SEA-AUT'], permits:['PMT-CLB-EV','PMT-SNP'], risks:['RSK-AMS','RSK-HAPE','RSK-HACE','RSK-HYPO','RSK-FROST','RSK-AVAL'],
   price_usd:25000, area_id:'A-KHMB', description:'Easiest 8000er, often used as Everest training'},

  {id:'ACT-DHAU', name:'Dhaulagiri Expedition',            cat:'Mountaineering', difficulty:'Extreme', max_alt:8167, days:50, guide_required:true,
   best_seasons:['SEA-SPR'], permits:['PMT-CLB-EV'], risks:['RSK-AMS','RSK-HAPE','RSK-HACE','RSK-HYPO','RSK-FROST','RSK-AVAL'],
   price_usd:32000, area_id:'A-ANAP', description:'White Mountain — seventh highest, remote and challenging'},

  {id:'ACT-LHOT', name:'Lhotse Expedition',                cat:'Mountaineering', difficulty:'Extreme', max_alt:8516, days:55, guide_required:true,
   best_seasons:['SEA-SPR'], permits:['PMT-CLB-EV','PMT-SNP'], risks:['RSK-AMS','RSK-HAPE','RSK-HACE','RSK-HYPO','RSK-FROST','RSK-AVAL'],
   price_usd:35000, area_id:'A-KHMB', description:'Fourth highest, shares route with Everest to Camp 3'}
] AS a MERGE (act:Activity {id:a.id})
SET act.name=a.name, act.category=a.cat, act.difficulty=a.difficulty,
    act.max_altitude_m=a.max_alt, act.duration_days=a.days,
    act.guide_required=a.guide_required, act.price_usd=a.price_usd,
    act.description=a.description,
    act.tmp_best_seasons=a.best_seasons, act.tmp_permits=a.permits, act.tmp_risks=a.risks,
    act.tmp_area_id=a.area_id;


// ================================================================
//  SECTION 3: RAFTING & KAYAKING (5 new)
// ================================================================

UNWIND [
  {id:'ACT-RAFT-KG', name:'Kali Gandaki River Rafting (3 day)', cat:'Adventure', difficulty:'Strenuous', days:3,
   best_seasons:['SEA-SPR','SEA-AUT'], risks:['RSK-WEAT'], price_usd:200, district_id:'D-MYG',
   description:'Class III-IV rapids through the deepest gorge on earth'},

  {id:'ACT-RAFT-MA', name:'Marsyangdi River Rafting (2 day)', cat:'Adventure', difficulty:'Strenuous', days:2,
   best_seasons:['SEA-SPR','SEA-AUT'], risks:['RSK-WEAT'], price_usd:150, district_id:'D-LMJ',
   description:'Intense whitewater — technical Class IV-V rapids'},

  {id:'ACT-RAFT-SE', name:'Seti River Rafting (Half day)', cat:'Adventure', difficulty:'Easy', duration_min:240,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], risks:[], price_usd:35, district_id:'D-KAS',
   description:'Gentle Class II rapids — perfect family day trip from Pokhara'},

  {id:'ACT-RAFT-KR', name:'Karnali River Expedition (10 day)', cat:'Adventure', difficulty:'Extreme', days:10,
   best_seasons:['SEA-AUT'], risks:['RSK-WEAT','RSK-WLD'], price_usd:1200, district_id:'D-DLK',
   description:'Nepal\'s longest river, remote western wilderness, Class IV-V'},

  {id:'ACT-RAFT-TM', name:'Tamur River Rafting (5 day)', cat:'Adventure', difficulty:'Strenuous', days:5,
   best_seasons:['SEA-SPR','SEA-AUT'], risks:['RSK-WEAT'], price_usd:400, district_id:'D-TAP',
   description:'Eastern Nepal gem, Class IV rapids, combined with Kanchenjunga trek'}
] AS a MERGE (act:Activity {id:a.id})
SET act.name=a.name, act.category=a.cat, act.difficulty=a.difficulty,
    act.duration_days=a.days, act.duration_min=a.duration_min,
    act.price_usd=a.price_usd, act.description=a.description,
    act.tmp_best_seasons=a.best_seasons, act.tmp_risks=a.risks,
    act.tmp_district_id=a.district_id;


// ================================================================
//  SECTION 4: ADVENTURE SPORTS (10 new)
// ================================================================

UNWIND [
  {id:'ACT-RCNJ', name:'Rock Climbing Nagarjun Forest',    cat:'Adventure', difficulty:'Moderate', duration_min:240,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], risks:[], price_usd:45, city_id:'CT-KTM',
   description:'Sport climbing on limestone walls, 12 routes (5a-7a)'},

  {id:'ACT-RCHB', name:'Rock Climbing Hattiban',           cat:'Adventure', difficulty:'Moderate', duration_min:300,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], risks:[], price_usd:50, city_id:'CT-KTM',
   description:'Natural rock faces south of Kathmandu, bouldering & top-rope'},

  {id:'ACT-CANY', name:'Canyoning Jalbire',                cat:'Adventure', difficulty:'Strenuous', duration_min:420,
   best_seasons:['SEA-SPR','SEA-AUT'], risks:['RSK-WEAT'], price_usd:95, district_id:'D-SDP',
   description:'Rappelling through waterfalls near The Last Resort, 50m drops'},

  {id:'ACT-ULTR', name:'Ultralight Aircraft Flight Pokhara', cat:'Adventure', difficulty:'Easy', duration_min:20,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], risks:['RSK-WEAT'], price_usd:110, area_id:'A-LKSD',
   description:'Fly over Phewa Lake with Annapurna/Machhapuchhre panorama'},

  {id:'ACT-HBAL', name:'Hot Air Balloon Pokhara',          cat:'Adventure', difficulty:'Easy', duration_min:60,
   best_seasons:['SEA-AUT','SEA-WIN','SEA-SPR'], risks:['RSK-WEAT'], price_usd:180, area_id:'A-LKSD',
   description:'Tethered or free flight with Himalayan backdrop, seasonal'},

  {id:'ACT-SUP',  name:'Stand-Up Paddleboard Phewa Lake',  cat:'Adventure', difficulty:'Easy', duration_min:90,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], risks:[], price_usd:15, area_id:'A-LKSD',
   description:'Paddle on Phewa Lake with Machhapuchhre reflected in the water'},

  {id:'ACT-MTBK', name:'Mountain Biking Kathmandu Rim',    cat:'Adventure', difficulty:'Strenuous', days:2,
   best_seasons:['SEA-SPR','SEA-AUT'], risks:[], price_usd:120, city_id:'CT-KTM',
   description:'Ride the valley rim — Nagarkot, Dhulikhel, Chandragiri, singletrack'},

  {id:'ACT-TRUN', name:'Trail Running Shivapuri',          cat:'Adventure', difficulty:'Moderate', duration_min:240,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], risks:[], price_usd:30, city_id:'CT-KTM',
   description:'Shivapuri National Park trails, 15km+ with 800m elevation gain'},

  {id:'ACT-SKYD', name:'Skydive Everest',                  cat:'Adventure', difficulty:'Extreme', duration_min:45,
   best_seasons:['SEA-AUT','SEA-SPR'], risks:['RSK-WEAT','RSK-AMS'], price_usd:25000, area_id:'A-KHMB',
   description:'Tandem skydive from 23,000ft with Everest views — world\'s highest commercial skydive'},

  {id:'ACT-KAYP', name:'Kayaking Phewa Lake',              cat:'Adventure', difficulty:'Easy', duration_min:120,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], risks:[], price_usd:10, area_id:'A-LKSD',
   description:'Peaceful kayaking on Phewa, explore Tal Barahi temple island'}
] AS a MERGE (act:Activity {id:a.id})
SET act.name=a.name, act.category=a.cat, act.difficulty=a.difficulty,
    act.duration_days=a.days, act.duration_min=a.duration_min,
    act.price_usd=a.price_usd, act.description=a.description,
    act.tmp_best_seasons=a.best_seasons, act.tmp_risks=a.risks,
    act.tmp_area_id=a.area_id, act.tmp_city_id=a.city_id, act.tmp_district_id=a.district_id;


// ================================================================
//  SECTION 5: WILDLIFE (5 new)
// ================================================================

UNWIND [
  {id:'ACT-PAR-SAF', name:'Parsa National Park Safari',     cat:'Wildlife', difficulty:'Easy', days:2,
   best_seasons:['SEA-AUT','SEA-WIN','SEA-SPR'], permits:['PMT-PNP'], risks:['RSK-WLD'],
   price_usd:180, district_id:'D-MAK', description:'Wild elephant herds, Bengal tiger corridor, less crowded than Chitwan'},

  {id:'ACT-KOSH',    name:'Koshi Tappu Full Wildlife Program', cat:'Wildlife', difficulty:'Easy', days:3,
   best_seasons:['SEA-WIN'], permits:['PMT-KTP'], risks:[], price_usd:250, district_id:'D-SNK',
   description:'400+ bird species, wild buffalo, Gangetic dolphin, wetland canoe trips'},

  {id:'ACT-SHIV',    name:'Shivapuri Day Hike & Bird Watching', cat:'Wildlife', difficulty:'Moderate', duration_min:420,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], permits:['PMT-SNJ'], risks:[], price_usd:40, city_id:'CT-KTM',
   description:'300+ bird species, 1 hour from Kathmandu, rhododendron forest'},

  {id:'ACT-ELEP',    name:'Elephant Breeding Center Visit Chitwan', cat:'Wildlife', difficulty:'Easy', duration_min:120,
   best_seasons:['SEA-AUT','SEA-WIN','SEA-SPR'], permits:['PMT-CNP'], risks:[], price_usd:15, district_id:'D-CHT',
   description:'See baby elephants and learn about conservation at Khorsor'},

  {id:'ACT-GHAR',    name:'Gharial Breeding Center Visit Chitwan', cat:'Wildlife', difficulty:'Easy', duration_min:90,
   best_seasons:['SEA-AUT','SEA-WIN','SEA-SPR'], permits:['PMT-CNP'], risks:[], price_usd:10, district_id:'D-CHT',
   description:'Critically endangered gharial crocodiles, Kasara, conservation education'}
] AS a MERGE (act:Activity {id:a.id})
SET act.name=a.name, act.category=a.cat, act.difficulty=a.difficulty,
    act.duration_days=a.days, act.duration_min=a.duration_min,
    act.price_usd=a.price_usd, act.description=a.description,
    act.tmp_best_seasons=a.best_seasons, act.tmp_permits=a.permits, act.tmp_risks=a.risks,
    act.tmp_area_id=a.area_id, act.tmp_city_id=a.city_id, act.tmp_district_id=a.district_id;


// ================================================================
//  SECTION 6: CULTURAL EXPERIENCES (12 new)
// ================================================================

UNWIND [
  {id:'ACT-THNG', name:'Thangka Painting Workshop',        cat:'Cultural', difficulty:'Easy', duration_min:240,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN','SEA-SUM'], price_usd:55, area_id:'A-BOUD',
   description:'Learn Tibetan Buddhist scroll painting from master artists in Boudha'},

  {id:'ACT-POTT', name:'Pottery Class Bhaktapur',          cat:'Cultural', difficulty:'Easy', duration_min:180,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN','SEA-SUM'], price_usd:25, area_id:'A-BKSQ',
   description:'Hands-on pottery making at Bhaktapur\'s Pottery Square with local artisans'},

  {id:'ACT-WOOD', name:'Woodcarving Workshop Bhaktapur',   cat:'Cultural', difficulty:'Easy', duration_min:240,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN','SEA-SUM'], price_usd:40, area_id:'A-BKSQ',
   description:'Traditional Newari woodcarving techniques, take home your creation'},

  {id:'ACT-PAUB', name:'Paubha Painting Lesson',           cat:'Cultural', difficulty:'Easy', duration_min:300,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN','SEA-SUM'], price_usd:60, area_id:'A-PTSQ',
   description:'Newari traditional religious scroll painting — distinct from Thangka'},

  {id:'ACT-PASH', name:'Pashmina Factory Tour',            cat:'Cultural', difficulty:'Easy', duration_min:120,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN','SEA-SUM'], price_usd:15, area_id:'A-THAM',
   description:'See the full pashmina production process from raw fiber to finished shawl'},

  {id:'ACT-CARP', name:'Tibetan Carpet Weaving',           cat:'Cultural', difficulty:'Easy', duration_min:180,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN','SEA-SUM'], price_usd:30, area_id:'A-BOUD',
   description:'Visit carpet factories in Boudha, try weaving on traditional looms'},

  {id:'ACT-METL', name:'Patan Metal Casting Workshop',     cat:'Cultural', difficulty:'Easy', duration_min:180,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN','SEA-SUM'], price_usd:35, area_id:'A-PTSQ',
   description:'Lost-wax metal casting technique, centuries-old Newari tradition'},

  {id:'ACT-ASON', name:'Guided Ason Market Walk',          cat:'Cultural', difficulty:'Easy', duration_min:150,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN','SEA-SUM'], price_usd:20, area_id:'A-DBSQ',
   description:'Oldest marketplace in KTM — spices, textiles, religious items, street food'},

  {id:'ACT-HPHO', name:'Heritage Photography Walk Patan',  cat:'Cultural', difficulty:'Easy', duration_min:240,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], price_usd:40, area_id:'A-PTSQ',
   description:'Guided photo walk through Patan\'s medieval courtyards, bahals, and temples'},

  {id:'ACT-DANC', name:'Traditional Nepali Dance & Music Show', cat:'Cultural', difficulty:'Easy', duration_min:90,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN','SEA-SUM'], price_usd:20, area_id:'A-THAM',
   description:'Traditional dances from Nepal\'s ethnic groups — Tamang Selo, Maruni, Dhime'},

  {id:'ACT-KUMR', name:'Kumari House Visit Kathmandu',     cat:'Cultural', difficulty:'Easy', duration_min:45,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN','SEA-SUM'], price_usd:0, area_id:'A-DBSQ',
   description:'See the Living Goddess at Kumari Ghar, Kathmandu Durbar Square'},

  {id:'ACT-SING', name:'Singing Bowl Meditation Experience', cat:'Cultural', difficulty:'Easy', duration_min:90,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN','SEA-SUM'], price_usd:25, area_id:'A-THAM',
   description:'Tibetan singing bowl sound healing session in Thamel'}
] AS a MERGE (act:Activity {id:a.id})
SET act.name=a.name, act.category=a.cat, act.difficulty=a.difficulty,
    act.duration_min=a.duration_min, act.price_usd=a.price_usd,
    act.description=a.description,
    act.tmp_best_seasons=a.best_seasons,
    act.tmp_area_id=a.area_id;


// ================================================================
//  SECTION 7: SPIRITUAL / HEALING (8 new)
// ================================================================

UNWIND [
  {id:'ACT-NAMO', name:'Namo Buddha Monastery Stay (3-day)', cat:'Spiritual', difficulty:'Easy', days:3,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN','SEA-SUM'], price_usd:120, district_id:'D-KVR',
   description:'Stay at Thrangu Tashi Yangtse monastery, daily meditation, vegetarian meals'},

  {id:'ACT-LBCR', name:'Lumbini Buddhist Circuit (Full)', cat:'Spiritual', difficulty:'Easy', days:2,
   best_seasons:['SEA-AUT','SEA-WIN','SEA-SPR'], price_usd:40, city_id:'CT-LUM',
   description:'Visit Maya Devi Temple, Ashoka Pillar, international monasteries, Sacred Garden'},

  {id:'ACT-GSKL', name:'Gosaikunda Pilgrimage',            cat:'Spiritual', difficulty:'Strenuous', days:5,
   best_seasons:['SEA-SPR','SEA-SUM'], permits:['PMT-LNP'], risks:['RSK-AMS'],
   price_usd:350, area_id:'A-LANG', description:'Sacred Hindu lake at 4380m, Janai Purnima pilgrimage in August'},

  {id:'ACT-JNKP', name:'Janaki Mandir Pilgrimage Janakpur', cat:'Spiritual', difficulty:'Easy', days:1,
   best_seasons:['SEA-AUT','SEA-WIN','SEA-SPR'], price_usd:0, city_id:'CT-JNK',
   description:'Visit the ornate Ram-Sita temple, Mughal-style architecture, sacred ponds'},

  {id:'ACT-MNKM', name:'Manakamana Temple Pilgrimage',     cat:'Spiritual', difficulty:'Easy', duration_min:240,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], price_usd:25, district_id:'D-GOR',
   description:'Wish-fulfilling temple, reached by cable car from Kurintar'},

  {id:'ACT-SNHP', name:'Sound Healing Retreat',            cat:'Spiritual', difficulty:'Easy', days:3,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN','SEA-SUM'], price_usd:350, area_id:'A-LKSD',
   description:'Singing bowls, gongs, crystal bowls — 3-day immersive retreat in Pokhara'},

  {id:'ACT-REIK', name:'Reiki Healing Session',            cat:'Spiritual', difficulty:'Easy', duration_min:90,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN','SEA-SUM'], price_usd:30, area_id:'A-THAM',
   description:'Energy healing session with certified Reiki master in Kathmandu'},

  {id:'ACT-PNCH', name:'Panchakarma Ayurveda Treatment',   cat:'Spiritual', difficulty:'Easy', days:14,
   best_seasons:['SEA-SPR','SEA-AUT','SEA-WIN'], price_usd:1800, area_id:'A-LKSD',
   description:'Full Panchakarma detox program — oil massage, herbal steam, cleansing'}
] AS a MERGE (act:Activity {id:a.id})
SET act.name=a.name, act.category=a.cat, act.difficulty=a.difficulty,
    act.duration_days=a.days, act.duration_min=a.duration_min,
    act.price_usd=a.price_usd, act.description=a.description,
    act.tmp_best_seasons=a.best_seasons, act.tmp_permits=a.permits, act.tmp_risks=a.risks,
    act.tmp_area_id=a.area_id, act.tmp_city_id=a.city_id, act.tmp_district_id=a.district_id;


// ================================================================
//  SECTION 8: CASINOS (3 new)
// ================================================================

UNWIND [
  {id:'CAS-ROY', name:'Casino Royale',         hotel_id:'H-YAK', min_age:18, dress_code:'smart casual',
   games:['blackjack','roulette','baccarat','slot-machines','poker'], note:'Inside Yak & Yeti Hotel',
   area_id:'A-THAM', coords:point({latitude:27.7145,longitude:85.3148})},

  {id:'CAS-ANA', name:'Casino Anna',           hotel_id:'H-DWK', min_age:18, dress_code:'smart casual',
   games:['blackjack','roulette','baccarat','slot-machines','kitty-party'], note:'Inside Hotel de l\'Annapurna',
   area_id:'A-THAM', coords:point({latitude:27.7120,longitude:85.3150})},

  {id:'CAS-MAJ', name:'Casino Mahjong',        hotel_id:'H-SOA', min_age:18, dress_code:'smart casual',
   games:['blackjack','roulette','baccarat','slot-machines','mahjong','poker'], note:'Inside Soaltee Crowne Plaza',
   city_id:'CT-KTM', coords:point({latitude:27.6923,longitude:85.2873})}
] AS c MERGE (cs:Casino:Activity {id:c.id})
SET cs.name=c.name, cs.min_age=c.min_age, cs.dress_code=c.dress_code,
    cs.games_offered=c.games, cs.note=c.note, cs.coords=c.coords,
    cs.tmp_hotel_id=c.hotel_id,
    cs.tmp_area_id=c.area_id, cs.tmp_city_id=c.city_id;


// ================================================================
//  SECTION 9: MARATHONS & RACES (4 new)
// ================================================================

UNWIND [
  {id:'ACT-NMUL', name:'Nepal Mountain Ultra (Annapurna)', cat:'Marathon', difficulty:'Extreme', days:3,
   best_seasons:['SEA-AUT'], price_usd:300, area_id:'A-ANAP',
   description:'Multi-stage ultra-marathon through Annapurna foothills, 170km total'},

  {id:'ACT-KTMR', name:'Kathmandu Trail Race',             cat:'Marathon', difficulty:'Strenuous', duration_min:480,
   best_seasons:['SEA-AUT','SEA-SPR'], price_usd:50, city_id:'CT-KTM',
   description:'50K/25K trail race around Kathmandu Valley rim, Shivapuri-Nagarjun'},

  {id:'ACT-MUSR', name:'Mustang Trail Race',               cat:'Marathon', difficulty:'Extreme', days:5,
   best_seasons:['SEA-AUT'], price_usd:500, area_id:'A-UMST',
   description:'Multi-day stage race through Upper Mustang\'s dramatic desert landscape'},

  {id:'ACT-IMMM', name:'International Mountain Marathon Nepal', cat:'Marathon', difficulty:'Strenuous', days:2,
   best_seasons:['SEA-AUT'], price_usd:200, district_id:'D-KAS',
   description:'Two-day mountain marathon in the Pokhara/Kaski foothills'}
] AS a MERGE (act:Activity {id:a.id})
SET act.name=a.name, act.category=a.cat, act.difficulty=a.difficulty,
    act.duration_days=a.days, act.duration_min=a.duration_min,
    act.price_usd=a.price_usd, act.description=a.description,
    act.tmp_best_seasons=a.best_seasons,
    act.tmp_area_id=a.area_id, act.tmp_city_id=a.city_id, act.tmp_district_id=a.district_id;


// ================================================================
//  SECTION 10: EVENT VENUES (5 new)
// ================================================================

UNWIND [
  {id:'EV-PHR',  name:'Purple Haze Rock Bar',   venue_type:'LiveMusic', area_id:'A-THAM',
   events:['live-rock','open-mic','jam-sessions'], coords:point({latitude:27.7155,longitude:85.3128})},
  {id:'EV-JZU',  name:'Jazz Upstairs',           venue_type:'LiveMusic', area_id:'A-THAM',
   events:['jazz','blues','acoustic'], coords:point({latitude:27.7150,longitude:85.3120}), note:'Intimate jazz venue above Roadhouse'},
  {id:'EV-MOK',  name:'Moksh Live Music Lounge', venue_type:'LiveMusic', area_id:'A-THAM',
   events:['live-music','world-music','electronica'], coords:point({latitude:27.7148,longitude:85.3115})},
  {id:'EV-HOP',  name:'House of Music Kathmandu', venue_type:'ConcertHall', city_id:'CT-KTM',
   events:['concerts','festivals','cultural-shows'], coords:point({latitude:27.6980,longitude:85.3180}), note:'Largest live music venue'},
  {id:'EV-LOB',  name:'LOD (Local Original Design) Pokhara', venue_type:'LiveMusic', area_id:'A-LKSD',
   events:['live-music','art-exhibition','open-mic'], coords:point({latitude:28.2098,longitude:83.9557})}
] AS v MERGE (ev:EventVenue {id:v.id})
SET ev.name=v.name, ev.venue_type=v.venue_type, ev.events=v.events,
    ev.note=v.note, ev.coords=v.coords,
    ev.tmp_area_id=v.area_id, ev.tmp_city_id=v.city_id;


// ================================================================
//  SECTION 11: FESTIVALS (15 new)
// ================================================================

UNWIND [
  {id:'FES-RMJ', name:'Rato Machhindranath Jatra',       month:'Apr-May', religion:'Hindu/Buddhist/Newari', national:false,
   city_id:'CT-PAT', description:'Longest chariot procession in Nepal, Patan, 1-month festival', season_id:'SEA-SPR'},

  {id:'FES-BIS', name:'Bisket Jatra',                    month:'Apr', religion:'Hindu/Newari', national:false,
   area_id:'A-BKSQ', description:'Bhaktapur New Year — chariot pulling, pole raising, tug-of-war', season_id:'SEA-SPR'},

  {id:'FES-GAI', name:'Gai Jatra',                       month:'Aug-Sep', religion:'Hindu/Newari', national:false,
   city_id:'CT-KTM', description:'Festival of the Cows — processions, satire, and comedy', season_id:'SEA-SUM'},

  {id:'FES-TEJ', name:'Teej',                            month:'Aug-Sep', religion:'Hindu', national:true,
   description:'Women\'s fasting festival, red saris, dancing at Pashupatinath', season_id:'SEA-SUM'},

  {id:'FES-CHH', name:'Chhath Puja',                     month:'Oct-Nov', religion:'Hindu', national:true,
   description:'Sun worship festival, mainly Terai/Madheshi communities, river rituals', season_id:'SEA-AUT'},

  {id:'FES-GHD', name:'Ghode Jatra',                     month:'Mar-Apr', religion:'Hindu/Newari', national:false,
   city_id:'CT-KTM', description:'Horse racing festival at Tundikhel ground, Kathmandu', season_id:'SEA-SPR'},

  {id:'FES-SMJ', name:'Seto Machhindranath Jatra',       month:'Mar-Apr', religion:'Hindu/Buddhist/Newari', national:false,
   city_id:'CT-KTM', description:'Three-day chariot festival through Kathmandu streets', season_id:'SEA-SPR'},

  {id:'FES-NAG', name:'Nag Panchami',                    month:'Jul-Aug', religion:'Hindu', national:true,
   description:'Serpent worship day, pictures of Naga placed above doors', season_id:'SEA-SUM'},

  {id:'FES-KRJ', name:'Krishna Janmashtami',             month:'Aug-Sep', religion:'Hindu', national:true,
   area_id:'A-PTSQ', description:'Krishna\'s birthday, all-night vigil at Krishna Mandir, Patan', season_id:'SEA-SUM'},

  {id:'FES-MGS', name:'Maghe Sankranti',                 month:'Jan', religion:'Hindu', national:true,
   description:'Winter solstice harvest festival, Til ko laddoo, yam, ghee consumption', season_id:'SEA-WIN'},

  {id:'FES-BSP', name:'Basanta Panchami (Saraswati Puja)', month:'Jan-Feb', religion:'Hindu', national:true,
   description:'First day of spring, worship of Goddess Saraswati, children start learning to write', season_id:'SEA-WIN'},

  {id:'FES-SHV', name:'Shivaratri Night Procession',     month:'Feb-Mar', religion:'Hindu', national:true,
   area_id:'A-PASH', description:'Massive all-night vigil at Pashupatinath, sadhus from across South Asia', season_id:'SEA-SPR'},

  {id:'FES-JNP', name:'Janai Purnima / Raksha Bandhan',  month:'Aug', religion:'Hindu', national:true,
   description:'Sacred thread changing, Gosaikunda pilgrimage, brother-sister bonding', season_id:'SEA-SUM'},

  {id:'FES-MRM', name:'Mani Rimdu Festival',             month:'Nov', religion:'Buddhist', national:false,
   area_id:'A-KHMB', description:'3-day Sherpa festival at Tengboche Monastery, masked dances', season_id:'SEA-AUT'},

  {id:'FES-TIJ', name:'Tiji Festival Lo Manthang',       month:'May', religion:'Buddhist', national:false,
   area_id:'A-LMNP', description:'3-day festival in Upper Mustang walled city, demon-taming masked dances', season_id:'SEA-SPR'}
] AS f MERGE (fe:Festival {id:f.id})
SET fe.name=f.name, fe.month=f.month, fe.religion=f.religion,
    fe.national=f.national, fe.description=f.description,
    fe.tmp_season_id=f.season_id, fe.tmp_city_id=f.city_id,
    fe.tmp_area_id=f.area_id;


// ================================================================
//  SECTION 12: NEW PERMITS (referenced by new activities)
// ================================================================

UNWIND [
  {id:'PMT-RAP-KN', name:'Kanchenjunga Restricted Area Permit', fee_usd:20, issuer:'DoT', days:30},
  {id:'PMT-RAP-MK', name:'Makalu Restricted Area Permit',       fee_usd:20, issuer:'DoT', days:30},
  {id:'PMT-RAP-TS', name:'Tsum Valley Restricted Area Permit',  fee_usd:35, issuer:'DoT', days:14},
  {id:'PMT-RAP-NP', name:'Naar-Phu Restricted Area Permit',     fee_usd:90, issuer:'DoT', days:14},
  {id:'PMT-RNP',    name:'Rara National Park Entry',            fee_usd:30, issuer:'DNPWC', days:1},
  {id:'PMT-PNP',    name:'Parsa National Park Entry',           fee_usd:15, issuer:'DNPWC', days:1},
  {id:'PMT-KTP',    name:'Koshi Tappu Wildlife Reserve Entry',  fee_usd:15, issuer:'DNPWC', days:1},
  {id:'PMT-SNJ',    name:'Shivapuri-Nagarjun NP Entry',         fee_usd:15, issuer:'DNPWC', days:1}
] AS p MERGE (pm:Permit {id:p.id})
SET pm.name=p.name, pm.fee_usd=p.fee_usd, pm.issuer=p.issuer, pm.validity_days=p.days;


// ================================================================
//  SECTION 13: RESOLVE ALL RELATIONSHIPS
// ================================================================

// --- Activities → Location (area_id) ---
MATCH (act:Activity) WHERE act.tmp_area_id IS NOT NULL
MATCH (a:Area {id: act.tmp_area_id})
MERGE (act)-[:LOCATED_IN]->(a)
WITH act SET act.tmp_area_id = null;

// --- Activities → Location (city_id) ---
MATCH (act:Activity) WHERE act.tmp_city_id IS NOT NULL
MATCH (c:City {id: act.tmp_city_id})
MERGE (act)-[:LOCATED_IN]->(c)
WITH act SET act.tmp_city_id = null;

// --- Activities → Location (district_id) ---
MATCH (act:Activity) WHERE act.tmp_district_id IS NOT NULL
MATCH (d:District {id: act.tmp_district_id})
MERGE (act)-[:LOCATED_IN]->(d)
WITH act SET act.tmp_district_id = null;

// --- Activities → Seasons ---
MATCH (act:Activity) WHERE act.tmp_best_seasons IS NOT NULL AND size(act.tmp_best_seasons) > 0
UNWIND act.tmp_best_seasons AS season_id
MATCH (s:Season {id: season_id})
MERGE (act)-[:BEST_DURING]->(s)
WITH act SET act.tmp_best_seasons = null;

// --- Activities → Permits ---
MATCH (act:Activity) WHERE act.tmp_permits IS NOT NULL AND size(act.tmp_permits) > 0
UNWIND act.tmp_permits AS permit_id
MATCH (pm:Permit {id: permit_id})
MERGE (pm)-[:REQUIRED_FOR]->(act)
WITH act SET act.tmp_permits = null;

// --- Activities → Risks ---
MATCH (act:Activity) WHERE act.tmp_risks IS NOT NULL AND size(act.tmp_risks) > 0
UNWIND act.tmp_risks AS risk_id
MATCH (rf:RiskFactor {id: risk_id})
MERGE (act)-[:HAS_RISK]->(rf)
WITH act SET act.tmp_risks = null;

// --- Casinos → Hotels ---
MATCH (cs:Casino) WHERE cs.tmp_hotel_id IS NOT NULL
MATCH (h:Hotel {id: cs.tmp_hotel_id})
MERGE (cs)-[:LOCATED_AT]->(h)
WITH cs SET cs.tmp_hotel_id = null;

// --- Casinos → Location ---
MATCH (cs:Casino) WHERE cs.tmp_area_id IS NOT NULL
MATCH (a:Area {id: cs.tmp_area_id})
MERGE (cs)-[:LOCATED_IN]->(a)
WITH cs SET cs.tmp_area_id = null;

MATCH (cs:Casino) WHERE cs.tmp_city_id IS NOT NULL
MATCH (c:City {id: cs.tmp_city_id})
MERGE (cs)-[:LOCATED_IN]->(c)
WITH cs SET cs.tmp_city_id = null;

// --- EventVenues → Location ---
MATCH (ev:EventVenue) WHERE ev.tmp_area_id IS NOT NULL
MATCH (a:Area {id: ev.tmp_area_id})
MERGE (ev)-[:LOCATED_IN]->(a)
WITH ev SET ev.tmp_area_id = null;

MATCH (ev:EventVenue) WHERE ev.tmp_city_id IS NOT NULL
MATCH (c:City {id: ev.tmp_city_id})
MERGE (ev)-[:LOCATED_IN]->(c)
WITH ev SET ev.tmp_city_id = null;

// --- Festivals → Seasons ---
MATCH (fe:Festival) WHERE fe.tmp_season_id IS NOT NULL
MATCH (s:Season {id: fe.tmp_season_id})
MERGE (fe)-[:OCCURS_DURING]->(s)
WITH fe SET fe.tmp_season_id = null;

// --- Festivals → Location ---
MATCH (fe:Festival) WHERE fe.tmp_city_id IS NOT NULL
MATCH (c:City {id: fe.tmp_city_id})
MERGE (fe)-[:CELEBRATED_IN]->(c)
WITH fe SET fe.tmp_city_id = null;

MATCH (fe:Festival) WHERE fe.tmp_area_id IS NOT NULL
MATCH (a:Area {id: fe.tmp_area_id})
MERGE (fe)-[:CELEBRATED_IN]->(a)
WITH fe SET fe.tmp_area_id = null;

// --- Existing festivals from 03 also need location wiring ---
MATCH (fe:Festival) WHERE fe.tmp_poi_id IS NOT NULL
MATCH (p:POI {id: fe.tmp_poi_id})
MERGE (fe)-[:CELEBRATED_AT]->(p)
WITH fe SET fe.tmp_poi_id = null;


// ================================================================
//  SECTION 14: TREK ↔ TRAIL SEGMENT LINKS
// ================================================================

// Wire new trek activities to their trail segments
MATCH (act:Activity {id:'ACT-KBC'}), (t:Trail) WHERE t.id STARTS WITH 'TRL-EBC' MERGE (act)-[:USES_TRAIL]->(t);
MATCH (act:Activity {id:'ACT-JIRI'}), (t:Trail) WHERE t.id STARTS WITH 'TRL-EBC' MERGE (act)-[:USES_TRAIL]->(t);
MATCH (act:Activity {id:'ACT-3PAS'}), (t:Trail) WHERE t.id STARTS WITH 'TRL-EBC' MERGE (act)-[:USES_TRAIL]->(t);
MATCH (act:Activity {id:'ACT-MARD'}), (t:Trail) WHERE t.id STARTS WITH 'TRL-ABC' MERGE (act)-[:USES_TRAIL]->(t);
MATCH (act:Activity {id:'ACT-MOHA'}), (t:Trail {id:'TRL-ABC-01'}) MERGE (act)-[:USES_TRAIL]->(t);
MATCH (act:Activity {id:'ACT-KHOP'}), (t:Trail {id:'TRL-ABC-01'}) MERGE (act)-[:USES_TRAIL]->(t);
MATCH (act:Activity {id:'ACT-NFAN'}), (t:Trail) WHERE t.id STARTS WITH 'TRL-ANC' MERGE (act)-[:USES_TRAIL]->(t);
MATCH (act:Activity {id:'ACT-TAMT'}), (t:Trail) WHERE t.id STARTS WITH 'TRL-LNG' MERGE (act)-[:USES_TRAIL]->(t);
MATCH (act:Activity {id:'ACT-HELM'}), (t:Trail) WHERE t.id STARTS WITH 'TRL-LNG' MERGE (act)-[:USES_TRAIL]->(t);
MATCH (act:Activity {id:'ACT-GGSL'}), (t:Trail) WHERE t.id STARTS WITH 'TRL-LNG' MERGE (act)-[:USES_TRAIL]->(t);

// Wire existing trek activities too
MATCH (act:Activity {id:'ACT-EBC'}),  (t:Trail) WHERE t.id STARTS WITH 'TRL-EBC' MERGE (act)-[:USES_TRAIL]->(t);
MATCH (act:Activity {id:'ACT-ABC'}),  (t:Trail) WHERE t.id STARTS WITH 'TRL-ABC' MERGE (act)-[:USES_TRAIL]->(t);
MATCH (act:Activity {id:'ACT-ANC'}),  (t:Trail) WHERE t.id STARTS WITH 'TRL-ANC' MERGE (act)-[:USES_TRAIL]->(t);
MATCH (act:Activity {id:'ACT-LANG'}), (t:Trail) WHERE t.id STARTS WITH 'TRL-LNG' MERGE (act)-[:USES_TRAIL]->(t);
MATCH (act:Activity {id:'ACT-POON'}), (t:Trail {id:'TRL-ABC-01'}) MERGE (act)-[:USES_TRAIL]->(t);


// ================================================================
//  SECTION 15: LIFECYCLE STAGE BINDINGS
// ================================================================

// All trek/adventure activities → STG-ACT (Activities stage)
MATCH (act:Activity) WHERE act.category IN ['Trekking','PeakClimbing','Mountaineering','Adventure','Marathon']
MATCH (stg:LifecycleStage {id:'STG-ACT'})
MERGE (act)-[:RELEVANT_TO_STAGE]->(stg);

// Wildlife → STG-ACT
MATCH (act:Activity) WHERE act.category = 'Wildlife'
MATCH (stg:LifecycleStage {id:'STG-ACT'})
MERGE (act)-[:RELEVANT_TO_STAGE]->(stg);

// Cultural/Spiritual → STG-ACT
MATCH (act:Activity) WHERE act.category IN ['Cultural','Spiritual']
MATCH (stg:LifecycleStage {id:'STG-ACT'})
MERGE (act)-[:RELEVANT_TO_STAGE]->(stg);

// Casinos → STG-ACT
MATCH (cs:Casino)
MATCH (stg:LifecycleStage {id:'STG-ACT'})
MERGE (cs)-[:RELEVANT_TO_STAGE]->(stg);

// Event Venues → STG-ACT
MATCH (ev:EventVenue)
MATCH (stg:LifecycleStage {id:'STG-ACT'})
MERGE (ev)-[:RELEVANT_TO_STAGE]->(stg);

// Permits → STG-PRE (pre-arrival stage)
MATCH (pm:Permit)
MATCH (stg:LifecycleStage {id:'STG-PRE'})
MERGE (pm)-[:RELEVANT_TO_STAGE]->(stg);


// ================================================================
//  SUMMARY
// ================================================================
MATCH (act:Activity) WHERE NOT act:Casino WITH count(act) AS activities
MATCH (cs:Casino)    WITH activities, count(cs) AS casinos
MATCH (fe:Festival)  WITH activities, casinos, count(fe) AS festivals
MATCH (ev:EventVenue) WITH activities, casinos, festivals, count(ev) AS venues
MATCH (pm:Permit)    WITH activities, casinos, festivals, venues, count(pm) AS permits
RETURN
  "11_activities_expanded loaded" AS status,
  activities, casinos, festivals, venues, permits,
  activities + casinos + festivals + venues AS total_experience_nodes;
