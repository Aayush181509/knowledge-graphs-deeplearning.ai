// =============================================================
// 14_insurance_legal.cypher — Phase 7: Insurance, Permits & Legal
// Adds ~60+ new nodes:
//   - 8  Insurance Providers (new)
//   - 8  Insurance Products
//   - 7  Additional Permits
//   - 3  Visa Extensions / Rules
//   - 9  Authority / Regulatory Bodies
//   - Full relationship wiring:
//       Insurance ↔ Products ↔ Activities (altitude-based)
//       Authorities ↔ Permits ↔ Activities
//       Visa extensions & overstay rules
// All MERGE-based, idempotent.
// =============================================================
// DOES NOT duplicate existing from 03_catalog.cypher:
//   Insurance: INS-WN, INS-IMG, INS-SW, INS-AXA, INS-GLO, INS-NEP
//   Permits:   PMT-TIMS, PMT-SNP, PMT-KPL, PMT-ACAP, PMT-MCAP,
//              PMT-LNP, PMT-CNP, PMT-RAP-UM, PMT-RAP-MN, PMT-RAP-DO,
//              PMT-CLB-EV, PMT-CLB-NMA, PMT-DRN
//   Phase 4:   PMT-RAP-KN, PMT-RAP-MK, PMT-RAP-TS, PMT-RAP-NP,
//              PMT-RNP, PMT-PNP, PMT-KTP, PMT-SNJ
//   Visas:     V-T15, V-T30, V-T90, V-GRT, V-INX
// =============================================================


// ============ SCHEMA ============
CREATE CONSTRAINT insuranceproduct_id IF NOT EXISTS FOR (n:InsuranceProduct) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT authority_id        IF NOT EXISTS FOR (n:Authority)        REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT visaextension_id    IF NOT EXISTS FOR (n:VisaExtension)    REQUIRE n.id IS UNIQUE;


// ================================================================
//  SECTION 1: INSURANCE PROVIDERS (8 new)
// ================================================================

UNWIND [
  {id:'INS-ALZ', name:'Allianz Travel Insurance', country:'Germany',
   covers_helo_to_m:6000, covers_climb:true,
   premium_range_usd:'50-250/trip', claim_process:'Online + phone',
   note:'Widely accepted globally, strong European network'},
  {id:'INS-7C',  name:'Seven Corners',            country:'USA',
   covers_helo_to_m:7000, covers_climb:true,
   premium_range_usd:'60-300/trip', claim_process:'Online portal',
   note:'Specialty adventure travel coverage, popular with US trekkers'},
  {id:'INS-HEY', name:'Heymondo Travel Insurance', country:'Spain',
   covers_helo_to_m:5500, covers_climb:false,
   premium_range_usd:'35-180/trip', claim_process:'Mobile app + WhatsApp',
   note:'24/7 medical chat, budget-friendly trekking insurance'},
  {id:'INS-TKM', name:'Tokio Marine Insurance',   country:'Japan',
   covers_helo_to_m:5000, covers_climb:false,
   premium_range_usd:'40-200/trip', claim_process:'Agent-based',
   note:'Popular with Japanese trekking groups'},
  {id:'INS-BAJ', name:'Bajaj Allianz Travel Insurance', country:'India',
   covers_helo_to_m:4500, covers_climb:false,
   premium_range_usd:'15-80/trip', claim_process:'Online + branch',
   note:'Most popular insurer for Indian tourists to Nepal'},
  {id:'INS-NIC', name:'Nepal Insurance Company',  country:'Nepal',
   covers_helo_to_m:3500, covers_climb:false,
   premium_range_usd:'10-40/trip', claim_process:'Branch office',
   note:'Local domestic insurer, basic medical coverage'},
  {id:'INS-HIK', name:'HikingInsure.com',         country:'UK',
   covers_helo_to_m:6500, covers_climb:true,
   premium_range_usd:'55-280/trip', claim_process:'Online',
   note:'Specialist trekking & mountaineering insurer'},
  {id:'INS-CHA', name:'Chapka Insurance',         country:'France',
   covers_helo_to_m:5500, covers_climb:false,
   premium_range_usd:'30-150/trip', claim_process:'Online + phone',
   note:'Popular with French-speaking trekkers, good repatriation coverage'}
] AS i MERGE (ip:InsuranceProvider {id:i.id})
SET ip.name=i.name, ip.country=i.country,
    ip.covers_helo_to_m=i.covers_helo_to_m, ip.covers_climb=i.covers_climb,
    ip.premium_range_usd=i.premium_range_usd, ip.claim_process=i.claim_process,
    ip.note=i.note;


