// =============================================================
// 15_safety_expanded.cypher — Phase 8: Safety, Rescue & Emergency
// Adds ~80+ new nodes:
//   - 15 Hospitals / Clinics
//   - 12 Pharmacies
//   - 6  Rescue Services
//   - 6  Tourist Police units
//   - 12 Embassies / Consulates
//   - 7  Emergency Hotlines
//   - 8  Emergency Severity / Decision nodes
//   - Full relationship wiring
// All MERGE-based, idempotent.
// =============================================================
// DOES NOT duplicate existing from 03_catalog.cypher:
//   Hospitals: HSP-CIWEC, HSP-NORV, HSP-GRD, HSP-MAN-POK, HSP-CHT-MED,
//              HRA-PHE, HRA-MAN
//   Rescue:    RSC-HEL-SIM, RSC-HEL-AD, RSC-HEL-FSH, RSC-HRA, RSC-RIV
//   Police:    POL-BHK, POL-POK, POL-TIA
//   Embassies: EMB-US, EMB-UK, EMB-IN, EMB-CN, EMB-AU, EMB-JP, EMB-DE, EMB-FR
//   05_sample: EMB-ES
// =============================================================


// ============ SCHEMA ============
CREATE CONSTRAINT pharmacy_id         IF NOT EXISTS FOR (n:Pharmacy)         REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT emergencyhotline_id  IF NOT EXISTS FOR (n:EmergencyHotline) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT severitylevel_id     IF NOT EXISTS FOR (n:SeverityLevel)    REQUIRE n.id IS UNIQUE;


// ================================================================
//  SECTION 1: HOSPITALS & CLINICS (15 new)
// ================================================================

