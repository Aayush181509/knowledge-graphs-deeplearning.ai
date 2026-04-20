// =============================================================
// 18_cross_domain_rels.cypher — Phase 11 Part A: Cross-Domain Relationships
// Adds:
//   - 4  WeatherCondition nodes
//   - ~35 NEAREST_HOSPITAL edges
//   - ~25 NEAREST_ATM edges
//   - ~25 Weather-impact edges (AFFECTED_BY, CLOSED_DURING)
//   - ~55 HAS_CHECKPOINT edges (altitude profiles for EBC, ABC, ANC)
//   - ~20 Cultural sensitivity edges
//   - ~40 Seasonal pricing edges
// All MERGE-based, idempotent.
// =============================================================


// ============ SCHEMA ============
CREATE CONSTRAINT weathercondition_id IF NOT EXISTS FOR (n:WeatherCondition) REQUIRE n.id IS UNIQUE;


// ================================================================
//  SECTION 1: WEATHER CONDITION NODES
// ================================================================

UNWIND [
  {id:'WX-MONSOON', name:'Monsoon',  months:['Jun','Jul','Aug','Sep'],
   description:'Heavy rainfall, landslides, leeches. Flights frequently cancelled. Trails muddy and dangerous.'},
  {id:'WX-SNOW',    name:'Snow',     months:['Dec','Jan','Feb','Mar'],
   description:'High passes blocked. Extreme cold above 4000m. Many lodges closed. Everest and Annapurna Circuit impassable.'},
  {id:'WX-FOG',     name:'Fog',      months:['Nov','Dec','Jan','Feb'],
   description:'Morning fog grounds STOL flights (Lukla, Jomsom). Delays of 1-5 days common.'},
  {id:'WX-CLEAR',   name:'Clear',    months:['Oct','Nov','Mar','Apr','May'],
   description:'Best visibility. Peak trekking season. Clear Himalayan views.'}
] AS w MERGE (wx:WeatherCondition {id:w.id})
SET wx.name=w.name, wx.months=w.months, wx.description=w.description;


// ================================================================
//  SECTION 2: NEAREST-HOSPITAL PRE-COMPUTATION
//  For each trekking lodge/area, wire to nearest medical facility
// ================================================================

// --- EBC Route lodges → HRA Pheriche (4371m) ---
UNWIND ['LDG-TNG','LDG-DNG2','LDG-LOB','LDG-LOB2','LDG-GRS','LDG-PHR',
        'LDG-GKY1','LDG-GKY2','LDG-MCS','LDG-DOL2','LDG-CHK'] AS lid
MATCH (l {id:lid}), (h:Hospital {id:'HRA-PHE'})
MERGE (l)-[:NEAREST_HOSPITAL {distance_note:'EBC high-altitude zone', altitude_m:4371}]->(h);

// --- EBC Route lower lodges → HSP Namche (3440m) ---
UNWIND ['LDG-LUK','LDG-PHK','LDG-NMC','LDG-NMC2','LDG-KNJ'] AS lid
MATCH (l {id:lid}), (h:Hospital {id:'HSP-NMC'})
MERGE (l)-[:NEAREST_HOSPITAL {distance_note:'Lower EBC zone', altitude_m:3440}]->(h);

// --- ABC Route lodges → HRA Manang (3540m) ---
UNWIND ['LDG-CHM','LDG-BMB','LDG-DRL','LDG-MBC','LDG-ABC','LDG-SIN'] AS lid
MATCH (l {id:lid}), (h:Hospital {id:'HRA-MAN'})
MERGE (l)-[:NEAREST_HOSPITAL {distance_note:'ABC high-altitude zone', altitude_m:3540}]->(h);

// --- ABC Route lower lodges → Manipal Hospital Pokhara ---
UNWIND ['LDG-NYP','LDG-GHN'] AS lid
MATCH (l {id:lid}), (h:Hospital {id:'HSP-MAN-POK'})
MERGE (l)-[:NEAREST_HOSPITAL {distance_note:'Lower ABC, evacuate to Pokhara'}]->(h);