// ================================================================
//  SECTION 2: INSURANCE PRODUCTS (8)
// ================================================================

UNWIND [
  {id:'INSP-BASIC', name:'Basic Travel Insurance',
   coverage_type:'Medical + Trip Cancel', max_altitude_m:3000,
   covers_heli_evac:false, covers_climbing:false,
   typical_premium_usd:'30-80', max_medical_usd:50000,
   description:'Standard travel insurance for cultural tours and lowland travel',
   suitable_for:['Cultural','Pilgrimage','Wildlife Safari','City Tours'],
   providers:['INS-SW','INS-AXA','INS-BAJ','INS-NIC','INS-NEP','INS-CHA']},

  {id:'INSP-TREK', name:'Trekking Insurance (up to 5,500m)',
   coverage_type:'Medical + Heli Evacuation', max_altitude_m:5500,
   covers_heli_evac:true, covers_climbing:false,
   typical_premium_usd:'60-180', max_medical_usd:150000,
   description:'Covers helicopter evacuation for treks up to 5,500m. Required for EBC, ABC, Langtang, etc.',
   suitable_for:['EBC','ABC','ANC','Langtang','Manaslu','Poon Hill','Mardi Himal'],
   providers:['INS-WN','INS-HEY','INS-ALZ','INS-7C','INS-HIK','INS-CHA','INS-TKM']},

  {id:'INSP-HIGH', name:'High Altitude Trekking Insurance (up to 6,500m)',
   coverage_type:'Medical + Heli Evac + Peak', max_altitude_m:6500,
   covers_heli_evac:true, covers_climbing:true,
   typical_premium_usd:'120-300', max_medical_usd:250000,
   description:'Covers trekking peaks: Island Peak, Mera Peak, Lobuche East, Yala Peak',
   suitable_for:['Island Peak','Mera Peak','Lobuche East','Yala Peak','Three Passes'],
   providers:['INS-WN','INS-IMG','INS-7C','INS-HIK','INS-ALZ']},

  {id:'INSP-MOUNT', name:'Mountaineering Insurance (up to 8,849m)',
   coverage_type:'Full Expedition', max_altitude_m:8849,
   covers_heli_evac:true, covers_climbing:true,
   typical_premium_usd:'250-800', max_medical_usd:500000,
   description:'Full expedition coverage for 8000m peaks. Covers Everest, Lhotse, Cho Oyu, Dhaulagiri, Annapurna I',
   suitable_for:['Everest','Lhotse','Cho Oyu','Dhaulagiri','Annapurna I','Ama Dablam','Manaslu'],
   providers:['INS-GLO','INS-IMG','INS-7C','INS-HIK']},

  {id:'INSP-MEDEVAC', name:'Medical Evacuation Only',
   coverage_type:'Emergency Evacuation', max_altitude_m:8849,
   covers_heli_evac:true, covers_climbing:false,
   typical_premium_usd:'100-250', max_medical_usd:100000,
   description:'Emergency helicopter evacuation only — no general medical coverage',
   suitable_for:['All trekking','All climbing'],
   providers:['INS-GLO','INS-IMG']},

  {id:'INSP-CANCEL', name:'Trip Cancellation Insurance',
   coverage_type:'Trip Cancellation + Interruption', max_altitude_m:null,
   covers_heli_evac:false, covers_climbing:false,
   typical_premium_usd:'40-120', max_medical_usd:0,
   description:'Covers non-refundable costs if trip cancelled due to illness, weather, or emergency',
   suitable_for:['All activities'],
   providers:['INS-ALZ','INS-AXA','INS-WN','INS-HEY','INS-CHA','INS-BAJ']},

  {id:'INSP-ADVENT', name:'Adventure Sports Insurance',
   coverage_type:'Adventure Activities', max_altitude_m:5500,
   covers_heli_evac:true, covers_climbing:false,
   typical_premium_usd:'50-200', max_medical_usd:100000,
   description:'Covers paragliding, bungee, rafting, canyoning, zip-lining, mountain biking',
   suitable_for:['Paragliding','Bungee','Rafting','Canyoning','Zip-lining','Mountain Biking','Kayaking'],
   providers:['INS-WN','INS-7C','INS-ALZ','INS-HEY','INS-HIK']},

  {id:'INSP-LONGSTAY', name:'Long-Stay / Digital Nomad Insurance',
   coverage_type:'Extended Medical + Liability', max_altitude_m:3000,
   covers_heli_evac:false, covers_climbing:false,
   typical_premium_usd:'40-100/month', max_medical_usd:250000,
   description:'Monthly renewable insurance for extended stays, yoga retreats, volunteer programs',
   suitable_for:['Volunteering','Language Schools','Yoga','Long-term stay'],
   providers:['INS-SW','INS-HEY','INS-CHA']}
] AS p MERGE (ip:InsuranceProduct {id:p.id})
SET ip.name=p.name, ip.coverage_type=p.coverage_type,
    ip.max_altitude_m=p.max_altitude_m,
    ip.covers_heli_evac=p.covers_heli_evac,
    ip.covers_climbing=p.covers_climbing,
    ip.typical_premium_usd=p.typical_premium_usd,
    ip.max_medical_usd=p.max_medical_usd,
    ip.description=p.description,
    ip.suitable_for=p.suitable_for,
    ip.tmp_providers=p.providers;