UNWIND [
  // Kathmandu Valley — major hospitals
  {id:'HSP-BB',    name:'B&B Hospital',                  city_id:'CT-KTM',
   services:['Multi-specialty','Trauma','Orthopedics','Cardiology','ICU'],
   helipad:true, open_24x7:true, emergency_contact:'+977-1-4478100',
   languages:['EN','NP','HI'],
   accepts:['INS-WN','INS-IMG','INS-ALZ','INS-BAJ','INS-NIC'],
   coords:point({latitude:27.6845,longitude:85.3430})},
  {id:'HSP-TUTH',  name:'TU Teaching Hospital (Maharajgunj)', city_id:'CT-KTM',
   services:['Multi-specialty','Trauma','Burns','ICU','Neurosurgery'],
   helipad:true, open_24x7:true, emergency_contact:'+977-1-4412404',
   languages:['EN','NP'],
   accepts:['INS-NIC','INS-NEP'],
   coords:point({latitude:27.7365,longitude:85.3300}),
   note:'Largest government hospital, busiest ER in Nepal'},
  {id:'HSP-PAT',   name:'Patan Hospital',                 city_id:'CT-PAT',
   services:['Multi-specialty','Trauma','Pediatrics','ICU'],
   helipad:false, open_24x7:true, emergency_contact:'+977-1-5522278',
   languages:['EN','NP'],
   accepts:['INS-WN','INS-NIC','INS-NEP'],
   coords:point({latitude:27.6680,longitude:85.3190})},
  {id:'HSP-STAR',  name:'Star Hospital Kathmandu',        city_id:'CT-KTM',
   services:['Multi-specialty','Trauma','Orthopedics'],
   helipad:false, open_24x7:true, emergency_contact:'+977-1-4411032',
   languages:['EN','NP','HI'],
   accepts:['INS-WN','INS-ALZ','INS-BAJ'],
   coords:point({latitude:27.7085,longitude:85.3205})},

  // Regional hospitals
  {id:'HSP-WRH',   name:'Western Regional Hospital Pokhara', city_id:'CT-POK',
   services:['General Surgery','Trauma','Orthopedics','Maternity'],
   helipad:true, open_24x7:true, emergency_contact:'+977-61-520066',
   languages:['EN','NP'],
   accepts:['INS-NIC','INS-NEP'],
   coords:point({latitude:28.2180,longitude:83.9785}),
   note:'Government referral hospital for entire Gandaki Province'},
  {id:'HSP-BPKM',  name:'BP Koirala Institute of Health Sciences', city_id:'CT-DHR',
   services:['Multi-specialty','Trauma','Cardiology','Oncology','ICU','Burns'],
   helipad:true, open_24x7:true, emergency_contact:'+977-25-525555',
   languages:['EN','NP','HI'],
   accepts:['INS-NIC','INS-NEP','INS-BAJ'],
   coords:point({latitude:26.8125,longitude:87.2840}),
   note:'Premier referral hospital for eastern Nepal'},
  {id:'HSP-LUM',   name:'Lumbini Provincial Hospital',    city_id:'CT-BUT',
   services:['General Surgery','Trauma','Maternity'],
   helipad:false, open_24x7:true, emergency_contact:'+977-71-540133',
   languages:['EN','NP','HI'],
   accepts:['INS-NIC','INS-NEP'],
   coords:point({latitude:27.7000,longitude:83.4500})},
  {id:'HSP-NPG',   name:'Nepalgunj Medical College',      city_id:'CT-NPG',
   services:['Multi-specialty','Trauma','ICU'],
   helipad:true, open_24x7:true, emergency_contact:'+977-81-524000',
   languages:['EN','NP','HI'],
   accepts:['INS-NIC','INS-NEP'],
   coords:point({latitude:28.0600,longitude:81.6220}),
   note:'Key referral hospital for mid-western trekking regions'},
  {id:'HSP-KOSHI', name:'Koshi Hospital Biratnagar',      city_id:'CT-BRT',
   services:['General Surgery','Trauma','ICU'],
   helipad:false, open_24x7:true, emergency_contact:'+977-21-460178',
   languages:['EN','NP','HI'],
   accepts:['INS-NIC','INS-NEP'],
   coords:point({latitude:26.4460,longitude:87.2700})},
  {id:'HSP-BPR',   name:'Bharatpur Hospital',             city_id:'CT-BPR',
   services:['Multi-specialty','Trauma','Orthopedics','ICU'],
   helipad:true, open_24x7:true, emergency_contact:'+977-56-527112',
   languages:['EN','NP','HI'],
   accepts:['INS-NIC','INS-NEP','INS-WN'],
   coords:point({latitude:27.6750,longitude:84.4310}),
   note:'Nearest major hospital for Chitwan NP safari injuries'},

  // High-altitude aid posts
  {id:'HRA-GKY',   name:'HRA Aid Post Gokyo',            area_id:'A-KHMB',
   altitude_m:4800, services:['Altitude Sickness','First Aid','Pulse Oximetry'],
   open_24x7:true, helipad:true,
   coords:point({latitude:27.9592,longitude:86.6897}),
   note:'Seasonal post near Gokyo Ri; staffed Oct-Dec & Mar-May'},
  {id:'HRA-MCH',   name:'HRA Aid Post Machermo',          area_id:'A-KHMB',
   altitude_m:4470, services:['Altitude Sickness','First Aid'],
   open_24x7:false, helipad:true,
   coords:point({latitude:27.9350,longitude:86.7100}),
   note:'Between Namche and Gokyo; daily altitude lectures'},
  {id:'HRA-DIN',   name:'HRA Satellite Clinic Dingboche', area_id:'A-KHMB',
   altitude_m:4410, services:['Altitude Sickness','First Aid','Pulse Oximetry'],
   open_24x7:false, helipad:true,
   coords:point({latitude:27.8930,longitude:86.8320}),
   note:'Alternative to Pheriche post on Chukhung route'},

  // Pokhara private clinics relevant to tourists
  {id:'HSP-LAK',   name:'Lakeside Clinic & Travel Medicine', city_id:'CT-POK', area_id:'A-LKSD',
   services:['Travel Medicine','Minor Trauma','Altitude Consultation','Vaccination'],
   helipad:false, open_24x7:false, emergency_contact:'+977-61-464888',
   languages:['EN','NP','FR','DE'],
   accepts:['INS-WN','INS-HEY','INS-ALZ'],
   coords:point({latitude:28.2095,longitude:83.9555}),
   note:'Walk-in clinic popular with trekkers for pre/post trek checkups'},
  {id:'HSP-NMC',   name:'Namche Health Post',              area_id:'A-KHMB',
   altitude_m:3440, services:['Altitude Sickness','First Aid','Basic Dental'],
   helipad:true, open_24x7:true,
   coords:point({latitude:27.8062,longitude:86.7106}),
   note:'Government health post; first medical facility on EBC route'}
] AS h MERGE (hsp:Hospital {id:h.id})
SET hsp.name=h.name, hsp.services=h.services, hsp.helipad=h.helipad,
    hsp.open_24x7=h.open_24x7, hsp.emergency_contact=h.emergency_contact,
    hsp.languages=h.languages, hsp.altitude_m=h.altitude_m,
    hsp.coords=h.coords, hsp.note=h.note,
    hsp.tmp_city_id=h.city_id, hsp.tmp_area_id=h.area_id,
    hsp.tmp_accepts=h.accepts;