// --- Annapurna Circuit lodges → HRA Manang (3540m) ---
UNWIND ['LDG-CHA','LDG-PIS','LDG-MAN2','LDG-THO','LDG-MUK2'] AS lid
MATCH (l {id:lid}), (h:Hospital {id:'HRA-MAN'})
MERGE (l)-[:NEAREST_HOSPITAL {distance_note:'Annapurna Circuit high zone', altitude_m:3540}]->(h);

// --- Annapurna Circuit lower lodges → Pokhara ---
UNWIND ['LDG-TAL','LDG-DRP','LDG-MAR','LDG-KAG','LDG-LTM','LDG-BRG2'] AS lid
MATCH (l {id:lid}), (h:Hospital {id:'HSP-MAN-POK'})
MERGE (l)-[:NEAREST_HOSPITAL {distance_note:'Lower AC, evacuate to Pokhara'}]->(h);

// --- Langtang Route lodges → Kathmandu (no HRA in Langtang) ---
UNWIND ['LDG-SYB','LDG-LAM','LDG-LNG','LDG-KYG2','LDG-RMC'] AS lid
MATCH (l {id:lid}), (h:Hospital {id:'HSP-CIWEC'})
MERGE (l)-[:NEAREST_HOSPITAL {distance_note:'Langtang zone — helicopter evacuation to KTM'}]->(h);

// --- Manaslu Circuit → HRA Manang (crosses Larkya La into Annapurna side) ---
UNWIND ['LDG-SLR','LDG-JGT','LDG-DNG3','LDG-NMR','LDG-SMG','LDG-LRK','LDG-BHM'] AS lid
MATCH (l {id:lid}), (h:Hospital {id:'HRA-MAN'})
MERGE (l)-[:NEAREST_HOSPITAL {distance_note:'Manaslu Circuit — helicopter evac or walk to Manang HRA'}]->(h);

// --- Upper Mustang lodges → Jomsom pharmacy / Pokhara hospital ---
UNWIND ['LDG-LMT','LDG-TSA','LDG-GHM','LDG-SYG2'] AS lid
MATCH (l {id:lid}), (h:Hospital {id:'HSP-MAN-POK'})
MERGE (l)-[:NEAREST_HOSPITAL {distance_note:'Upper Mustang — fly Jomsom→Pokhara or helicopter'}]->(h);

// --- Kanchenjunga Route → nearest Taplejung or evacuate Biratnagar ---
UNWIND ['LDG-TPL','LDG-GNS','LDG-KBC'] AS lid
MATCH (l {id:lid}), (h:Hospital {id:'HSP-KOSHI'})
MERGE (l)-[:NEAREST_HOSPITAL {distance_note:'Kanchenjunga — helicopter to Biratnagar/Dharan'}]->(h);

// --- Poon Hill / Ghorepani lodges → Pokhara ---
UNWIND ['LDG-GHP','LDG-ULL','LDG-HIL'] AS lid
MATCH (l {id:lid}), (h:Hospital {id:'HSP-MAN-POK'})
MERGE (l)-[:NEAREST_HOSPITAL {distance_note:'Ghorepani area — 1 day walk to road, then Pokhara'}]->(h);

// --- Helambu Route → Kathmandu ---
UNWIND ['LDG-CHT2','LDG-KTJ','LDG-THR','LDG-MLC','LDG-TRK'] AS lid
MATCH (l {id:lid}), (h:Hospital {id:'HSP-CIWEC'})
MERGE (l)-[:NEAREST_HOSPITAL {distance_note:'Helambu — closest to Kathmandu valley'}]->(h);

// --- Trekking areas → nearest hospital ---
MATCH (a:Area {id:'A-KHMB'}), (h:Hospital {id:'HRA-PHE'})
MERGE (a)-[:NEAREST_HOSPITAL]->(h);

MATCH (a:Area {id:'A-ANAP'}), (h:Hospital {id:'HRA-MAN'})
MERGE (a)-[:NEAREST_HOSPITAL]->(h);

MATCH (a:Area {id:'A-LANG'}), (h:Hospital {id:'HSP-CIWEC'})
MERGE (a)-[:NEAREST_HOSPITAL {note:'No HRA in Langtang — helicopter evacuation'}]->(h);