// ================================================================
//  SECTION 3: ADDITIONAL PERMITS (7 new)
// ================================================================

UNWIND [
  {id:'PMT-BNP',  name:'Bardiya National Park Entry',       region:'Bardiya',
   cost_npr:1500, cost_usd:null, issued_by:'DNPWC', validity_days:1,
   note:'Entry fee for Bardiya NP, tiger watching safaris'},
  {id:'PMT-PARS', name:'Parsa National Park Entry',         region:'Parsa',
   cost_npr:1000, cost_usd:null, issued_by:'DNPWC', validity_days:1,
   note:'Part of Chitwan-Parsa complex, wildlife corridor'},
  {id:'PMT-SNNP', name:'Shivapuri-Nagarjun NP Entry',      region:'Kathmandu',
   cost_npr:1000, cost_usd:null, issued_by:'DNPWC', validity_days:1,
   note:'Day trek and mountain biking near Kathmandu'},
  {id:'PMT-RSH',  name:'Research Permit',                    region:'Nepal-wide',
   cost_usd:50, issued_by:'Dept. of Archaeology / DNPWC',
   validity_days:90, min_group_size:1, guide_required:false,
   note:'For academic/scientific research inside national parks or heritage sites'},
  {id:'PMT-SEVT', name:'Special Event Permit',               region:'Nepal-wide',
   cost_npr:10000, issued_by:'District Administration Office',
   validity_days:7,
   note:'Required for large gatherings, races, cultural events in public areas'},
  {id:'PMT-PHOT', name:'Commercial Photography/Film Permit', region:'Nepal-wide',
   cost_usd:200, issued_by:'Dept. of Tourism / Film Development Board',
   validity_days:30,
   note:'Required for commercial shoots, documentaries, feature films in heritage zones'},
  {id:'PMT-KTPR', name:'Koshi Tappu Wildlife Reserve Entry', region:'Koshi Tappu',
   cost_npr:1500, issued_by:'DNPWC', validity_days:1,
   note:'Wild buffalo reserve, migratory bird watching'}
] AS p MERGE (pe:Permit {id:p.id})
SET pe.name=p.name, pe.region=p.region,
    pe.cost_npr=p.cost_npr, pe.cost_usd=p.cost_usd,
    pe.issued_by=p.issued_by, pe.validity_days=p.validity_days,
    pe.min_group_size=p.min_group_size, pe.guide_required=p.guide_required,
    pe.note=p.note;