// ================================================================
//  SECTION 2: PHARMACIES (12)
// ================================================================

UNWIND [
  // Kathmandu
  {id:'PHM-THAM1', name:'Thamel Pharmacy (Altitude Medicine)', city_id:'CT-KTM', area_id:'A-THAM',
   has_altitude_medicine:true, has_prescription_drugs:true, languages:['EN','NP'],
   coords:point({latitude:27.7155,longitude:85.3120}),
   note:'Diamox, Dexamethasone, basic first aid kits available'},
  {id:'PHM-THAM2', name:'Nepal Pharmacy Thamel',              city_id:'CT-KTM', area_id:'A-THAM',
   has_altitude_medicine:true, has_prescription_drugs:true, languages:['EN','NP','HI'],
   coords:point({latitude:27.7148,longitude:85.3115}),
   note:'Open late, popular with departing trekkers'},
  {id:'PHM-BOUD',  name:'Boudhanath Pharmacy',                city_id:'CT-KTM', area_id:'A-BOUD',
   has_altitude_medicine:false, has_prescription_drugs:true, languages:['EN','NP','TIB'],
   coords:point({latitude:27.7215,longitude:85.3620})},
  {id:'PHM-PAT',   name:'Patan Pharmacy',                     city_id:'CT-PAT',
   has_altitude_medicine:false, has_prescription_drugs:true, languages:['EN','NP'],
   coords:point({latitude:27.6700,longitude:85.3255})},
  {id:'PHM-NBR',   name:'New Road Medical Store',             city_id:'CT-KTM',
   has_altitude_medicine:true, has_prescription_drugs:true, languages:['EN','NP','HI'],
   coords:point({latitude:27.7030,longitude:85.3130})},

  // Pokhara
  {id:'PHM-LKSD',  name:'Lakeside Pharmacy Pokhara',          city_id:'CT-POK', area_id:'A-LKSD',
   has_altitude_medicine:true, has_prescription_drugs:true, languages:['EN','NP'],
   coords:point({latitude:28.2090,longitude:83.9558}),
   note:'Pre-trek Diamox and water purification tablets'},

  // Khumbu / Everest region
  {id:'PHM-NMC',   name:'Namche Bazaar Pharmacy',             area_id:'A-KHMB',
   has_altitude_medicine:true, has_prescription_drugs:true, languages:['EN','NP','TIB'],
   coords:point({latitude:27.8058,longitude:86.7110}),
   note:'Limited stock, premium prices. Diamox available. Last full pharmacy before EBC'},
  {id:'PHM-LUK',   name:'Lukla Pharmacy',                     area_id:'A-KHMB',
   has_altitude_medicine:true, has_prescription_drugs:false, languages:['EN','NP'],
   coords:point({latitude:27.6870,longitude:86.7310}),
   note:'Basic medicines only; restock in Kathmandu before trek'},

  // Chitwan
  {id:'PHM-SWR',   name:'Sauraha Pharmacy',                   city_id:'CT-SWR',
   has_altitude_medicine:false, has_prescription_drugs:true, languages:['EN','NP','HI'],
   coords:point({latitude:27.5830,longitude:84.4960})},

  // Lumbini
  {id:'PHM-LUM',   name:'Lumbini Medical Store',              city_id:'CT-LUM',
   has_altitude_medicine:false, has_prescription_drugs:true, languages:['EN','NP','HI'],
   coords:point({latitude:27.4830,longitude:83.2760})},

  // Jomsom (Mustang gateway)
  {id:'PHM-JOM',   name:'Jomsom Health Post Pharmacy',        city_id:'CT-JOM',
   has_altitude_medicine:true, has_prescription_drugs:false, languages:['NP'],
   coords:point({latitude:28.7800,longitude:83.7300}),
   note:'Very basic; stock up in Pokhara'},

  // Biratnagar (eastern Nepal)
  {id:'PHM-BRT',   name:'Biratnagar Central Pharmacy',        city_id:'CT-BRT',
   has_altitude_medicine:false, has_prescription_drugs:true, languages:['EN','NP','HI'],
   coords:point({latitude:26.4530,longitude:87.2710})}
] AS ph MERGE (p:Pharmacy {id:ph.id})
SET p.name=ph.name, p.has_altitude_medicine=ph.has_altitude_medicine,
    p.has_prescription_drugs=ph.has_prescription_drugs,
    p.languages=ph.languages, p.coords=ph.coords, p.note=ph.note,
    p.tmp_city_id=ph.city_id, p.tmp_area_id=ph.area_id;