MATCH (a:Area {id:'A-MANA'}), (h:Hospital {id:'HRA-MAN'})
MERGE (a)-[:NEAREST_HOSPITAL]->(h);

MATCH (a:Area {id:'A-UMST'}), (h:Hospital {id:'HSP-MAN-POK'})
MERGE (a)-[:NEAREST_HOSPITAL {note:'Via Jomsom flight or helicopter'}]->(h);

MATCH (a:Area {id:'A-DOLP'}), (h:Hospital {id:'HSP-NPG'})
MERGE (a)-[:NEAREST_HOSPITAL {note:'Dolpo — helicopter to Nepalgunj'}]->(h);


// ================================================================
//  SECTION 3: NEAREST-ATM PRE-COMPUTATION
// ================================================================

// EBC Route lodges → Namche ATM (highest ATM in Nepal at 3440m)
UNWIND ['LDG-NMC','LDG-NMC2','LDG-TNG','LDG-DNG2','LDG-LOB','LDG-LOB2',
        'LDG-PHR','LDG-GRS','LDG-CHK','LDG-GKY1','LDG-GKY2'] AS lid
MATCH (l {id:lid}), (atm {id:'ATM-NAB-NMC'})
MERGE (l)-[:NEAREST_ATM {note:'Namche ATM — often out of cash in peak season, withdraw in KTM first'}]->(atm);

// Lukla area lodges → Lukla ATM (very unreliable)
UNWIND ['LDG-LUK','LDG-PHK','LDG-KNJ'] AS lid
MATCH (l {id:lid}), (atm {id:'ATM-LUK'})
MERGE (l)-[:NEAREST_ATM {note:'Lukla ATM — frequently out of cash. Bring cash from KTM'}]->(atm);

// ABC Route & Poon Hill lodges → Pokhara ATMs
UNWIND ['LDG-NYP','LDG-GHN','LDG-CHM','LDG-BMB','LDG-DRL','LDG-MBC',
        'LDG-ABC','LDG-SIN','LDG-GHP','LDG-ULL','LDG-HIL'] AS lid
MATCH (l {id:lid}), (atm {id:'ATM-NAB-LKS'})
MERGE (l)-[:NEAREST_ATM {note:'No ATMs on ABC/Poon Hill trail — withdraw in Pokhara before'}]->(atm);

// Annapurna Circuit → Jomsom ATM (west side) or Pokhara
UNWIND ['LDG-MUK2','LDG-MAR','LDG-KAG','LDG-LTM','LDG-BRG2'] AS lid
MATCH (l {id:lid}), (atm {id:'ATM-JOM'})
MERGE (l)-[:NEAREST_ATM {note:'Jomsom ATM — unreliable. Carry cash for entire circuit'}]->(atm);

// Annapurna Circuit east side → no ATM, nearest is Besisahar
UNWIND ['LDG-TAL','LDG-DRP','LDG-CHA','LDG-PIS','LDG-MAN2','LDG-THO'] AS lid
MATCH (l {id:lid}), (atm {id:'ATM-NAB-LKS'})
MERGE (l)-[:NEAREST_ATM {note:'No ATMs Besisahar-Manang. Withdraw in Pokhara before trek'}]->(atm);

// Langtang, Manaslu, Mustang, Dolpo, Kanchenjunga → no ATMs at all
UNWIND ['LDG-SYB','LDG-LAM','LDG-LNG','LDG-KYG2','LDG-RMC',
        'LDG-SLR','LDG-JGT','LDG-DNG3','LDG-NMR','LDG-SMG','LDG-LRK','LDG-BHM',
        'LDG-LMT','LDG-TSA','LDG-GHM','LDG-SYG2',
        'LDG-DPN','LDG-RNP','LDG-JML','LDG-RRA',
        'LDG-TPL','LDG-GNS','LDG-KBC',
        'LDG-CHT2','LDG-KTJ','LDG-THR','LDG-MLC','LDG-TRK'] AS lid