// ================================================================
//  SECTION 4: VISA EXTENSIONS & RULES (3)
// ================================================================

UNWIND [
  {id:'VX-EXT15', name:'Visa Extension (15-day)',
   cost_usd:30, max_extension_days:15,
   where:'Dept. of Immigration, New Baneshwar, Kathmandu',
   processing_days:1, documents:['Passport','Visa page copy','Passport photo','Application form'],
   coords:point({latitude:27.6915,longitude:85.3420}),
   note:'Same-day processing if applied before noon'},
  {id:'VX-EXT30', name:'Visa Extension (30-day)',
   cost_usd:50, max_extension_days:30,
   where:'Dept. of Immigration, New Baneshwar, Kathmandu',
   processing_days:1, documents:['Passport','Visa page copy','Passport photo','Application form'],
   coords:point({latitude:27.6915,longitude:85.3420}),
   note:'Can also extend at Immigration Office in Pokhara'},
  {id:'VX-RULES', name:'Nepal Visa Rules & Limits',
   max_stay_per_year_days:150, overstay_penalty_usd_per_day:5,
   overstay_note:'Beyond 30 days overstay may result in deportation + 5-year ban',
   on_arrival_available:true, on_arrival_airports:['AIR-TIA','AIR-GBA','AIR-PIA'],
   on_arrival_land:['LB-BIR','LB-KKR','LB-BEL','LB-NEP','LB-MAH'],
   visa_exemptions:['Indian nationals'],
   note:'Total stay cannot exceed 150 days per calendar year. Online pre-application available at immigration.gov.np'}
] AS vx MERGE (v:VisaExtension {id:vx.id})
SET v.name=vx.name, v.cost_usd=vx.cost_usd,
    v.max_extension_days=vx.max_extension_days,
    v.where=vx.where, v.processing_days=vx.processing_days,
    v.documents=vx.documents, v.coords=vx.coords,
    v.max_stay_per_year_days=vx.max_stay_per_year_days,
    v.overstay_penalty_usd_per_day=vx.overstay_penalty_usd_per_day,
    v.overstay_note=vx.overstay_note,
    v.on_arrival_available=vx.on_arrival_available,
    v.on_arrival_airports=vx.on_arrival_airports,
    v.on_arrival_land=vx.on_arrival_land,
    v.visa_exemptions=vx.visa_exemptions,
    v.note=vx.note;


// ================================================================
//  SECTION 5: AUTHORITY / REGULATORY BODIES (9)
// ================================================================