// ================================================================
//  SECTION 3: RESCUE SERVICES (6 new)
// ================================================================

UNWIND [
  {id:'RSC-GLO',   name:'Global Rescue Nepal Operations',    type:'InternationalEvac',
   radius_km:500, weather_dependent:true, hub:'KTM',
   contact:'+1-617-459-4200', available_24x7:true,
   coords:point({latitude:27.7150,longitude:85.3120}),
   note:'US-based, coordinates with local helicopter operators for full extraction'},
  {id:'RSC-ARMY',  name:'Nepal Army Mountain Rescue Wing',   type:'MilitaryRescue',
   radius_km:400, weather_dependent:true, hub:'KTM',
   contact:'+977-1-4271499', available_24x7:true,
   note:'Deploys for large-scale disasters, avalanche rescue, high-altitude emergencies'},
  {id:'RSC-NPOL',  name:'Nepal Police Helicopter Unit',      type:'PoliceRescue',
   radius_km:300, weather_dependent:true, hub:'KTM',
   contact:'100', available_24x7:true,
   note:'Coordinates with tourist police for tourist emergencies'},
  {id:'RSC-PRIV',  name:'Himalayan Rescue Coordination Center', type:'PrivateEvacCoordinator',
   radius_km:400, weather_dependent:false, hub:'KTM',
   contact:'+977-1-4440292', available_24x7:true,
   coords:point({latitude:27.7120,longitude:85.3140}),
   note:'Coordinates insurance verification + helicopter dispatch for trekkers'},
  {id:'RSC-KAI',   name:'Kailash Helicopter Mountain Rescue', type:'HelicopterRescue',
   radius_km:300, weather_dependent:true, hub:'KTM',
   operator_id:'HEL-KAI', available_24x7:true,
   note:'Specializes in technical rescues above 6000m'},
  {id:'RSC-MTN',   name:'Mountain Helicopters Rescue',        type:'HelicopterRescue',
   radius_km:250, weather_dependent:true, hub:'KTM',
   operator_id:'HEL-MTN', available_24x7:true,
   note:'B3e helicopters for high-altitude operations up to 7000m'}
] AS r MERGE (rs:RescueService {id:r.id})
SET rs.name=r.name, rs.type=r.type, rs.radius_km=r.radius_km,
    rs.weather_dependent=r.weather_dependent, rs.hub=r.hub,
    rs.contact=r.contact, rs.available_24x7=r.available_24x7,
    rs.coords=r.coords, rs.note=r.note,
    rs.tmp_operator_id=r.operator_id;


// ================================================================
//  SECTION 4: TOURIST POLICE UNITS (6 new)
// ================================================================

UNWIND [
  {id:'POL-LUM', name:'Tourist Police Lumbini',     city_id:'CT-LUM',
   languages:['EN','NP','HI'], contact:'+977-71-580100',
   operating_hours:'6AM-8PM',
   coords:point({latitude:27.4830,longitude:83.2765})},
  {id:'POL-SWR', name:'Tourist Police Sauraha',     city_id:'CT-SWR',
   languages:['EN','NP','HI'], contact:'+977-56-580100',
   operating_hours:'7AM-7PM',
   coords:point({latitude:27.5830,longitude:84.4970})},
  {id:'POL-NAG', name:'Tourist Police Nagarkot',    city_id:'CT-NAG',
   languages:['EN','NP'], contact:'+977-1-6680100',
   operating_hours:'7AM-6PM'},
  {id:'POL-BKT', name:'Tourist Police Bhaktapur',   city_id:'CT-BKT',
   languages:['EN','NP','ZH','JP'], contact:'+977-1-6614225',
   operating_hours:'7AM-7PM',
   coords:point({latitude:27.6720,longitude:85.4278})},
  {id:'POL-NMC', name:'Police Post Namche Bazaar',  area_id:'A-KHMB',
   languages:['EN','NP'], contact:null,
   operating_hours:'8AM-5PM',
   coords:point({latitude:27.8060,longitude:86.7108}),
   note:'TIMS card check and trekker registration'},
  {id:'POL-LUK', name:'Police Check Post Lukla',    area_id:'A-KHMB',
   languages:['EN','NP'], contact:null,
   operating_hours:'7AM-5PM',
   coords:point({latitude:27.6865,longitude:86.7305}),
   note:'Permit verification at Lukla airport'}
] AS p MERGE (po:PoliceUnit {id:p.id})
SET po.name=p.name, po.languages=p.languages, po.contact=p.contact,
    po.operating_hours=p.operating_hours, po.coords=p.coords, po.note=p.note,
    po.tmp_city_id=p.city_id, po.tmp_area_id=p.area_id;