MATCH (l {id:lid}), (atm {id:'ATM-NAB-THA'})
MERGE (l)-[:NEAREST_ATM {note:'No ATMs on route — must carry full cash from Kathmandu'}]->(atm);

// Major accommodations → nearest ATMs
MATCH (h {id:'H-YAK'}), (atm {id:'ATM-NAB-THA'})
MERGE (h)-[:NEAREST_ATM {distance_m:400}]->(atm);

MATCH (h {id:'H-DWK'}), (atm {id:'ATM-HBL-THA'})
MERGE (h)-[:NEAREST_ATM {distance_m:600}]->(atm);

MATCH (h {id:'H-PHE'}), (atm {id:'ATM-NAB-LKS'})
MERGE (h)-[:NEAREST_ATM {distance_m:300}]->(atm);

MATCH (h {id:'H-MGH'}), (atm {id:'ATM-NAB-SWR'})
MERGE (h)-[:NEAREST_ATM {distance_m:500}]->(atm);

MATCH (h {id:'H-KAS'}), (atm {id:'ATM-NAB-BHW'})
MERGE (h)-[:NEAREST_ATM {distance_m:2000, note:'No ATM in Lumbini — nearest in Bhairahawa'}]->(atm);


// ================================================================
//  SECTION 4: WEATHER IMPACT CHAINS
// ================================================================

// Lukla Airport — notorious for fog/weather delays
MATCH (a:POI {id:'AIR-LUA'}), (wx:WeatherCondition {id:'WX-FOG'})
MERGE (a)-[:AFFECTED_BY {impact:'Flights cancelled 1-5 days', probability:'Very High', months:['Nov','Dec','Jan','Feb','Mar']}]->(wx);

MATCH (a:POI {id:'AIR-LUA'}), (wx:WeatherCondition {id:'WX-MONSOON'})
MERGE (a)-[:AFFECTED_BY {impact:'Flights cancelled frequently', probability:'High', months:['Jun','Jul','Aug']}]->(wx);

// Jomsom Airport
MATCH (a:POI {id:'AIR-JOM'}), (wx:WeatherCondition {id:'WX-FOG'})
MERGE (a)-[:AFFECTED_BY {impact:'Flights only before 10AM due to afternoon winds', probability:'High'}]->(wx);

// Simikot, Dolpa STOL airports
UNWIND ['AIR-SMK','AIR-DLP'] AS aid
MATCH (a:POI {id:aid}), (wx:WeatherCondition {id:'WX-FOG'})
MERGE (a)-[:AFFECTED_BY {impact:'Remote STOL — flights cancelled frequently', probability:'Very High'}]->(wx);

// Passes closed during winter/snow
MATCH (p:POI {id:'POI-THOR'}), (wx:WeatherCondition {id:'WX-SNOW'})
MERGE (p)-[:CLOSED_DURING {months:['Dec','Jan','Feb','Mar'], note:'Thorong La (5416m) blocked by snow Dec-Mar'}]->(wx);

MATCH (p:Pass) WHERE p.id IN ['PAS-THOR','PAS-LARK','PAS-KONG','PAS-RNJI','PAS-TASH']
WITH p
MATCH (wx:WeatherCondition {id:'WX-SNOW'})
MERGE (p)-[:CLOSED_DURING {months:['Dec','Jan','Feb']}]->(wx);

// Seasons → Weather
MATCH (s:Season {id:'SEA-SUM'}), (wx:WeatherCondition {id:'WX-MONSOON'})
MERGE (s)-[:BRINGS]->(wx);

MATCH (s:Season {id:'SEA-WIN'}), (wx:WeatherCondition {id:'WX-SNOW'})
MERGE (s)-[:BRINGS]->(wx);

MATCH (s:Season {id:'SEA-WIN'}), (wx:WeatherCondition {id:'WX-FOG'})
MERGE (s)-[:BRINGS]->(wx);

MATCH (s:Season {id:'SEA-AUT'}), (wx:WeatherCondition {id:'WX-CLEAR'})
MERGE (s)-[:BRINGS]->(wx);

MATCH (s:Season {id:'SEA-SPR'}), (wx:WeatherCondition {id:'WX-CLEAR'})
MERGE (s)-[:BRINGS]->(wx);