UNWIND [
  {id:'AUTH-NTB',  name:'Nepal Tourism Board',                   acronym:'NTB',
   type:'Promotion & Marketing', website:'welcomenepal.com',
   city_id:'CT-KTM',
   coords:point({latitude:27.7005,longitude:85.3275}),
   regulates:['TravelAgency','Guide','Porter'],
   issues:['PMT-TIMS'],
   note:'Primary tourism promotion body, operates TIMS card system'},
  {id:'AUTH-DOT',  name:'Department of Tourism',                  acronym:'DoT',
   type:'Regulation & Licensing', website:'tourism.gov.np',
   city_id:'CT-KTM',
   regulates:['TravelAgency','Mountaineering','Hotel'],
   issues:['PMT-CLB-EV','PMT-PHOT'],
   note:'Issues mountaineering permits (above 6,500m), hotel star ratings'},
  {id:'AUTH-DOI',  name:'Department of Immigration',               acronym:'DoI',
   type:'Immigration & Visa', website:'immigration.gov.np',
   city_id:'CT-KTM',
   coords:point({latitude:27.6915,longitude:85.3420}),
   regulates:['Visa'],
   issues:['PMT-RAP-UM','PMT-RAP-MN','PMT-RAP-DO','PMT-RAP-KN','PMT-RAP-MK','PMT-RAP-TS','PMT-RAP-NP'],
   note:'Issues restricted area permits, processes visa extensions. Offices in KTM (New Baneshwar) and Pokhara'},
  {id:'AUTH-TAAN', name:'Trekking Agencies Association of Nepal', acronym:'TAAN',
   type:'Industry Association', website:'taan.org.np',
   city_id:'CT-KTM',
   regulates:['TravelAgency'],
   issues:['PMT-TIMS'],
   note:'Licenses trekking agencies, co-issues TIMS cards with NTB'},
  {id:'AUTH-NMA',  name:'Nepal Mountaineering Association',       acronym:'NMA',
   type:'Mountaineering Authority', website:'nepalmountaineering.org',
   city_id:'CT-KTM',
   regulates:['Guide','Mountaineering'],
   issues:['PMT-CLB-NMA'],
   note:'Issues peak climbing permits for 33 NMA peaks (below 6,500m), certifies climbing guides'},
  {id:'AUTH-NATTA',name:'Nepal Association of Tour & Travel Agents', acronym:'NATTA',
   type:'Industry Association', website:'natta.org.np',
   city_id:'CT-KTM',
   regulates:['TravelAgency'],
   issues:[],
   note:'Represents general tour operators and travel agents'},
  {id:'AUTH-CAAN', name:'Civil Aviation Authority of Nepal',      acronym:'CAAN',
   type:'Aviation Regulator', website:'caanepal.gov.np',
   city_id:'CT-KTM',
   regulates:['Airline','HelicopterOperator','ScenicFlight'],
   issues:['PMT-DRN'],
   note:'Regulates all aviation, issues drone permits, manages airports'},
  {id:'AUTH-DNPWC',name:'Department of National Parks and Wildlife Conservation', acronym:'DNPWC',
   type:'Conservation & Parks', website:'dnpwc.gov.np',
   city_id:'CT-KTM',
   regulates:['NationalPark','WildlifeReserve'],
   issues:['PMT-SNP','PMT-CNP','PMT-LNP','PMT-BNP','PMT-PARS','PMT-SNNP','PMT-KTP','PMT-PNP','PMT-RNP','PMT-KTPR','PMT-SNJ'],
   note:'Manages 12 national parks, 1 wildlife reserve, 1 hunting reserve, 6 conservation areas'},
  {id:'AUTH-NTNC', name:'National Trust for Nature Conservation', acronym:'NTNC',
   type:'Conservation Trust', website:'ntnc.org.np',
   city_id:'CT-KTM',
   regulates:['ConservationArea'],
   issues:['PMT-ACAP','PMT-MCAP'],
   note:'Manages Annapurna and Manaslu Conservation Areas, operates conservation checkpoints'}
] AS a MERGE (au:Authority {id:a.id})
SET au.name=a.name, au.acronym=a.acronym, au.type=a.type,
    au.website=a.website, au.coords=a.coords,
    au.note=a.note,
    au.tmp_city_id=a.city_id,
    au.tmp_regulates=a.regulates,
    au.tmp_issues=a.issues;


// ================================================================
//  SECTION 6: RESOLVE RELATIONSHIPS — Insurance Products ↔ Providers
// ================================================================

// Wire each InsuranceProduct to its providers
MATCH (ip:InsuranceProduct) WHERE ip.tmp_providers IS NOT NULL
UNWIND ip.tmp_providers AS prov_id
MATCH (ins:InsuranceProvider {id:prov_id})
MERGE (ip)-[:OFFERED_BY]->(ins)
WITH ip SET ip.tmp_providers = null;


// ================================================================
//  SECTION 7: RESOLVE RELATIONSHIPS — Insurance ↔ Activities (altitude-based)
// ================================================================