// ================================================================
//  SECTION 5: EMBASSIES & CONSULATES (12 new)
// ================================================================

UNWIND [
  {id:'EMB-KR',  name:'Embassy of South Korea',     country:'South Korea',
   contact:'+977-1-4270172', consular_services:['Visa','Emergency','Citizen Services'],
   coords:point({latitude:27.7190,longitude:85.3240})},
  {id:'EMB-TH',  name:'Royal Thai Embassy',          country:'Thailand',
   contact:'+977-1-4371410', consular_services:['Visa','Emergency','Trade'],
   coords:point({latitude:27.7175,longitude:85.3260})},
  {id:'EMB-PK',  name:'Embassy of Pakistan',         country:'Pakistan',
   contact:'+977-1-4374024', consular_services:['Visa','Emergency','Citizen Services'],
   coords:point({latitude:27.7165,longitude:85.3190})},
  {id:'EMB-BD',  name:'Embassy of Bangladesh',       country:'Bangladesh',
   contact:'+977-1-4372843', consular_services:['Visa','Emergency','Citizen Services'],
   coords:point({latitude:27.7210,longitude:85.3250})},
  {id:'EMB-LK',  name:'Embassy of Sri Lanka',        country:'Sri Lanka',
   contact:'+977-1-4419289', consular_services:['Visa','Emergency'],
   coords:point({latitude:27.7165,longitude:85.3280})},
  {id:'EMB-IL',  name:'Embassy of Israel',            country:'Israel',
   contact:'+977-1-4411811', consular_services:['Visa','Emergency','Citizen Services'],
   coords:point({latitude:27.7195,longitude:85.3185}),
   note:'Significant Israeli trekker population in Nepal'},
  {id:'EMB-NL',  name:'Embassy of the Netherlands',   country:'Netherlands',
   contact:'+977-1-5523444', consular_services:['Visa','Emergency','Development'],
   coords:point({latitude:27.7150,longitude:85.3260})},
  {id:'EMB-CH',  name:'Embassy of Switzerland',        country:'Switzerland',
   contact:'+977-1-4449225', consular_services:['Visa','Emergency','Citizen Services','Development'],
   coords:point({latitude:27.7185,longitude:85.3215}),
   note:'Also provides SDC (Swiss Agency for Development) services'},
  {id:'EMB-NO',  name:'Royal Norwegian Embassy',       country:'Norway',
   contact:'+977-1-5543380', consular_services:['Visa','Emergency','Development'],
   coords:point({latitude:27.7130,longitude:85.3270})},
  {id:'EMB-RU',  name:'Embassy of Russia',             country:'Russia',
   contact:'+977-1-4412155', consular_services:['Visa','Emergency','Citizen Services'],
   coords:point({latitude:27.7205,longitude:85.3230})},
  {id:'EMB-BR',  name:'Honorary Consulate of Brazil',  country:'Brazil',
   contact:'+977-1-4414938', consular_services:['Emergency','Citizen Services'],
   coords:point({latitude:27.7140,longitude:85.3200})},
  {id:'EMB-MY',  name:'Embassy of Myanmar',             country:'Myanmar',
   contact:'+977-1-4521788', consular_services:['Visa','Emergency'],
   coords:point({latitude:27.7160,longitude:85.3245})}
] AS e MERGE (em:Embassy {id:e.id})
SET em.name=e.name, em.country=e.country, em.contact=e.contact,
    em.consular_services=e.consular_services, em.coords=e.coords,
    em.note=e.note, em.tmp_city_id='CT-KTM';


// ================================================================
//  SECTION 6: EMERGENCY HOTLINES (7)
// ================================================================