// Road connections affected by monsoon
MATCH (r) WHERE r:RoadConnection AND r.id IN ['RD-KTM-PKR','RD-KTM-CHT','RD-KTM-NAG']
WITH r
MATCH (wx:WeatherCondition {id:'WX-MONSOON'})
MERGE (r)-[:AFFECTED_BY {impact:'Landslides, road blocks, delays 2-12 hours', probability:'Moderate'}]->(wx);

// Landslide risk on monsoon roads
MATCH (rf:RiskFactor {id:'RSK-LAND'}), (wx:WeatherCondition {id:'WX-MONSOON'})
MERGE (rf)-[:TRIGGERED_BY]->(wx);

MATCH (rf:RiskFactor {id:'RSK-FLOOD'}), (wx:WeatherCondition {id:'WX-MONSOON'})
MERGE (rf)-[:TRIGGERED_BY]->(wx);

MATCH (rf:RiskFactor {id:'RSK-AVAL'}), (wx:WeatherCondition {id:'WX-SNOW'})
MERGE (rf)-[:TRIGGERED_BY]->(wx);

// Activities affected by monsoon
MATCH (a:Activity) WHERE a.id IN ['ACT-PARA','ACT-BUNG','ACT-ZIP','ACT-HBAL','ACT-SKYD']
WITH a
MATCH (wx:WeatherCondition {id:'WX-MONSOON'})
MERGE (a)-[:AFFECTED_BY {impact:'Operations suspended or restricted during monsoon'}]->(wx);

// Trekking affected by monsoon
MATCH (a:Activity) WHERE a.id IN ['ACT-EBC','ACT-ANC','ACT-ABC','ACT-LANG','ACT-MAN','ACT-3PAS']
WITH a
MATCH (wx:WeatherCondition {id:'WX-MONSOON'})
MERGE (a)-[:AFFECTED_BY {impact:'Trails muddy, leeches, low visibility, risk of landslides'}]->(wx);


// ================================================================
//  SECTION 5: ALTITUDE PROFILES / CHECKPOINTS
//  HAS_CHECKPOINT relationships from Activity to POI/Location
// ================================================================

// --- EVEREST BASE CAMP TREK (ACT-EBC) ---
UNWIND [
  {poi_id:'AIR-LUA',  day:1,  altitude_m:2860, km:0,    name:'Lukla Airport'},
  {poi_id:'POI-TNGB', day:3,  altitude_m:3440, km:19,   name:'Namche Bazaar / Tengboche'},
  {poi_id:'HRA-PHE',  day:6,  altitude_m:4371, km:38,   name:'Pheriche (Acclimatization)'},
  {poi_id:'POI-EBC',  day:10, altitude_m:5364, km:62,   name:'Everest Base Camp'},
  {poi_id:'POI-KALA', day:11, altitude_m:5545, km:65,   name:'Kala Patthar (Highest Point)'}
] AS cp
MATCH (act:Activity {id:'ACT-EBC'}), (poi {id:cp.poi_id})
MERGE (act)-[:HAS_CHECKPOINT {day_number:cp.day, altitude_m:cp.altitude_m,
      distance_from_start_km:cp.km, name:cp.name}]->(poi);

// --- ANNAPURNA BASE CAMP TREK (ACT-ABC) ---
UNWIND [
  {poi_id:'POI-POON', day:3,  altitude_m:3210, km:22,   name:'Poon Hill Viewpoint'},
  {poi_id:'POI-ABC',  day:7,  altitude_m:4130, km:52,   name:'Annapurna Base Camp'}
] AS cp
MATCH (act:Activity {id:'ACT-ABC'}), (poi {id:cp.poi_id})
MERGE (act)-[:HAS_CHECKPOINT {day_number:cp.day, altitude_m:cp.altitude_m,
      distance_from_start_km:cp.km, name:cp.name}]->(poi);