// Basic insurance → lowland activities (< 3000m)
MATCH (ip:InsuranceProduct {id:'INSP-BASIC'})
MATCH (act:Activity) WHERE act.max_alt IS NOT NULL AND act.max_alt <= 3000
MERGE (ip)-[:COVERS]->(act);

// Trekking insurance → activities up to 5500m
MATCH (ip:InsuranceProduct {id:'INSP-TREK'})
MATCH (act:Activity) WHERE act.max_alt IS NOT NULL AND act.max_alt <= 5500 AND act.max_alt > 3000
MERGE (ip)-[:COVERS]->(act);

// High-altitude trekking insurance → activities 5500-6500m
MATCH (ip:InsuranceProduct {id:'INSP-HIGH'})
MATCH (act:Activity) WHERE act.max_alt IS NOT NULL AND act.max_alt <= 6500 AND act.max_alt > 5500
MERGE (ip)-[:COVERS]->(act);

// Mountaineering insurance → everything above 6500m
MATCH (ip:InsuranceProduct {id:'INSP-MOUNT'})
MATCH (act:Activity) WHERE act.max_alt IS NOT NULL AND act.max_alt > 6500
MERGE (ip)-[:COVERS]->(act);

// Adventure sports insurance → specific adventure activities
MATCH (ip:InsuranceProduct {id:'INSP-ADVENT'})
MATCH (act:Activity) WHERE act.id IN ['ACT-PARA','ACT-BUNG','ACT-RAFT-TR','ACT-RAFT-SK','ACT-RAFT-BK',
  'ACT-RAFT-KG','ACT-RAFT-MA','ACT-RAFT-SE','ACT-RAFT-KR','ACT-RAFT-TM',
  'ACT-ZIP','ACT-CANY','ACT-KAYP','ACT-MTBK','ACT-MTB-PK','ACT-SUP',
  'ACT-RCNJ','ACT-RCHB','ACT-SKYD','ACT-HBAL']
MERGE (ip)-[:COVERS]->(act);


// ================================================================
//  SECTION 8: RESOLVE RELATIONSHIPS — Authorities
// ================================================================

// Authorities → Cities
MATCH (au:Authority) WHERE au.tmp_city_id IS NOT NULL
MATCH (c:City {id:au.tmp_city_id})
MERGE (au)-[:LOCATED_IN]->(c)
WITH au SET au.tmp_city_id = null;

// Authorities → Permits they issue
MATCH (au:Authority) WHERE au.tmp_issues IS NOT NULL AND size(au.tmp_issues) > 0
UNWIND au.tmp_issues AS pmt_id
MATCH (p:Permit {id:pmt_id})
MERGE (au)-[:ISSUES]->(p)
WITH au SET au.tmp_issues = null;

// Clean up tmp_regulates (informational, not FK-resolved — stored as property)
MATCH (au:Authority) WHERE au.tmp_regulates IS NOT NULL
SET au.regulates = au.tmp_regulates
REMOVE au.tmp_regulates;


// ================================================================
//  SECTION 9: VISA ↔ VISA EXTENSION LINKS
// ================================================================

// Link extensions to the visa types they can extend
MATCH (vx:VisaExtension) WHERE vx.max_extension_days IS NOT NULL
MATCH (v:Visa) WHERE v.id IN ['V-T15','V-T30','V-T90']
MERGE (vx)-[:EXTENDS]->(v);

// Link visa rules to all visa types
MATCH (vx:VisaExtension {id:'VX-RULES'})
MATCH (v:Visa)
MERGE (vx)-[:APPLIES_TO]->(v);

// Link visa extensions to Immigration authority
MATCH (vx:VisaExtension), (auth:Authority {id:'AUTH-DOI'})
MERGE (auth)-[:PROCESSES]->(vx);


// ================================================================
//  SECTION 10: NEW PERMITS ↔ ACTIVITY LINKS
// ================================================================

// Bardiya NP entry → Bardiya activities
MATCH (p:Permit {id:'PMT-BNP'}), (act:Activity)
WHERE act.id IN ['ACT-BRD-SAF','ACT-PAR-SAF']
MERGE (p)-[:REQUIRED_FOR]->(act);