UNWIND [
  {id:'EHL-100',  number:'100',  name:'Nepal Police Emergency',
   service_type:'Police', available_languages:['NP','EN'], available_24x7:true},
  {id:'EHL-101',  number:'101',  name:'Fire Brigade',
   service_type:'Fire', available_languages:['NP'], available_24x7:true},
  {id:'EHL-102',  number:'102',  name:'Ambulance Service',
   service_type:'Ambulance', available_languages:['NP','EN'], available_24x7:true,
   note:'Free government ambulance, variable response time'},
  {id:'EHL-103',  number:'103',  name:'Traffic Police',
   service_type:'Traffic', available_languages:['NP','EN'], available_24x7:true},
  {id:'EHL-1144', number:'1144', name:'Tourist Police Hotline',
   service_type:'TouristPolice', available_languages:['EN','NP','ZH','HI','JP'],
   available_24x7:true,
   note:'Primary contact for tourist emergencies, multilingual operators'},
  {id:'EHL-1100', number:'1100', name:'Child Helpline Nepal',
   service_type:'ChildProtection', available_languages:['NP','EN'], available_24x7:true},
  {id:'EHL-1660', number:'1660-01-5240000', name:'District Disaster Management',
   service_type:'DisasterResponse', available_languages:['NP','EN'], available_24x7:true,
   note:'Earthquake, flood, landslide response coordination'}
] AS eh MERGE (e:EmergencyHotline {id:eh.id})
SET e.number=eh.number, e.name=eh.name, e.service_type=eh.service_type,
    e.available_languages=eh.available_languages, e.available_24x7=eh.available_24x7,
    e.note=eh.note;


// ================================================================
//  SECTION 7: EMERGENCY SEVERITY / DECISION GRAPH (8 nodes)
// ================================================================

// Severity levels
UNWIND [
  {id:'SEV-CRIT', name:'Critical', level:4,
   description:'Life-threatening: HACE, HAPE stage III, cardiac arrest, severe trauma, snake bite with anaphylaxis',
   response:'Immediate helicopter evacuation to Kathmandu hospital',
   response_time:'30min-2hr (weather permitting)'},
  {id:'SEV-SEV',  name:'Severe', level:3,
   description:'Serious but not immediately life-threatening: fractures, HAPE stage I-II, severe dehydration, hypothermia stage II',
   response:'Ground evacuation by stretcher/horse/jeep to nearest airstrip or road, then hospital',
   response_time:'2-8hr depending on location'},
  {id:'SEV-MOD',  name:'Moderate', level:2,
   description:'Needs medical attention: AMS symptoms, sprains, mild hypothermia, gastroenteritis, altitude headache',
   response:'Descend 500m+, refer to nearest HRA post or health post',
   response_time:'Same day'},
  {id:'SEV-MILD', name:'Mild', level:1,
   description:'Self-treatable: blisters, minor cuts, mild headache, mild nausea, sunburn',
   response:'Self-care with first aid kit, rest, hydrate',
   response_time:'Immediate self-care'}
] AS s MERGE (sv:SeverityLevel {id:s.id})
SET sv.name=s.name, sv.level=s.level, sv.description=s.description,
    sv.response=s.response, sv.response_time=s.response_time;

// Emergency conditions (link to severity)
UNWIND [
  {id:'ECOND-HACE',  name:'High Altitude Cerebral Edema (HACE)',  severity:'SEV-CRIT',
   symptoms:['confusion','ataxia','hallucination','loss of consciousness'],
   altitude_range:'above 3500m', risk_id:'RSK-HACE'},
  {id:'ECOND-HAPE',  name:'High Altitude Pulmonary Edema (HAPE)', severity:'SEV-CRIT',
   symptoms:['severe breathlessness at rest','pink frothy sputum','cyanosis','tachycardia'],
   altitude_range:'above 3000m', risk_id:'RSK-HAPE'},
  {id:'ECOND-AMS',   name:'Acute Mountain Sickness (AMS)',        severity:'SEV-MOD',
   symptoms:['headache','nausea','dizziness','fatigue','insomnia'],
   altitude_range:'above 2500m', risk_id:'RSK-AMS'},
  {id:'ECOND-HYPO',  name:'Hypothermia',                          severity:'SEV-SEV',
   symptoms:['shivering','confusion','slurred speech','drowsiness'],
   altitude_range:'all altitudes in cold', risk_id:'RSK-HYPO'}
] AS ec
MERGE (cond:EmergencyCondition {id:ec.id})
SET cond.name=ec.name, cond.symptoms=ec.symptoms,
    cond.altitude_range=ec.altitude_range,
    cond.tmp_severity=ec.severity, cond.tmp_risk_id=ec.risk_id;


// ================================================================
//  SECTION 8: RESOLVE RELATIONSHIPS
// ================================================================

// --- Hospitals → Cities ---
MATCH (h:Hospital) WHERE h.tmp_city_id IS NOT NULL
MATCH (c:City {id:h.tmp_city_id})
MERGE (h)-[:LOCATED_IN]->(c)
WITH h SET h.tmp_city_id = null;