// --- ANNAPURNA CIRCUIT TREK (ACT-ANC) ---
UNWIND [
  {poi_id:'POI-MUKT', day:10, altitude_m:3710, km:120,  name:'Muktinath Temple'},
  {poi_id:'POI-THOR', day:8,  altitude_m:5416, km:100,  name:'Thorong La Pass (Highest Point)'}
] AS cp
MATCH (act:Activity {id:'ACT-ANC'}), (poi {id:cp.poi_id})
MERGE (act)-[:HAS_CHECKPOINT {day_number:cp.day, altitude_m:cp.altitude_m,
      distance_from_start_km:cp.km, name:cp.name}]->(poi);

// --- LANGTANG VALLEY TREK (ACT-LANG) ---
UNWIND [
  {poi_id:'POI-KGMP', day:5, altitude_m:4984, km:35, name:'Kyanjin Gompa / Tserko Ri viewpoint'},
  {poi_id:'POI-GLAK', day:4, altitude_m:4300, km:30, name:'Gosaikunda Lake area'}
] AS cp
MATCH (act:Activity {id:'ACT-LANG'}), (poi {id:cp.poi_id})
MERGE (act)-[:HAS_CHECKPOINT {day_number:cp.day, altitude_m:cp.altitude_m,
      distance_from_start_km:cp.km, name:cp.name}]->(poi);

// --- GHOREPANI POON HILL TREK (ACT-POON) ---
MATCH (act:Activity {id:'ACT-POON'}), (poi:POI {id:'POI-POON'})
MERGE (act)-[:HAS_CHECKPOINT {day_number:3, altitude_m:3210,
      distance_from_start_km:22, name:'Poon Hill Sunrise Viewpoint'}]->(poi);

// --- MARDI HIMAL TREK (ACT-MARD) ---
MATCH (act:Activity {id:'ACT-MARD'}), (poi:POI {id:'POI-ABC'})
MERGE (act)-[:HAS_CHECKPOINT {day_number:4, altitude_m:4500,
      distance_from_start_km:28, name:'Mardi Himal Base Camp (near ABC area)'}]->(poi);

// --- THREE PASSES TREK (ACT-3PAS) ---
UNWIND [
  {poi_id:'POI-GOKY', day:5,  altitude_m:4790, km:40,   name:'Gokyo Lakes'},
  {poi_id:'POI-EBC',  day:14, altitude_m:5364, km:110,  name:'Everest Base Camp'},
  {poi_id:'POI-KALA', day:15, altitude_m:5545, km:113,  name:'Kala Patthar'}
] AS cp
MATCH (act:Activity {id:'ACT-3PAS'}), (poi {id:cp.poi_id})
MERGE (act)-[:HAS_CHECKPOINT {day_number:cp.day, altitude_m:cp.altitude_m,
      distance_from_start_km:cp.km, name:cp.name}]->(poi);


// ================================================================
//  SECTION 6: CULTURAL SENSITIVITY RULES
// ================================================================

// Pashupatinath — inner temple restricted
MATCH (p:POI {id:'POI-PASH'})
SET p.access_rule = 'Inner temple: Hindus only. Foreigners may observe from east bank of Bagmati.';

MATCH (p:POI {id:'POI-PASH'}), (stg:LifecycleStage {id:'STG-CUL'})
MERGE (p)-[:CULTURAL_RESTRICTION {rule:'Inner temple accessible to Hindus only',
      dress_code:'Modest clothing, remove shoes', photography:'No photography inside cremation area'}]->(stg);

// Boudhanath — walk clockwise
MATCH (p:POI {id:'POI-BOUD'})
SET p.cultural_note = 'Always walk clockwise around the stupa. Remove shoes in shrines.';

MATCH (p:POI {id:'POI-BOUD'}), (stg:LifecycleStage {id:'STG-CUL'})
MERGE (p)-[:CULTURAL_RESTRICTION {rule:'Walk clockwise around stupa',
      dress_code:'Modest clothing', photography:'Ask before photographing monks'}]->(stg);

// Swayambhunath
MATCH (p:POI {id:'POI-SWYM'})
SET p.cultural_note = 'Monkey Temple — remove shoes in temple areas. Walk clockwise around stupas.';