// Shivapuri-Nagarjun → relevant activities (hiking near KTM)
MATCH (p:Permit {id:'PMT-SNNP'}), (act:Activity)
WHERE act.id IN ['ACT-MTB-PK']
MERGE (p)-[:REQUIRED_FOR]->(act);

// Koshi Tappu → bird watching
MATCH (p:Permit {id:'PMT-KTPR'}), (act:Activity)
WHERE act.id IN ['ACT-KOSH']
MERGE (p)-[:REQUIRED_FOR]->(act);

// Commercial photography → photo activities
MATCH (p:Permit {id:'PMT-PHOT'}), (ph:Photographer)
MERGE (p)-[:REQUIRED_FOR_COMMERCIAL]->(ph);


// ================================================================
//  SECTION 11: LIFECYCLE STAGE BINDINGS
// ================================================================

// Insurance products → STG-PRE (plan before travel)
MATCH (ip:InsuranceProduct), (stg:LifecycleStage {id:'STG-PRE'})
MERGE (ip)-[:RELEVANT_TO_STAGE]->(stg);

// Insurance providers → STG-FIN (financial planning)
MATCH (ins:InsuranceProvider), (stg:LifecycleStage {id:'STG-FIN'})
MERGE (ins)-[:RELEVANT_TO_STAGE]->(stg);

// Permits → STG-PRE
MATCH (p:Permit), (stg:LifecycleStage {id:'STG-PRE'})
MERGE (p)-[:RELEVANT_TO_STAGE]->(stg);

// Visas & extensions → STG-ENT (entry stage)
MATCH (v:Visa), (stg:LifecycleStage {id:'STG-ENT'})
MERGE (v)-[:RELEVANT_TO_STAGE]->(stg);
MATCH (vx:VisaExtension), (stg:LifecycleStage {id:'STG-ENT'})
MERGE (vx)-[:RELEVANT_TO_STAGE]->(stg);

// Authorities → STG-PRE (plan/regulatory awareness)
MATCH (au:Authority), (stg:LifecycleStage {id:'STG-PRE'})
MERGE (au)-[:RELEVANT_TO_STAGE]->(stg);


// ================================================================
//  SECTION 12: CROSS-LINKS — Insurance ↔ Hospitals
// ================================================================

// Wire existing hospitals to new insurance providers they accept
// CIWEC accepts most international insurers
MATCH (h:Hospital {id:'HSP-CIWEC'}), (ins:InsuranceProvider)
WHERE ins.id IN ['INS-ALZ','INS-7C','INS-HEY','INS-HIK','INS-CHA']
MERGE (h)-[:ACCEPTS_INSURANCE]->(ins);

// Grande Hospital
MATCH (h:Hospital {id:'HSP-GRD'}), (ins:InsuranceProvider)
WHERE ins.id IN ['INS-ALZ','INS-7C','INS-BAJ']
MERGE (h)-[:ACCEPTS_INSURANCE]->(ins);

// NORVIC
MATCH (h:Hospital {id:'HSP-NORV'}), (ins:InsuranceProvider)
WHERE ins.id IN ['INS-ALZ','INS-BAJ','INS-NIC']
MERGE (h)-[:ACCEPTS_INSURANCE]->(ins);


// ================================================================
//  SUMMARY
// ================================================================
MATCH (ins:InsuranceProvider) WITH count(ins) AS providers
MATCH (ip:InsuranceProduct)  WITH providers, count(ip) AS products
MATCH (p:Permit)             WITH providers, products, count(p) AS permits
MATCH (v:Visa)               WITH providers, products, permits, count(v) AS visas
MATCH (vx:VisaExtension)     WITH providers, products, permits, visas, count(vx) AS extensions
MATCH (au:Authority)         WITH providers, products, permits, visas, extensions, count(au) AS authorities
RETURN
  "14_insurance_legal loaded" AS status,
  providers, products, permits, visas, extensions, authorities,
  providers + products + permits + visas + extensions + authorities AS total_legal_nodes;