// --- Hospitals → Areas ---
MATCH (h:Hospital) WHERE h.tmp_area_id IS NOT NULL
MATCH (a:Area {id:h.tmp_area_id})
MERGE (h)-[:LOCATED_IN]->(a)
WITH h SET h.tmp_area_id = null;

// --- Hospitals → Insurance they accept ---
MATCH (h:Hospital) WHERE h.tmp_accepts IS NOT NULL
UNWIND h.tmp_accepts AS ins_id
MATCH (ins:InsuranceProvider {id:ins_id})
MERGE (h)-[:ACCEPTS_INSURANCE]->(ins)
WITH h SET h.tmp_accepts = null;

// --- Pharmacies → Cities ---
MATCH (p:Pharmacy) WHERE p.tmp_city_id IS NOT NULL
MATCH (c:City {id:p.tmp_city_id})
MERGE (p)-[:LOCATED_IN]->(c)
WITH p SET p.tmp_city_id = null;

// --- Pharmacies → Areas ---
MATCH (p:Pharmacy) WHERE p.tmp_area_id IS NOT NULL
MATCH (a:Area {id:p.tmp_area_id})
MERGE (p)-[:LOCATED_IN]->(a)
WITH p SET p.tmp_area_id = null;

// --- Rescue Services → Helicopter operators ---
MATCH (rs:RescueService) WHERE rs.tmp_operator_id IS NOT NULL
MATCH (he:HelicopterOperator {id:rs.tmp_operator_id})
MERGE (rs)-[:OPERATED_BY]->(he)
WITH rs SET rs.tmp_operator_id = null;

// --- Rescue Services → coverage areas ---
// Helicopter rescue covers all major trekking areas
MATCH (rs:RescueService) WHERE rs.type IN ['HelicopterRescue','InternationalEvac','MilitaryRescue','PoliceRescue']
MATCH (a:Area) WHERE a.id IN ['A-KHMB','A-ANAP','A-LANG','A-MANA','A-LMNP']
MERGE (rs)-[:COVERS_AREA]->(a);

// HRA covers Khumbu & Annapurna
MATCH (rs:RescueService {id:'RSC-HRA'})
MATCH (a:Area) WHERE a.id IN ['A-KHMB','A-ANAP']
MERGE (rs)-[:COVERS_AREA]->(a);

// River rescue covers rafting areas
MATCH (rs:RescueService {id:'RSC-RIV'})
MATCH (act:Activity) WHERE act.id LIKE 'ACT-RAFT-%'
MERGE (rs)-[:COVERS_ACTIVITY]->(act);

// --- Police → Cities/Areas ---
MATCH (po:PoliceUnit) WHERE po.tmp_city_id IS NOT NULL
MATCH (c:City {id:po.tmp_city_id})
MERGE (po)-[:LOCATED_IN]->(c)
WITH po SET po.tmp_city_id = null;

MATCH (po:PoliceUnit) WHERE po.tmp_area_id IS NOT NULL
MATCH (a:Area {id:po.tmp_area_id})
MERGE (po)-[:LOCATED_IN]->(a)
WITH po SET po.tmp_area_id = null;

// --- Embassies → Kathmandu ---
MATCH (em:Embassy) WHERE em.tmp_city_id IS NOT NULL
MATCH (c:City {id:em.tmp_city_id})
MERGE (em)-[:LOCATED_IN]->(c)
WITH em SET em.tmp_city_id = null;

// --- Emergency Conditions → Severity Levels ---
MATCH (ec:EmergencyCondition) WHERE ec.tmp_severity IS NOT NULL
MATCH (sv:SeverityLevel {id:ec.tmp_severity})
MERGE (ec)-[:SEVERITY_LEVEL]->(sv)
WITH ec SET ec.tmp_severity = null;

// --- Emergency Conditions → Risk Factors ---
MATCH (ec:EmergencyCondition) WHERE ec.tmp_risk_id IS NOT NULL
MATCH (rf:RiskFactor {id:ec.tmp_risk_id})
MERGE (ec)-[:RELATED_RISK]->(rf)
WITH ec SET ec.tmp_risk_id = null;

// --- Severity → Response triggers ---
MATCH (sv:SeverityLevel {id:'SEV-CRIT'}), (rs:RescueService)
WHERE rs.type IN ['HelicopterRescue','InternationalEvac']
MERGE (sv)-[:TRIGGERS]->(rs);