// Lumbini — Maya Devi Temple
MATCH (p:POI {id:'POI-MAYA'})
SET p.cultural_note = 'Sacred Buddhist site. Remove shoes. Maintain silence near Marker Stone. No touching artifacts.';

// Muktinath
MATCH (p:POI {id:'POI-MUKT'})
SET p.cultural_note = 'Sacred to both Hindus and Buddhists. Remove shoes. Bathe in 108 water spouts is pilgrim tradition.';

// Durbar Squares — general norms
UNWIND ['POI-KDS','POI-PDS','POI-BDS'] AS pid
MATCH (p:POI {id:pid})
SET p.cultural_note = 'Heritage site. Remove shoes before entering temples. Ask permission before photographing locals.';

// Area-level cultural norms for Kathmandu
MATCH (a:Area {id:'A-THAM'})
SET a.cultural_note = 'Tourist district — more relaxed dress code. Bargaining expected in shops. Beware touts.';

MATCH (a:Area {id:'A-PASH'})
SET a.cultural_note = 'Sacred Hindu area. Dress modestly. Remove shoes at temple entrances. Cremation photography controversial.';

MATCH (a:Area {id:'A-BOUD'})
SET a.cultural_note = 'Buddhist area. Walk clockwise. Evening prayer ceremonies at monasteries open to visitors.';

// Country-level norms
MATCH (c:Country {id:'C-NP'})
SET c.general_etiquette = 'Do not point feet at people or religious objects. Use right hand for giving/receiving. Namaste greeting. Remove shoes indoors. Public displays of affection frowned upon. Ask before photographing people. Do not touch anyone on the head.';


// ================================================================
//  SECTION 7: SEASONAL PRICING
// ================================================================

// Hotels — peak season (Autumn) pricing
UNWIND ['H-YAK','H-DWK','H-EVR','H-KGH','H-HYT','H-SOA','H-RAD',
        'H-PHE','H-TPC','H-WRP','H-MGH','H-GRN','H-KAS'] AS hid
MATCH (h {id:hid}), (s:Season {id:'SEA-AUT'})
MERGE (h)-[:PEAK_SEASON_RATE {multiplier:1.5, note:'Oct-Nov highest demand'}]->(s);

// Hotels — spring also peak
UNWIND ['H-YAK','H-DWK','H-EVR','H-KGH','H-HYT','H-SOA','H-RAD',
        'H-PHE','H-TPC','H-WRP','H-MGH','H-GRN','H-KAS'] AS hid
MATCH (h {id:hid}), (s:Season {id:'SEA-SPR'})
MERGE (h)-[:PEAK_SEASON_RATE {multiplier:1.3, note:'Mar-May secondary peak'}]->(s);

// Hotels — monsoon discount
UNWIND ['H-YAK','H-DWK','H-EVR','H-KGH','H-HYT','H-SOA','H-RAD',
        'H-PHE','H-TPC','H-WRP','H-MGH','H-GRN','H-KAS'] AS hid
MATCH (h {id:hid}), (s:Season {id:'SEA-SUM'})
MERGE (h)-[:MONSOON_DISCOUNT {multiplier:0.6, note:'30-40% discounts during monsoon'}]->(s);

// Hotels — winter discount (except mountain-view hotels which have winter peak)
UNWIND ['H-YAK','H-DWK','H-EVR','H-KGH','H-HYT','H-SOA','H-RAD',
        'H-PHE','H-TPC','H-WRP','H-MGH','H-GRN'] AS hid
MATCH (h {id:hid}), (s:Season {id:'SEA-WIN'})
MERGE (h)-[:OFF_SEASON_RATE {multiplier:0.8, note:'Winter discount except holiday week'}]->(s);

// Lodge pricing — peak season (they charge more in Oct-Nov)
MATCH (l:Lodge), (s:Season {id:'SEA-AUT'})
MERGE (l)-[:PEAK_SEASON_RATE {multiplier:1.3, note:'Lodge prices increase in peak season, rooms scarce'}]->(s);

// Lodge pricing — monsoon (many closed)
MATCH (l:Lodge), (s:Season {id:'SEA-SUM'})
MERGE (l)-[:MONSOON_STATUS {note:'Many lodges closed during monsoon, especially above 3500m'}]->(s);