MATCH (sv:SeverityLevel {id:'SEV-SEV'}), (rs:RescueService)
WHERE rs.type IN ['MountainRescue','PrivateEvacCoordinator']
MERGE (sv)-[:TRIGGERS]->(rs);

MATCH (sv:SeverityLevel {id:'SEV-MOD'}), (hsp:Hospital)
WHERE hsp.id LIKE 'HRA-%'
MERGE (sv)-[:REFER_TO]->(hsp);


// ================================================================
//  SECTION 9: LIFECYCLE STAGE BINDINGS
// ================================================================

// Hospitals, pharmacies → STG-SAF (Safety stage)
MATCH (h:Hospital), (stg:LifecycleStage {id:'STG-SAF'})
MERGE (h)-[:RELEVANT_TO_STAGE]->(stg);

MATCH (p:Pharmacy), (stg:LifecycleStage {id:'STG-SAF'})
MERGE (p)-[:RELEVANT_TO_STAGE]->(stg);

// Rescue services → STG-SAF
MATCH (rs:RescueService), (stg:LifecycleStage {id:'STG-SAF'})
MERGE (rs)-[:RELEVANT_TO_STAGE]->(stg);

// Police → STG-SAF
MATCH (po:PoliceUnit), (stg:LifecycleStage {id:'STG-SAF'})
MERGE (po)-[:RELEVANT_TO_STAGE]->(stg);

// Embassies → STG-SAF + STG-ENT
MATCH (em:Embassy), (s1:LifecycleStage {id:'STG-SAF'}), (s2:LifecycleStage {id:'STG-ENT'})
MERGE (em)-[:RELEVANT_TO_STAGE]->(s1)
MERGE (em)-[:RELEVANT_TO_STAGE]->(s2);

// Emergency hotlines → STG-SAF
MATCH (eh:EmergencyHotline), (stg:LifecycleStage {id:'STG-SAF'})
MERGE (eh)-[:RELEVANT_TO_STAGE]->(stg);

// Severity levels & conditions → STG-SAF
MATCH (sv:SeverityLevel), (stg:LifecycleStage {id:'STG-SAF'})
MERGE (sv)-[:RELEVANT_TO_STAGE]->(stg);
MATCH (ec:EmergencyCondition), (stg:LifecycleStage {id:'STG-SAF'})
MERGE (ec)-[:RELEVANT_TO_STAGE]->(stg);


// ================================================================
//  SECTION 10: CROSS-LINKS — Pharmacies with altitude medicine → trekking areas
// ================================================================

// Thamel pharmacies serve all treks (pre-trek purchase point)
MATCH (p:Pharmacy) WHERE p.has_altitude_medicine = true AND p.id STARTS WITH 'PHM-THAM'
MATCH (a:Area) WHERE a.id IN ['A-KHMB','A-ANAP','A-LANG','A-MANA']
MERGE (p)-[:SERVES_TREKKERS_TO]->(a);

// Namche pharmacy → Khumbu
MATCH (p:Pharmacy {id:'PHM-NMC'}), (a:Area {id:'A-KHMB'})
MERGE (p)-[:SERVES_TREKKERS_TO]->(a);

// Lakeside pharmacy → Annapurna
MATCH (p:Pharmacy {id:'PHM-LKSD'}), (a:Area {id:'A-ANAP'})
MERGE (p)-[:SERVES_TREKKERS_TO]->(a);


// ================================================================
//  SUMMARY
// ================================================================
MATCH (h:Hospital)          WITH count(h) AS hospitals
MATCH (p:Pharmacy)          WITH hospitals, count(p) AS pharmacies
MATCH (rs:RescueService)    WITH hospitals, pharmacies, count(rs) AS rescue
MATCH (po:PoliceUnit)       WITH hospitals, pharmacies, rescue, count(po) AS police
MATCH (em:Embassy)          WITH hospitals, pharmacies, rescue, police, count(em) AS embassies
MATCH (eh:EmergencyHotline) WITH hospitals, pharmacies, rescue, police, embassies, count(eh) AS hotlines
MATCH (sv:SeverityLevel)    WITH hospitals, pharmacies, rescue, police, embassies, hotlines, count(sv) AS severity
MATCH (ec:EmergencyCondition) WITH hospitals, pharmacies, rescue, police, embassies, hotlines, severity, count(ec) AS conditions
RETURN
  "15_safety_expanded loaded" AS status,
  hospitals, pharmacies, rescue, police, embassies, hotlines, severity, conditions,
  hospitals + pharmacies + rescue + police + embassies + hotlines + severity + conditions AS total_safety_nodes;