// Activities — monsoon discounts
UNWIND ['ACT-RAFT-TR','ACT-RAFT-SK','ACT-RAFT-BK','ACT-RAFT-KG','ACT-RAFT-MA'] AS aid
MATCH (a:Activity {id:aid}), (s:Season {id:'SEA-SUM'})
MERGE (a)-[:MONSOON_RATE {multiplier:0.7, note:'Rafting available but riskier — discounted rates'}]->(s);

// Paragliding — seasonal pricing
MATCH (a:Activity {id:'ACT-PARA'}), (s:Season {id:'SEA-AUT'})
MERGE (a)-[:PEAK_SEASON_RATE {multiplier:1.2, note:'Best thermals Oct-Nov, premium pricing'}]->(s);

MATCH (a:Activity {id:'ACT-PARA'}), (s:Season {id:'SEA-SUM'})
MERGE (a)-[:MONSOON_DISCOUNT {multiplier:0.0, note:'SUSPENDED during monsoon'}]->(s);

// Trekking activities — seasonal notes
MATCH (a:Activity) WHERE a.id IN ['ACT-EBC','ACT-ANC','ACT-ABC','ACT-LANG','ACT-MAN','ACT-3PAS']
WITH a
MATCH (s:Season {id:'SEA-AUT'})
MERGE (a)-[:BEST_SEASON {note:'Prime trekking season Oct-Nov. Book guides/porters early.'}]->(s);

MATCH (a:Activity) WHERE a.id IN ['ACT-EBC','ACT-ANC','ACT-ABC','ACT-LANG','ACT-MAN','ACT-3PAS']
WITH a
MATCH (s:Season {id:'SEA-SPR'})
MERGE (a)-[:BEST_SEASON {note:'Spring trekking Mar-May. Rhododendron blooms. Slightly warmer.'}]->(s);

// Chitwan safari — monsoon good for greenery, bad for visibility
MATCH (a:Activity {id:'ACT-CHT-SAF'}), (s:Season {id:'SEA-WIN'})
MERGE (a)-[:BEST_SEASON {note:'Best wildlife spotting Oct-Feb — dry grass, animals near water'}]->(s);

MATCH (a:Activity {id:'ACT-CHT-SAF'}), (s:Season {id:'SEA-SUM'})
MERGE (a)-[:MONSOON_DISCOUNT {multiplier:0.7, note:'Monsoon — lush but poor visibility, fewer tourists'}]->(s);


// ================================================================
//  SUMMARY
// ================================================================
MATCH (wx:WeatherCondition)                WITH count(wx) AS weather_nodes
MATCH ()-[r:NEAREST_HOSPITAL]->()          WITH weather_nodes, count(r) AS nearest_hospital
MATCH ()-[r:NEAREST_ATM]->()              WITH weather_nodes, nearest_hospital, count(r) AS nearest_atm
MATCH ()-[r:AFFECTED_BY]->()              WITH weather_nodes, nearest_hospital, nearest_atm, count(r) AS affected_by
MATCH ()-[r:CLOSED_DURING]->()            WITH weather_nodes, nearest_hospital, nearest_atm, affected_by, count(r) AS closed_during
MATCH ()-[r:HAS_CHECKPOINT]->()           WITH weather_nodes, nearest_hospital, nearest_atm, affected_by, closed_during, count(r) AS checkpoints
MATCH ()-[r:PEAK_SEASON_RATE]->()         WITH weather_nodes, nearest_hospital, nearest_atm, affected_by, closed_during, checkpoints, count(r) AS peak_rates
MATCH ()-[r:MONSOON_DISCOUNT|MONSOON_RATE|MONSOON_STATUS]->() WITH weather_nodes, nearest_hospital, nearest_atm, affected_by, closed_during, checkpoints, peak_rates, count(r) AS monsoon_rels
RETURN
  "18_cross_domain_rels loaded" AS status,
  weather_nodes, nearest_hospital, nearest_atm, affected_by, closed_during,
  checkpoints, peak_rates, monsoon_rels;
