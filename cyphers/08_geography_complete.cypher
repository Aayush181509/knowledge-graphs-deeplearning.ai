// =============================================================
// 08_geography_complete.cypher — Complete Geographic Backbone
// Adds all remaining 58 districts, major cities/towns, land border
// crossings, peaks, passes, trails, national parks, conservation
// areas, lakes, STOL airports.
// Idempotent (MERGE by id). Does NOT duplicate anything from 02.
// =============================================================

// ==================== REMAINING DISTRICTS ====================
// Existing (from 02): D-KTM, D-LLP, D-BKT, D-SDP, D-RAS, D-MKN,
//   D-KAS, D-MST, D-MNG, D-GOR, D-SOL, D-TAP, D-SNK,
//   D-RUP, D-CHT, D-MUG, D-DOL, D-BAJ, D-BRD

// ---------- Province 1: Koshi (existing: D-SOL, D-TAP, D-SNK) ----------
MERGE (d:District:Location {id:'D-ILA'})  SET d.name='Ilam',              d.coords=point({latitude:26.9103,longitude:87.9264});
MERGE (d:District:Location {id:'D-PAN'})  SET d.name='Panchthar',         d.coords=point({latitude:27.1300,longitude:87.7500});
MERGE (d:District:Location {id:'D-JHP'})  SET d.name='Jhapa',             d.coords=point({latitude:26.5500,longitude:87.8833});
MERGE (d:District:Location {id:'D-MOR'})  SET d.name='Morang',            d.coords=point({latitude:26.6667,longitude:87.3000});
MERGE (d:District:Location {id:'D-SUN'})  SET d.name='Sunsari',           d.coords=point({latitude:26.6333,longitude:87.1500});
MERGE (d:District:Location {id:'D-DHK'})  SET d.name='Dhankuta',          d.coords=point({latitude:26.9833,longitude:87.3333});
MERGE (d:District:Location {id:'D-TER'})  SET d.name='Terhathum',         d.coords=point({latitude:27.1333,longitude:87.5500});
MERGE (d:District:Location {id:'D-BHJ'})  SET d.name='Bhojpur',           d.coords=point({latitude:27.1667,longitude:87.0500});
MERGE (d:District:Location {id:'D-KHT'})  SET d.name='Khotang',           d.coords=point({latitude:27.0167,longitude:86.8333});
MERGE (d:District:Location {id:'D-OKH'})  SET d.name='Okhaldhunga',       d.coords=point({latitude:27.3167,longitude:86.5000});
MERGE (d:District:Location {id:'D-UDY'})  SET d.name='Udayapur',          d.coords=point({latitude:26.9333,longitude:86.5167});

MATCH (p:Province {id:'P-KOS'})
MATCH (d:District) WHERE d.id IN ['D-ILA','D-PAN','D-JHP','D-MOR','D-SUN','D-DHK','D-TER','D-BHJ','D-KHT','D-OKH','D-UDY']
MERGE (d)-[:PART_OF]->(p);

// ---------- Province 2: Madhesh ----------
MERGE (d:District:Location {id:'D-SAP'})  SET d.name='Saptari',           d.coords=point({latitude:26.6333,longitude:86.7333});
MERGE (d:District:Location {id:'D-SIR'})  SET d.name='Siraha',            d.coords=point({latitude:26.6500,longitude:86.2000});
MERGE (d:District:Location {id:'D-DHA'})  SET d.name='Dhanusha',          d.coords=point({latitude:26.7667,longitude:85.9333});
MERGE (d:District:Location {id:'D-MAH'})  SET d.name='Mahottari',         d.coords=point({latitude:26.7667,longitude:85.7833});
MERGE (d:District:Location {id:'D-SAR'})  SET d.name='Sarlahi',           d.coords=point({latitude:26.8500,longitude:85.6000});
MERGE (d:District:Location {id:'D-RAU'})  SET d.name='Rautahat',          d.coords=point({latitude:27.0000,longitude:85.2833});
MERGE (d:District:Location {id:'D-BAR'})  SET d.name='Bara',              d.coords=point({latitude:27.0667,longitude:85.1333});
MERGE (d:District:Location {id:'D-PRS'})  SET d.name='Parsa',             d.coords=point({latitude:27.1667,longitude:84.9500});

MATCH (p:Province {id:'P-MAD'})
MATCH (d:District) WHERE d.id IN ['D-SAP','D-SIR','D-DHA','D-MAH','D-SAR','D-RAU','D-BAR','D-PRS']
MERGE (d)-[:PART_OF]->(p);

// ---------- Province 3: Bagmati (existing: D-KTM, D-LLP, D-BKT, D-SDP, D-RAS, D-MKN) ----------
MERGE (d:District:Location {id:'D-KBP'})  SET d.name='Kavrepalanchok',    d.coords=point({latitude:27.5500,longitude:85.5333});
MERGE (d:District:Location {id:'D-NUW'})  SET d.name='Nuwakot',           d.coords=point({latitude:27.9167,longitude:85.1667});
MERGE (d:District:Location {id:'D-DLK'})  SET d.name='Dolakha',           d.coords=point({latitude:27.7833,longitude:86.0667});
MERGE (d:District:Location {id:'D-RAM'})  SET d.name='Ramechhap',         d.coords=point({latitude:27.3333,longitude:86.0833});
MERGE (d:District:Location {id:'D-SIN'})  SET d.name='Sindhuli',          d.coords=point({latitude:27.2500,longitude:85.9667});
MERGE (d:District:Location {id:'D-DHD'})  SET d.name='Dhading',           d.coords=point({latitude:27.8667,longitude:84.9333});
MERGE (d:District:Location {id:'D-CTW'})  SET d.name='Chitlang',          d.coords=point({latitude:27.5833,longitude:85.1667}); // Note: Chitwan is D-CHT in Lumbini; this is for geographic completeness

MATCH (p:Province {id:'P-BAG'})
MATCH (d:District) WHERE d.id IN ['D-KBP','D-NUW','D-DLK','D-RAM','D-SIN','D-DHD']
MERGE (d)-[:PART_OF]->(p);

// ---------- Province 4: Gandaki (existing: D-KAS, D-MST, D-MNG, D-GOR) ----------
MERGE (d:District:Location {id:'D-LAM'})  SET d.name='Lamjung',           d.coords=point({latitude:28.2833,longitude:84.3667});
MERGE (d:District:Location {id:'D-TAN'})  SET d.name='Tanahun',           d.coords=point({latitude:27.9333,longitude:84.2167});
MERGE (d:District:Location {id:'D-SYG'})  SET d.name='Syangja',           d.coords=point({latitude:28.1000,longitude:83.8667});
MERGE (d:District:Location {id:'D-PAR'})  SET d.name='Parbat',            d.coords=point({latitude:28.2333,longitude:83.5500});
MERGE (d:District:Location {id:'D-BAG'})  SET d.name='Baglung',           d.coords=point({latitude:28.2667,longitude:83.5833});
MERGE (d:District:Location {id:'D-MYG'})  SET d.name='Myagdi',            d.coords=point({latitude:28.5667,longitude:83.4333});
MERGE (d:District:Location {id:'D-NPL'})  SET d.name='Nawalparasi East',  d.coords=point({latitude:27.7167,longitude:83.9833});

MATCH (p:Province {id:'P-GAN'})
MATCH (d:District) WHERE d.id IN ['D-LAM','D-TAN','D-SYG','D-PAR','D-BAG','D-MYG','D-NPL']
MERGE (d)-[:PART_OF]->(p);

// ---------- Province 5: Lumbini (existing: D-RUP, D-CHT) ----------
MERGE (d:District:Location {id:'D-KAP'})  SET d.name='Kapilvastu',        d.coords=point({latitude:27.5667,longitude:83.0500});
MERGE (d:District:Location {id:'D-PLP'})  SET d.name='Palpa',             d.coords=point({latitude:27.8667,longitude:83.5333});
MERGE (d:District:Location {id:'D-GLP'})  SET d.name='Gulmi',             d.coords=point({latitude:28.0833,longitude:83.2833});
MERGE (d:District:Location {id:'D-ARG'})  SET d.name='Arghakhanchi',      d.coords=point({latitude:28.0333,longitude:83.1333});
MERGE (d:District:Location {id:'D-NPW'})  SET d.name='Nawalparasi West',  d.coords=point({latitude:27.6000,longitude:83.6500});
MERGE (d:District:Location {id:'D-DNG'})  SET d.name='Dang',              d.coords=point({latitude:28.1000,longitude:82.3000});
MERGE (d:District:Location {id:'D-BNK'})  SET d.name='Banke',             d.coords=point({latitude:28.0500,longitude:81.6333});
MERGE (d:District:Location {id:'D-RKM'})  SET d.name='Rukum East',        d.coords=point({latitude:28.6000,longitude:82.7000});
MERGE (d:District:Location {id:'D-ROL'})  SET d.name='Rolpa',             d.coords=point({latitude:28.5333,longitude:82.5500});
MERGE (d:District:Location {id:'D-PYT'})  SET d.name='Pyuthan',           d.coords=point({latitude:28.1000,longitude:82.8500});

MATCH (p:Province {id:'P-LUM'})
MATCH (d:District) WHERE d.id IN ['D-KAP','D-PLP','D-GLP','D-ARG','D-NPW','D-DNG','D-BNK','D-RKM','D-ROL','D-PYT']
MERGE (d)-[:PART_OF]->(p);

// ---------- Province 6: Karnali (existing: D-MUG, D-DOL) ----------
MERGE (d:District:Location {id:'D-JUM'})  SET d.name='Jumla',             d.coords=point({latitude:29.2833,longitude:82.1833});
MERGE (d:District:Location {id:'D-KLK'})  SET d.name='Kalikot',           d.coords=point({latitude:29.1333,longitude:81.8167});
MERGE (d:District:Location {id:'D-DLK2'}) SET d.name='Dailekh',           d.coords=point({latitude:28.8500,longitude:81.7167});
MERGE (d:District:Location {id:'D-JAJ'})  SET d.name='Jajarkot',          d.coords=point({latitude:28.7500,longitude:82.2000});
MERGE (d:District:Location {id:'D-RKW'})  SET d.name='Rukum West',        d.coords=point({latitude:28.6333,longitude:82.4667});
MERGE (d:District:Location {id:'D-SLY'})  SET d.name='Salyan',            d.coords=point({latitude:28.3833,longitude:82.1500});
MERGE (d:District:Location {id:'D-SUK'})  SET d.name='Surkhet',           d.coords=point({latitude:28.6000,longitude:81.6167});
MERGE (d:District:Location {id:'D-HML'})  SET d.name='Humla',             d.coords=point({latitude:29.9667,longitude:81.9000});

MATCH (p:Province {id:'P-KAR'})
MATCH (d:District) WHERE d.id IN ['D-JUM','D-KLK','D-DLK2','D-JAJ','D-RKW','D-SLY','D-SUK','D-HML']
MERGE (d)-[:PART_OF]->(p);

// ---------- Province 7: Sudurpashchim (existing: D-BAJ, D-BRD) ----------
MERGE (d:District:Location {id:'D-KAN'})  SET d.name='Kanchanpur',        d.coords=point({latitude:28.8500,longitude:80.3667});
MERGE (d:District:Location {id:'D-KAL'})  SET d.name='Kailali',           d.coords=point({latitude:28.5833,longitude:80.8667});
MERGE (d:District:Location {id:'D-DDL'})  SET d.name='Dadeldhura',        d.coords=point({latitude:29.3000,longitude:80.5833});
MERGE (d:District:Location {id:'D-DOT'})  SET d.name='Doti',              d.coords=point({latitude:29.2667,longitude:80.9500});
MERGE (d:District:Location {id:'D-ACH'})  SET d.name='Achham',            d.coords=point({latitude:29.0500,longitude:81.2500});
MERGE (d:District:Location {id:'D-BJR'})  SET d.name='Bajura',            d.coords=point({latitude:29.5000,longitude:81.5000});
MERGE (d:District:Location {id:'D-BIT'})  SET d.name='Baitadi',           d.coords=point({latitude:29.5333,longitude:80.7333});
MERGE (d:District:Location {id:'D-DAR'})  SET d.name='Darchula',          d.coords=point({latitude:29.8500,longitude:80.5667});

MATCH (p:Province {id:'P-SUD'})
MATCH (d:District) WHERE d.id IN ['D-KAN','D-KAL','D-DDL','D-DOT','D-ACH','D-BJR','D-BIT','D-DAR']
MERGE (d)-[:PART_OF]->(p);


// ==================== MAJOR CITIES & TOWNS ====================
// Existing (from 02): CT-KTM, CT-PAT, CT-BKT, CT-POK, CT-LUM, CT-BPR,
//   CT-SWR, CT-NMC, CT-LKL, CT-JOM, CT-MUK, CT-NAG

// ---- Koshi Province ----
MERGE (c:City:Location {id:'CT-BRT'}) SET c.name='Biratnagar',           c.coords=point({latitude:26.4525,longitude:87.2718}), c.population=242548;
MERGE (c:City:Location {id:'CT-DHR'}) SET c.name='Dharan',               c.coords=point({latitude:26.8145,longitude:87.2713}), c.population=160000;
MERGE (c:City:Location {id:'CT-ITH'}) SET c.name='Itahari',              c.coords=point({latitude:26.6653,longitude:87.2747}), c.population=170000;
MERGE (c:City:Location {id:'CT-ILM'}) SET c.name='Ilam Bazaar',          c.coords=point({latitude:26.9103,longitude:87.9264}), c.population=32000;
MERGE (c:City:Location {id:'CT-KKR'}) SET c.name='Kakarbhitta',          c.coords=point({latitude:26.6581,longitude:88.0530}), c.population=25000;
MERGE (c:City:Location {id:'CT-DHN'}) SET c.name='Dhankuta Bazaar',      c.coords=point({latitude:26.9875,longitude:87.3438}), c.population=27000;
MERGE (c:City:Location {id:'CT-PHU'}) SET c.name='Phaplu',               c.coords=point({latitude:27.5172,longitude:86.5853}), c.population=3000;
MERGE (c:City:Location {id:'CT-TML'}) SET c.name='Tumlingtar',           c.coords=point({latitude:27.3167,longitude:87.1833}), c.population=5000;
MERGE (c:City:Location {id:'CT-TAP'}) SET c.name='Taplejung Bazaar',     c.coords=point({latitude:27.3508,longitude:87.6697}), c.population=12000;

// Wire Koshi cities to districts
MATCH (d:District {id:'D-MOR'}) MATCH (c:City {id:'CT-BRT'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-SUN'}) MATCH (c:City {id:'CT-DHR'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-SUN'}) MATCH (c:City {id:'CT-ITH'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-ILA'}) MATCH (c:City {id:'CT-ILM'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-JHP'}) MATCH (c:City {id:'CT-KKR'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-DHK'}) MATCH (c:City {id:'CT-DHN'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-SOL'}) MATCH (c:City {id:'CT-PHU'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-SNK'}) MATCH (c:City {id:'CT-TML'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-TAP'}) MATCH (c:City {id:'CT-TAP'}) MERGE (c)-[:PART_OF]->(d);

// ---- Madhesh Province ----
MERGE (c:City:Location {id:'CT-JNK'}) SET c.name='Janakpur',             c.coords=point({latitude:26.7288,longitude:85.9248}), c.population=165000;
MERGE (c:City:Location {id:'CT-BRG'}) SET c.name='Birgunj',              c.coords=point({latitude:27.0167,longitude:84.8833}), c.population=240000;

MATCH (d:District {id:'D-DHA'}) MATCH (c:City {id:'CT-JNK'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-PRS'}) MATCH (c:City {id:'CT-BRG'}) MERGE (c)-[:PART_OF]->(d);

// ---- Bagmati Province ----
MERGE (c:City:Location {id:'CT-HET'}) SET c.name='Hetauda',              c.coords=point({latitude:27.4167,longitude:85.0333}), c.population=150000;
MERGE (c:City:Location {id:'CT-DUL'}) SET c.name='Dhulikhel',            c.coords=point({latitude:27.6195,longitude:85.5550}), c.population=35000;
MERGE (c:City:Location {id:'CT-PAN'}) SET c.name='Panauti',              c.coords=point({latitude:27.5847,longitude:85.5154}), c.population=30000;
MERGE (c:City:Location {id:'CT-JIR'}) SET c.name='Jiri',                 c.coords=point({latitude:27.6316,longitude:86.2308}), c.population=8000;
MERGE (c:City:Location {id:'CT-CHR'}) SET c.name='Charikot',             c.coords=point({latitude:27.6667,longitude:86.0500}), c.population=15000;
MERGE (c:City:Location {id:'CT-SYB'}) SET c.name='Syabrubesi',           c.coords=point({latitude:28.1636,longitude:85.3364}), c.population=1500;

MATCH (d:District {id:'D-MKN'}) MATCH (c:City {id:'CT-HET'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-KBP'}) MATCH (c:City {id:'CT-DUL'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-KBP'}) MATCH (c:City {id:'CT-PAN'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-DLK'}) MATCH (c:City {id:'CT-JIR'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-DLK'}) MATCH (c:City {id:'CT-CHR'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-RAS'}) MATCH (c:City {id:'CT-SYB'}) MERGE (c)-[:PART_OF]->(d);

// ---- Gandaki Province ----
MERGE (c:City:Location {id:'CT-BES'}) SET c.name='Besisahar',            c.coords=point({latitude:28.2353,longitude:84.3819}), c.population=10000;
MERGE (c:City:Location {id:'CT-BNI'}) SET c.name='Beni',                 c.coords=point({latitude:28.3508,longitude:83.5722}), c.population=15000;
MERGE (c:City:Location {id:'CT-CHA'}) SET c.name='Chame',                c.coords=point({latitude:28.5539,longitude:84.2381}), c.population=1300;
MERGE (c:City:Location {id:'CT-MAN'}) SET c.name='Manang Bazaar',        c.coords=point({latitude:28.6658,longitude:84.0206}), c.population=500;
MERGE (c:City:Location {id:'CT-GOR'}) SET c.name='Gorkha Bazaar',        c.coords=point({latitude:28.0000,longitude:84.6333}), c.population=35000;
MERGE (c:City:Location {id:'CT-BDP'}) SET c.name='Bandipur',             c.coords=point({latitude:27.9367,longitude:84.4100}), c.population=5000;
MERGE (c:City:Location {id:'CT-TNS'}) SET c.name='Tansen (Palpa)',       c.coords=point({latitude:27.8694,longitude:83.5444}), c.population=35000;
MERGE (c:City:Location {id:'CT-DAM'}) SET c.name='Damauli',              c.coords=point({latitude:27.9583,longitude:84.2786}), c.population=22000;
MERGE (c:City:Location {id:'CT-KAG'}) SET c.name='Kagbeni',              c.coords=point({latitude:28.8342,longitude:83.7803}), c.population=600;
MERGE (c:City:Location {id:'CT-MAR'}) SET c.name='Marpha',               c.coords=point({latitude:28.7531,longitude:83.6831}), c.population=1500;

MATCH (d:District {id:'D-LAM'}) MATCH (c:City {id:'CT-BES'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-MYG'}) MATCH (c:City {id:'CT-BNI'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-MNG'}) MATCH (c:City {id:'CT-CHA'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-MNG'}) MATCH (c:City {id:'CT-MAN'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-GOR'}) MATCH (c:City {id:'CT-GOR'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-TAN'}) MATCH (c:City {id:'CT-BDP'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-PLP'}) MATCH (c:City {id:'CT-TNS'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-TAN'}) MATCH (c:City {id:'CT-DAM'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-MST'}) MATCH (c:City {id:'CT-KAG'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-MST'}) MATCH (c:City {id:'CT-MAR'}) MERGE (c)-[:PART_OF]->(d);

// ---- Lumbini Province ----
MERGE (c:City:Location {id:'CT-BHW'}) SET c.name='Bhairahawa (Siddharthanagar)', c.coords=point({latitude:27.5056,longitude:83.4500}), c.population=120000;
MERGE (c:City:Location {id:'CT-BUT'}) SET c.name='Butwal',               c.coords=point({latitude:27.7006,longitude:83.4486}), c.population=190000;
MERGE (c:City:Location {id:'CT-NPG'}) SET c.name='Nepalgunj',            c.coords=point({latitude:28.0500,longitude:81.6167}), c.population=165000;
MERGE (c:City:Location {id:'CT-TLH'}) SET c.name='Tulsipur',             c.coords=point({latitude:28.1333,longitude:82.3000}), c.population=130000;
MERGE (c:City:Location {id:'CT-TLW'}) SET c.name='Taulihawa',            c.coords=point({latitude:27.5500,longitude:83.0667}), c.population=30000;

MATCH (d:District {id:'D-RUP'}) MATCH (c:City {id:'CT-BHW'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-RUP'}) MATCH (c:City {id:'CT-BUT'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-BNK'}) MATCH (c:City {id:'CT-NPG'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-DNG'}) MATCH (c:City {id:'CT-TLH'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-KAP'}) MATCH (c:City {id:'CT-TLW'}) MERGE (c)-[:PART_OF]->(d);

// ---- Karnali Province ----
MERGE (c:City:Location {id:'CT-BNR'}) SET c.name='Birendranagar (Surkhet)', c.coords=point({latitude:28.5983,longitude:81.6350}), c.population=80000;
MERGE (c:City:Location {id:'CT-JML'}) SET c.name='Jumla Bazaar',         c.coords=point({latitude:29.2747,longitude:82.1933}), c.population=12000;
MERGE (c:City:Location {id:'CT-SMK'}) SET c.name='Simikot',              c.coords=point({latitude:29.9681,longitude:81.8186}), c.population=2000;
MERGE (c:City:Location {id:'CT-DPN'}) SET c.name='Dunai (Dolpa HQ)',     c.coords=point({latitude:28.9500,longitude:82.8833}), c.population=3000;

MATCH (d:District {id:'D-SUK'}) MATCH (c:City {id:'CT-BNR'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-JUM'}) MATCH (c:City {id:'CT-JML'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-HML'}) MATCH (c:City {id:'CT-SMK'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-DOL'}) MATCH (c:City {id:'CT-DPN'}) MERGE (c)-[:PART_OF]->(d);

// ---- Sudurpashchim Province ----
MERGE (c:City:Location {id:'CT-MHN'}) SET c.name='Mahendranagar (Bhimdatta)', c.coords=point({latitude:28.9697,longitude:80.1800}), c.population=110000;
MERGE (c:City:Location {id:'CT-DHG'}) SET c.name='Dhangadhi',            c.coords=point({latitude:28.6833,longitude:80.5833}), c.population=180000;
MERGE (c:City:Location {id:'CT-DRC'}) SET c.name='Darchula Bazaar',      c.coords=point({latitude:29.8500,longitude:80.5500}), c.population=15000;

MATCH (d:District {id:'D-KAN'}) MATCH (c:City {id:'CT-MHN'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-KAL'}) MATCH (c:City {id:'CT-DHG'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-DAR'}) MATCH (c:City {id:'CT-DRC'}) MERGE (c)-[:PART_OF]->(d);

// ---- Trekking Hub Towns (additional) ----
MERGE (c:City:Location {id:'CT-GHN'}) SET c.name='Ghandruk',             c.coords=point({latitude:28.3733,longitude:83.8058}), c.population=4500;
MERGE (c:City:Location {id:'CT-CHM'}) SET c.name='Chhomrong',            c.coords=point({latitude:28.3850,longitude:83.8450}), c.population=1000;
MERGE (c:City:Location {id:'CT-NYP'}) SET c.name='Nayapul',              c.coords=point({latitude:28.2950,longitude:83.7150}), c.population=3000;
MERGE (c:City:Location {id:'CT-TAT'}) SET c.name='Tatopani (Myagdi)',    c.coords=point({latitude:28.4967,longitude:83.6483}), c.population=700;
MERGE (c:City:Location {id:'CT-GRS'}) SET c.name='Gorak Shep',           c.coords=point({latitude:27.9817,longitude:86.8292}), c.population=0, c.altitude_m=5164;
MERGE (c:City:Location {id:'CT-DNG2'}) SET c.name='Dingboche',           c.coords=point({latitude:27.8922,longitude:86.8308}), c.population=100, c.altitude_m=4410;
MERGE (c:City:Location {id:'CT-LOB'}) SET c.name='Lobuche',              c.coords=point({latitude:27.9486,longitude:86.8092}), c.population=50, c.altitude_m=4930;
MERGE (c:City:Location {id:'CT-TNG'}) SET c.name='Tengboche',            c.coords=point({latitude:27.8361,longitude:86.7639}), c.population=60, c.altitude_m=3867;
MERGE (c:City:Location {id:'CT-PHK'}) SET c.name='Phakding',             c.coords=point({latitude:27.7444,longitude:86.7131}), c.population=200, c.altitude_m=2610;
MERGE (c:City:Location {id:'CT-THO'}) SET c.name='Thorong Phedi',        c.coords=point({latitude:28.7808,longitude:83.9250}), c.population=0, c.altitude_m=4525;
MERGE (c:City:Location {id:'CT-PIS'}) SET c.name='Pisang',               c.coords=point({latitude:28.6292,longitude:84.1581}), c.population=300, c.altitude_m=3200;
MERGE (c:City:Location {id:'CT-LNG'}) SET c.name='Langtang Village',     c.coords=point({latitude:28.2100,longitude:85.5200}), c.population=100, c.altitude_m=3430;
MERGE (c:City:Location {id:'CT-KYG'}) SET c.name='Kyanjin Gompa Village', c.coords=point({latitude:28.2103,longitude:85.5711}), c.population=50, c.altitude_m=3870;

MATCH (d:District {id:'D-KAS'}) MATCH (c:City) WHERE c.id IN ['CT-GHN','CT-CHM','CT-NYP'] MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-MYG'}) MATCH (c:City {id:'CT-TAT'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-SOL'}) MATCH (c:City) WHERE c.id IN ['CT-GRS','CT-DNG2','CT-LOB','CT-TNG','CT-PHK'] MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-MNG'}) MATCH (c:City) WHERE c.id IN ['CT-THO','CT-PIS'] MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-RAS'}) MATCH (c:City) WHERE c.id IN ['CT-LNG','CT-KYG'] MERGE (c)-[:PART_OF]->(d);


// ==================== LAND BORDER CROSSINGS ====================
MERGE (lb:LandBorder:Location {id:'LB-SUN'})
SET lb.name='Sunauli / Belahiya',
    lb.neighboring_country='India',
    lb.status='open',
    lb.visa_on_arrival=true,
    lb.operating_hours='06:00-22:00',
    lb.nearest_city='Bhairahawa',
    lb.coords=point({latitude:27.4833,longitude:83.4500});

MERGE (lb:LandBorder:Location {id:'LB-BRG'})
SET lb.name='Birgunj / Raxaul',
    lb.neighboring_country='India',
    lb.status='open',
    lb.visa_on_arrival=true,
    lb.operating_hours='06:00-22:00',
    lb.nearest_city='Birgunj',
    lb.coords=point({latitude:27.0000,longitude:84.8833});

MERGE (lb:LandBorder:Location {id:'LB-KKR'})
SET lb.name='Kakarbhitta / Panitanki',
    lb.neighboring_country='India',
    lb.status='open',
    lb.visa_on_arrival=true,
    lb.operating_hours='06:00-22:00',
    lb.nearest_city='Kakarbhitta',
    lb.coords=point({latitude:26.6581,longitude:88.0530});

MERGE (lb:LandBorder:Location {id:'LB-NPG'})
SET lb.name='Nepalgunj / Rupaidiha',
    lb.neighboring_country='India',
    lb.status='open',
    lb.visa_on_arrival=true,
    lb.operating_hours='06:00-22:00',
    lb.nearest_city='Nepalgunj',
    lb.coords=point({latitude:28.0500,longitude:81.6000});

MERGE (lb:LandBorder:Location {id:'LB-MHN'})
SET lb.name='Mahendranagar / Banbasa',
    lb.neighboring_country='India',
    lb.status='open',
    lb.visa_on_arrival=true,
    lb.operating_hours='06:00-22:00',
    lb.nearest_city='Mahendranagar',
    lb.coords=point({latitude:28.9700,longitude:80.1800});

MERGE (lb:LandBorder:Location {id:'LB-RSW'})
SET lb.name='Rasuwagadhi / Kerung (Gyirong)',
    lb.neighboring_country='China',
    lb.status='open',
    lb.visa_on_arrival=false,
    lb.operating_hours='10:00-16:00',
    lb.note='Chinese visa must be obtained in advance. Nepal visa available.',
    lb.nearest_city='Syabrubesi',
    lb.coords=point({latitude:28.2800,longitude:85.3500});

MERGE (lb:LandBorder:Location {id:'LB-KOD'})
SET lb.name='Kodari / Zhangmu',
    lb.neighboring_country='China',
    lb.status='closed',
    lb.visa_on_arrival=false,
    lb.note='Closed since 2015 earthquake. Status uncertain.',
    lb.coords=point({latitude:27.9333,longitude:85.9500});

// Wire borders to districts
MATCH (d:District {id:'D-RUP'}) MATCH (lb:LandBorder {id:'LB-SUN'}) MERGE (lb)-[:PART_OF]->(d);
MATCH (d:District {id:'D-PRS'}) MATCH (lb:LandBorder {id:'LB-BRG'}) MERGE (lb)-[:PART_OF]->(d);
MATCH (d:District {id:'D-JHP'}) MATCH (lb:LandBorder {id:'LB-KKR'}) MERGE (lb)-[:PART_OF]->(d);
MATCH (d:District {id:'D-BNK'}) MATCH (lb:LandBorder {id:'LB-NPG'}) MERGE (lb)-[:PART_OF]->(d);
MATCH (d:District {id:'D-KAN'}) MATCH (lb:LandBorder {id:'LB-MHN'}) MERGE (lb)-[:PART_OF]->(d);
MATCH (d:District {id:'D-RAS'}) MATCH (lb:LandBorder {id:'LB-RSW'}) MERGE (lb)-[:PART_OF]->(d);
MATCH (d:District {id:'D-SDP'}) MATCH (lb:LandBorder {id:'LB-KOD'}) MERGE (lb)-[:PART_OF]->(d);


// ==================== MAJOR PEAKS (8000m+) ====================
MERGE (p:Peak:POI:Location {id:'POI-EVR'})
SET p.name='Mount Everest (Sagarmatha / Chomolungma)',
    p.name_local='सगरमाथा',
    p.altitude_m=8849,
    p.category='Peak',
    p.first_ascent=1953,
    p.coords=point({latitude:27.9881,longitude:86.9250});

MERGE (p:Peak:POI:Location {id:'POI-KAN'})
SET p.name='Kanchenjunga',
    p.altitude_m=8586,
    p.category='Peak',
    p.first_ascent=1955,
    p.coords=point({latitude:27.7025,longitude:88.1475});

MERGE (p:Peak:POI:Location {id:'POI-LHO'})
SET p.name='Lhotse',
    p.altitude_m=8516,
    p.category='Peak',
    p.first_ascent=1956,
    p.coords=point({latitude:27.9617,longitude:86.9339});

MERGE (p:Peak:POI:Location {id:'POI-MAK'})
SET p.name='Makalu',
    p.altitude_m=8485,
    p.category='Peak',
    p.first_ascent=1955,
    p.coords=point({latitude:27.8897,longitude:87.0886});

MERGE (p:Peak:POI:Location {id:'POI-CHO'})
SET p.name='Cho Oyu',
    p.altitude_m=8188,
    p.category='Peak',
    p.first_ascent=1954,
    p.coords=point({latitude:28.0942,longitude:86.6608});

MERGE (p:Peak:POI:Location {id:'POI-DHG'})
SET p.name='Dhaulagiri I',
    p.altitude_m=8167,
    p.category='Peak',
    p.first_ascent=1960,
    p.coords=point({latitude:28.6967,longitude:83.4936});

MERGE (p:Peak:POI:Location {id:'POI-MNS'})
SET p.name='Manaslu',
    p.altitude_m=8163,
    p.category='Peak',
    p.first_ascent=1956,
    p.coords=point({latitude:28.5500,longitude:84.5597});

MERGE (p:Peak:POI:Location {id:'POI-ANN'})
SET p.name='Annapurna I',
    p.altitude_m=8091,
    p.category='Peak',
    p.first_ascent=1950,
    p.note='First 8000m peak ever climbed',
    p.coords=point({latitude:28.5961,longitude:83.8203});

// Wire 8000ers to districts/areas
MATCH (a:Area {id:'A-KHMB'}) MATCH (p:Peak) WHERE p.id IN ['POI-EVR','POI-LHO','POI-CHO'] MERGE (p)-[:PART_OF]->(a);
MATCH (d:District {id:'D-TAP'}) MATCH (p:Peak {id:'POI-KAN'}) MERGE (p)-[:PART_OF]->(d);
MATCH (d:District {id:'D-SNK'}) MATCH (p:Peak {id:'POI-MAK'}) MERGE (p)-[:PART_OF]->(d);
MATCH (d:District {id:'D-MYG'}) MATCH (p:Peak {id:'POI-DHG'}) MERGE (p)-[:PART_OF]->(d);
MATCH (a:Area {id:'A-MANA'}) MATCH (p:Peak {id:'POI-MNS'}) MERGE (p)-[:PART_OF]->(a);
MATCH (a:Area {id:'A-ANAP'}) MATCH (p:Peak {id:'POI-ANN'}) MERGE (p)-[:PART_OF]->(a);


// ==================== NMA TREKKING PEAKS ====================
MERGE (p:Peak:POI:Location {id:'POI-ISP'})
SET p.name='Island Peak (Imja Tse)',
    p.altitude_m=6189, p.category='TrekkingPeak', p.nma_fee_usd=250,
    p.coords=point({latitude:27.9358,longitude:86.9261});

MERGE (p:Peak:POI:Location {id:'POI-MER'})
SET p.name='Mera Peak',
    p.altitude_m=6476, p.category='TrekkingPeak', p.nma_fee_usd=350,
    p.coords=point({latitude:27.7083,longitude:86.8647});

MERGE (p:Peak:POI:Location {id:'POI-LBE'})
SET p.name='Lobuche East',
    p.altitude_m=6119, p.category='TrekkingPeak', p.nma_fee_usd=250,
    p.coords=point({latitude:27.9511,longitude:86.7911});

MERGE (p:Peak:POI:Location {id:'POI-PSP'})
SET p.name='Pisang Peak',
    p.altitude_m=6091, p.category='TrekkingPeak', p.nma_fee_usd=250,
    p.coords=point({latitude:28.6500,longitude:84.1500});

MERGE (p:Peak:POI:Location {id:'POI-CHL'})
SET p.name='Chulu West',
    p.altitude_m=6419, p.category='TrekkingPeak', p.nma_fee_usd=350,
    p.coords=point({latitude:28.7167,longitude:84.0000});

MERGE (p:Peak:POI:Location {id:'POI-YLP'})
SET p.name='Yala Peak',
    p.altitude_m=5520, p.category='TrekkingPeak', p.nma_fee_usd=250,
    p.coords=point({latitude:28.2250,longitude:85.6083});

MERGE (p:Peak:POI:Location {id:'POI-TNT'})
SET p.name='Tent Peak (Tharpu Chuli)',
    p.altitude_m=5663, p.category='TrekkingPeak', p.nma_fee_usd=250,
    p.coords=point({latitude:28.5389,longitude:83.8581});

MERGE (p:Peak:POI:Location {id:'POI-AMA'})
SET p.name='Ama Dablam',
    p.altitude_m=6812, p.category='Expedition', p.nma_fee_usd=500,
    p.note='Iconic pyramid peak of the Khumbu',
    p.coords=point({latitude:27.8614,longitude:86.8614});

// Wire trekking peaks to areas
MATCH (a:Area {id:'A-KHMB'}) MATCH (p:Peak) WHERE p.id IN ['POI-ISP','POI-MER','POI-LBE','POI-AMA'] MERGE (p)-[:PART_OF]->(a);
MATCH (a:Area {id:'A-ANAP'}) MATCH (p:Peak) WHERE p.id IN ['POI-PSP','POI-CHL','POI-TNT'] MERGE (p)-[:PART_OF]->(a);
MATCH (a:Area {id:'A-LANG'}) MATCH (p:Peak {id:'POI-YLP'}) MERGE (p)-[:PART_OF]->(a);


// ==================== NATIONAL PARKS & CONSERVATION AREAS ====================
// Existing: POI-CNP (Chitwan), POI-BNP (Bardiya), POI-KHPN (Khaptad)

// National Parks
MERGE (p:POI:Location {id:'POI-SNJ'})
SET p.name='Shivapuri Nagarjun National Park',
    p.category='NationalPark',
    p.area_sqkm=159,
    p.coords=point({latitude:27.7833,longitude:85.3833});

MERGE (p:POI:Location {id:'POI-MBN'})
SET p.name='Makalu Barun National Park',
    p.category='NationalPark',
    p.area_sqkm=1500,
    p.coords=point({latitude:27.8500,longitude:87.1000});

MERGE (p:POI:Location {id:'POI-PNP'})
SET p.name='Parsa National Park',
    p.category='NationalPark',
    p.area_sqkm=627,
    p.coords=point({latitude:27.1833,longitude:84.9500});

MERGE (p:POI:Location {id:'POI-SNP'})
SET p.name='Sagarmatha National Park',
    p.category='NationalPark',
    p.unesco=true,
    p.area_sqkm=1148,
    p.coords=point({latitude:27.9600,longitude:86.8300});

MERGE (p:POI:Location {id:'POI-LNP'})
SET p.name='Langtang National Park',
    p.category='NationalPark',
    p.area_sqkm=1710,
    p.coords=point({latitude:28.2167,longitude:85.5000});

MERGE (p:POI:Location {id:'POI-RNP'})
SET p.name='Rara National Park',
    p.category='NationalPark',
    p.area_sqkm=106,
    p.coords=point({latitude:29.5333,longitude:82.0833});

MERGE (p:POI:Location {id:'POI-SHE'})
SET p.name='Shey Phoksundo National Park',
    p.category='NationalPark',
    p.area_sqkm=3555,
    p.coords=point({latitude:29.2000,longitude:82.9333});

MERGE (p:POI:Location {id:'POI-BSN'})
SET p.name='Banke National Park',
    p.category='NationalPark',
    p.area_sqkm=550,
    p.coords=point({latitude:28.1167,longitude:81.4000});

MERGE (p:POI:Location {id:'POI-SKS'})
SET p.name='Shuklaphanta National Park',
    p.category='NationalPark',
    p.area_sqkm=305,
    p.coords=point({latitude:28.8333,longitude:80.2000});

// Conservation Areas
MERGE (p:POI:Location {id:'POI-ACA'})
SET p.name='Annapurna Conservation Area',
    p.category='ConservationArea',
    p.area_sqkm=7629,
    p.note='Largest conservation area in Nepal',
    p.coords=point({latitude:28.5667,longitude:83.8833});

MERGE (p:POI:Location {id:'POI-MCA'})
SET p.name='Manaslu Conservation Area',
    p.category='ConservationArea',
    p.area_sqkm=1663,
    p.coords=point({latitude:28.5500,longitude:84.6000});

MERGE (p:POI:Location {id:'POI-KCA'})
SET p.name='Kanchenjunga Conservation Area',
    p.category='ConservationArea',
    p.area_sqkm=2035,
    p.coords=point({latitude:27.7000,longitude:87.9333});

MERGE (p:POI:Location {id:'POI-GCA'})
SET p.name='Gaurishankar Conservation Area',
    p.category='ConservationArea',
    p.area_sqkm=2179,
    p.coords=point({latitude:27.9500,longitude:86.3000});

MERGE (p:POI:Location {id:'POI-ANC'})
SET p.name='Api Nampa Conservation Area',
    p.category='ConservationArea',
    p.area_sqkm=1903,
    p.coords=point({latitude:29.9500,longitude:80.9167});

// Wildlife Reserves
MERGE (p:POI:Location {id:'POI-KTW'})
SET p.name='Koshi Tappu Wildlife Reserve',
    p.category='WildlifeReserve',
    p.area_sqkm=175,
    p.note='Important bird area, wild water buffalo habitat',
    p.coords=point({latitude:26.6333,longitude:86.9667});

MERGE (p:POI:Location {id:'POI-PWR'})
SET p.name='Parsa Wildlife Reserve',
    p.category='WildlifeReserve',
    p.area_sqkm=627,
    p.coords=point({latitude:27.1667,longitude:84.9500});

// Wire parks to geography
MATCH (d:District {id:'D-KTM'}) MATCH (p:POI {id:'POI-SNJ'}) MERGE (p)-[:PART_OF]->(d);
MATCH (d:District {id:'D-SNK'}) MATCH (p:POI {id:'POI-MBN'}) MERGE (p)-[:PART_OF]->(d);
MATCH (d:District {id:'D-PRS'}) MATCH (p:POI {id:'POI-PNP'}) MERGE (p)-[:PART_OF]->(d);
MATCH (d:District {id:'D-SOL'}) MATCH (p:POI {id:'POI-SNP'}) MERGE (p)-[:PART_OF]->(d);
MATCH (d:District {id:'D-RAS'}) MATCH (p:POI {id:'POI-LNP'}) MERGE (p)-[:PART_OF]->(d);
MATCH (d:District {id:'D-MUG'}) MATCH (p:POI {id:'POI-RNP'}) MERGE (p)-[:PART_OF]->(d);
MATCH (d:District {id:'D-DOL'}) MATCH (p:POI {id:'POI-SHE'}) MERGE (p)-[:PART_OF]->(d);
MATCH (d:District {id:'D-BNK'}) MATCH (p:POI {id:'POI-BSN'}) MERGE (p)-[:PART_OF]->(d);
MATCH (d:District {id:'D-KAN'}) MATCH (p:POI {id:'POI-SKS'}) MERGE (p)-[:PART_OF]->(d);
MATCH (d:District {id:'D-KAS'}) MATCH (p:POI {id:'POI-ACA'}) MERGE (p)-[:PART_OF]->(d);
MATCH (d:District {id:'D-GOR'}) MATCH (p:POI {id:'POI-MCA'}) MERGE (p)-[:PART_OF]->(d);
MATCH (d:District {id:'D-TAP'}) MATCH (p:POI {id:'POI-KCA'}) MERGE (p)-[:PART_OF]->(d);
MATCH (d:District {id:'D-DLK'}) MATCH (p:POI {id:'POI-GCA'}) MERGE (p)-[:PART_OF]->(d);
MATCH (d:District {id:'D-DAR'}) MATCH (p:POI {id:'POI-ANC'}) MERGE (p)-[:PART_OF]->(d);
MATCH (d:District {id:'D-SUN'}) MATCH (p:POI {id:'POI-KTW'}) MERGE (p)-[:PART_OF]->(d);
MATCH (d:District {id:'D-PRS'}) MATCH (p:POI {id:'POI-PWR'}) MERGE (p)-[:PART_OF]->(d);


// ==================== UNESCO SITE (Missing) ====================
MERGE (p:POI:Location {id:'POI-CHN'})
SET p.name='Changu Narayan Temple',
    p.category='Temple',
    p.unesco=true,
    p.note='Oldest Hindu temple in the Kathmandu Valley (4th century)',
    p.coords=point({latitude:27.7100,longitude:85.4280});

MATCH (d:District {id:'D-BKT'}) MATCH (p:POI {id:'POI-CHN'}) MERGE (p)-[:PART_OF]->(d);


// ==================== MAJOR LAKES ====================
// Existing: POI-PHEW (Phewa), POI-GOKY (Gokyo), POI-RARA, POI-GLAK (Gosaikunda)

MERGE (p:POI:Location {id:'POI-TLC'})
SET p.name='Tilicho Lake',
    p.category='Lake',
    p.altitude_m=4919,
    p.note='One of the highest lakes in the world',
    p.coords=point({latitude:28.6833,longitude:83.8500});

MERGE (p:POI:Location {id:'POI-BEG'})
SET p.name='Begnas Lake',
    p.category='Lake',
    p.altitude_m=650,
    p.coords=point({latitude:28.1750,longitude:84.0917});

MERGE (p:POI:Location {id:'POI-RPA'})
SET p.name='Rupa Lake',
    p.category='Lake',
    p.altitude_m=600,
    p.coords=point({latitude:28.1667,longitude:84.1167});

MERGE (p:POI:Location {id:'POI-SPH'})
SET p.name='Shey Phoksundo Lake',
    p.category='Lake',
    p.altitude_m=3611,
    p.note='Deepest lake in Nepal, stunning turquoise color',
    p.coords=point({latitude:29.1972,longitude:82.9431});

MATCH (a:Area {id:'A-ANAP'}) MATCH (p:POI {id:'POI-TLC'}) MERGE (p)-[:PART_OF]->(a);
MATCH (d:District {id:'D-KAS'}) MATCH (p:POI) WHERE p.id IN ['POI-BEG','POI-RPA'] MERGE (p)-[:PART_OF]->(d);
MATCH (d:District {id:'D-DOL'}) MATCH (p:POI {id:'POI-SPH'}) MERGE (p)-[:PART_OF]->(d);


// ==================== MOUNTAIN PASSES ====================
// Existing: POI-THOR (Thorong La)

MERGE (p:Pass:POI:Location {id:'POI-CHOL'})
SET p.name='Cho La Pass',
    p.category='Pass',
    p.altitude_m=5420,
    p.note='Connects Gokyo and EBC routes (Three Passes Trek)',
    p.seasonal_closure='Dec-Feb (snow)',
    p.coords=point({latitude:27.9539,longitude:86.7347});

MERGE (p:Pass:POI:Location {id:'POI-RENJ'})
SET p.name='Renjo La Pass',
    p.category='Pass',
    p.altitude_m=5360,
    p.note='Western approach to Gokyo (Three Passes Trek)',
    p.seasonal_closure='Dec-Feb (snow)',
    p.coords=point({latitude:27.9667,longitude:86.6333});

MERGE (p:Pass:POI:Location {id:'POI-KGL'})
SET p.name='Kongma La Pass',
    p.category='Pass',
    p.altitude_m=5535,
    p.note='Highest of the Three Passes (Khumbu)',
    p.seasonal_closure='Dec-Feb (snow)',
    p.coords=point({latitude:27.9250,longitude:86.8500});

MERGE (p:Pass:POI:Location {id:'POI-LRB'})
SET p.name='Laurebina La Pass',
    p.category='Pass',
    p.altitude_m=4610,
    p.note='Connects Langtang and Helambu via Gosaikunda',
    p.seasonal_closure='Dec-Feb (heavy snow)',
    p.coords=point({latitude:28.0667,longitude:85.4000});

MERGE (p:Pass:POI:Location {id:'POI-FRP'})
SET p.name='French Pass (Dhampus Pass)',
    p.category='Pass',
    p.altitude_m=5360,
    p.note='Dolpo circuit route',
    p.seasonal_closure='Nov-Apr (snow)',
    p.coords=point({latitude:29.1500,longitude:82.9167});

MERGE (p:Pass:POI:Location {id:'POI-LAR'})
SET p.name='Larkya La Pass',
    p.category='Pass',
    p.altitude_m=5160,
    p.note='Key pass on Manaslu Circuit',
    p.seasonal_closure='Dec-Feb (snow)',
    p.coords=point({latitude:28.6500,longitude:84.6000});

// Wire passes to areas
MATCH (a:Area {id:'A-KHMB'}) MATCH (p:Pass) WHERE p.id IN ['POI-CHOL','POI-RENJ','POI-KGL'] MERGE (p)-[:PART_OF]->(a);
MATCH (a:Area {id:'A-LANG'}) MATCH (p:Pass {id:'POI-LRB'}) MERGE (p)-[:PART_OF]->(a);
MATCH (a:Area {id:'A-DOLP'}) MATCH (p:Pass {id:'POI-FRP'}) MERGE (p)-[:PART_OF]->(a);
MATCH (a:Area {id:'A-MANA'}) MATCH (p:Pass {id:'POI-LAR'}) MERGE (p)-[:PART_OF]->(a);


// ==================== STOL & DOMESTIC AIRPORTS ====================
// Existing: AIR-TIA, AIR-GBA, AIR-PIA, AIR-LUA, AIR-JOM

MERGE (a:POI:Airport:Location {id:'AIR-SMK'})
SET a.name='Simikot Airport',
    a.iata='IMK', a.type='Domestic', a.weather_dependent=true,
    a.altitude_m=2910,
    a.coords=point({latitude:29.9681,longitude:81.8186});

MERGE (a:POI:Airport:Location {id:'AIR-DLP'})
SET a.name='Juphal Airport (Dolpa)',
    a.iata='DOP', a.type='Domestic', a.weather_dependent=true,
    a.altitude_m=2475,
    a.coords=point({latitude:28.9853,longitude:82.8192});

MERGE (a:POI:Airport:Location {id:'AIR-BJR'})
SET a.name='Bajura Airport',
    a.iata='BJU', a.type='Domestic', a.weather_dependent=true,
    a.altitude_m=1311,
    a.coords=point({latitude:29.5036,longitude:81.6694});

MERGE (a:POI:Airport:Location {id:'AIR-BDP'})
SET a.name='Bharatpur Airport',
    a.iata='BHR', a.type='Domestic',
    a.coords=point({latitude:27.6781,longitude:84.4294});

MERGE (a:POI:Airport:Location {id:'AIR-TML'})
SET a.name='Tumlingtar Airport',
    a.iata='TMI', a.type='Domestic', a.weather_dependent=true,
    a.altitude_m=303,
    a.coords=point({latitude:27.3150,longitude:87.1933});

MERGE (a:POI:Airport:Location {id:'AIR-TPJ'})
SET a.name='Suketar Airport (Taplejung)',
    a.iata='TPJ', a.type='Domestic', a.weather_dependent=true,
    a.altitude_m=2420,
    a.coords=point({latitude:27.3539,longitude:87.6944});

MERGE (a:POI:Airport:Location {id:'AIR-BRT'})
SET a.name='Biratnagar Airport',
    a.iata='BIR', a.type='Domestic',
    a.coords=point({latitude:26.4814,longitude:87.2640});

MERGE (a:POI:Airport:Location {id:'AIR-NPJ'})
SET a.name='Nepalgunj Airport',
    a.iata='KEP', a.type='Domestic',
    a.note='Gateway to Karnali region',
    a.coords=point({latitude:28.1036,longitude:81.6670});

MERGE (a:POI:Airport:Location {id:'AIR-DHG'})
SET a.name='Dhangadhi Airport',
    a.iata='DHI', a.type='Domestic',
    a.coords=point({latitude:28.7533,longitude:80.5819});

MERGE (a:POI:Airport:Location {id:'AIR-JNK'})
SET a.name='Janakpur Airport',
    a.iata='JKR', a.type='Domestic',
    a.coords=point({latitude:26.7088,longitude:85.9222});

MERGE (a:POI:Airport:Location {id:'AIR-PPL'})
SET a.name='Phaplu Airport',
    a.iata='PPL', a.type='Domestic', a.weather_dependent=true,
    a.altitude_m=2413,
    a.coords=point({latitude:27.5172,longitude:86.5847});

MERGE (a:POI:Airport:Location {id:'AIR-RMP'})
SET a.name='Ramechhap Airport (Manthali)',
    a.iata='RHP', a.type='Domestic',
    a.note='Alternative to Lukla flights from KTM (shorter, more reliable)',
    a.coords=point({latitude:27.3939,longitude:86.0614});

// Wire airports to geography
MATCH (d:District {id:'D-HML'}) MATCH (a:Airport {id:'AIR-SMK'}) MERGE (a)-[:PART_OF]->(d);
MATCH (d:District {id:'D-DOL'}) MATCH (a:Airport {id:'AIR-DLP'}) MERGE (a)-[:PART_OF]->(d);
MATCH (d:District {id:'D-BJR'}) MATCH (a:Airport {id:'AIR-BJR'}) MERGE (a)-[:PART_OF]->(d);
MATCH (d:District {id:'D-CHT'}) MATCH (a:Airport {id:'AIR-BDP'}) MERGE (a)-[:PART_OF]->(d);
MATCH (d:District {id:'D-SNK'}) MATCH (a:Airport {id:'AIR-TML'}) MERGE (a)-[:PART_OF]->(d);
MATCH (d:District {id:'D-TAP'}) MATCH (a:Airport {id:'AIR-TPJ'}) MERGE (a)-[:PART_OF]->(d);
MATCH (d:District {id:'D-MOR'}) MATCH (a:Airport {id:'AIR-BRT'}) MERGE (a)-[:PART_OF]->(d);
MATCH (d:District {id:'D-BNK'}) MATCH (a:Airport {id:'AIR-NPJ'}) MERGE (a)-[:PART_OF]->(d);
MATCH (d:District {id:'D-KAL'}) MATCH (a:Airport {id:'AIR-DHG'}) MERGE (a)-[:PART_OF]->(d);
MATCH (d:District {id:'D-DHA'}) MATCH (a:Airport {id:'AIR-JNK'}) MERGE (a)-[:PART_OF]->(d);
MATCH (d:District {id:'D-SOL'}) MATCH (a:Airport {id:'AIR-PPL'}) MERGE (a)-[:PART_OF]->(d);
MATCH (d:District {id:'D-RAM'}) MATCH (a:Airport {id:'AIR-RMP'}) MERGE (a)-[:PART_OF]->(d);


// ==================== TREK TRAIL SEGMENTS ====================

// ---- EBC Route ----
MERGE (t:Trail:Location {id:'TRL-EBC-01'}) SET t.name='Lukla → Phakding',       t.route='EBC', t.segment=1, t.distance_km=8,  t.elevation_gain_m=190,  t.elevation_loss_m=400, t.walking_hours=3, t.start_alt_m=2860, t.end_alt_m=2610, t.coords=point({latitude:27.7156,longitude:86.7214});
MERGE (t:Trail:Location {id:'TRL-EBC-02'}) SET t.name='Phakding → Namche',      t.route='EBC', t.segment=2, t.distance_km=11, t.elevation_gain_m=800,  t.walking_hours=6, t.start_alt_m=2610, t.end_alt_m=3440, t.coords=point({latitude:27.7748,longitude:86.6925});
MERGE (t:Trail:Location {id:'TRL-EBC-03'}) SET t.name='Namche → Tengboche',     t.route='EBC', t.segment=3, t.distance_km=10, t.elevation_gain_m=580,  t.elevation_loss_m=150, t.walking_hours=5, t.start_alt_m=3440, t.end_alt_m=3867, t.coords=point({latitude:27.8207,longitude:86.7380});
MERGE (t:Trail:Location {id:'TRL-EBC-04'}) SET t.name='Tengboche → Dingboche',  t.route='EBC', t.segment=4, t.distance_km=12, t.elevation_gain_m=700,  t.elevation_loss_m=160, t.walking_hours=6, t.start_alt_m=3867, t.end_alt_m=4410, t.coords=point({latitude:27.8641,longitude:86.7973});
MERGE (t:Trail:Location {id:'TRL-EBC-05'}) SET t.name='Dingboche → Lobuche',    t.route='EBC', t.segment=5, t.distance_km=9,  t.elevation_gain_m=520,  t.walking_hours=5, t.start_alt_m=4410, t.end_alt_m=4930, t.coords=point({latitude:27.9204,longitude:86.8200});
MERGE (t:Trail:Location {id:'TRL-EBC-06'}) SET t.name='Lobuche → Gorak Shep',   t.route='EBC', t.segment=6, t.distance_km=6,  t.elevation_gain_m=234,  t.walking_hours=3, t.start_alt_m=4930, t.end_alt_m=5164, t.coords=point({latitude:27.9652,longitude:86.8146});
MERGE (t:Trail:Location {id:'TRL-EBC-07'}) SET t.name='Gorak Shep → EBC',       t.route='EBC', t.segment=7, t.distance_km=5,  t.elevation_gain_m=200,  t.walking_hours=3, t.start_alt_m=5164, t.end_alt_m=5364, t.coords=point({latitude:27.9921,longitude:86.8410});

// EBC trail connections
MERGE (t1:Trail {id:'TRL-EBC-01'}) MERGE (t2:Trail {id:'TRL-EBC-02'}) MERGE (t1)-[:CONNECTS {direction:'forward'}]->(t2);
MERGE (t2:Trail {id:'TRL-EBC-02'}) MERGE (t3:Trail {id:'TRL-EBC-03'}) MERGE (t2)-[:CONNECTS {direction:'forward'}]->(t3);
MERGE (t3:Trail {id:'TRL-EBC-03'}) MERGE (t4:Trail {id:'TRL-EBC-04'}) MERGE (t3)-[:CONNECTS {direction:'forward'}]->(t4);
MERGE (t4:Trail {id:'TRL-EBC-04'}) MERGE (t5:Trail {id:'TRL-EBC-05'}) MERGE (t4)-[:CONNECTS {direction:'forward'}]->(t5);
MERGE (t5:Trail {id:'TRL-EBC-05'}) MERGE (t6:Trail {id:'TRL-EBC-06'}) MERGE (t5)-[:CONNECTS {direction:'forward'}]->(t6);
MERGE (t6:Trail {id:'TRL-EBC-06'}) MERGE (t7:Trail {id:'TRL-EBC-07'}) MERGE (t6)-[:CONNECTS {direction:'forward'}]->(t7);

// Wire EBC trails to area
MATCH (a:Area {id:'A-KHMB'})
MATCH (t:Trail) WHERE t.route = 'EBC'
MERGE (t)-[:PART_OF]->(a);

// ---- ABC Route ----
MERGE (t:Trail:Location {id:'TRL-ABC-01'}) SET t.name='Nayapul → Ghandruk',      t.route='ABC', t.segment=1, t.distance_km=12, t.elevation_gain_m=1200, t.walking_hours=5, t.start_alt_m=1070, t.end_alt_m=1940, t.coords=point({latitude:28.3341,longitude:83.7604});
MERGE (t:Trail:Location {id:'TRL-ABC-02'}) SET t.name='Ghandruk → Chhomrong',    t.route='ABC', t.segment=2, t.distance_km=7,  t.elevation_gain_m=600,  t.elevation_loss_m=400, t.walking_hours=5, t.start_alt_m=1940, t.end_alt_m=2170, t.coords=point({latitude:28.3792,longitude:83.8254});
MERGE (t:Trail:Location {id:'TRL-ABC-03'}) SET t.name='Chhomrong → Bamboo',      t.route='ABC', t.segment=3, t.distance_km=8,  t.elevation_gain_m=300,  t.elevation_loss_m=800, t.walking_hours=5, t.start_alt_m=2170, t.end_alt_m=2310, t.coords=point({latitude:28.4071,longitude:83.8353});
MERGE (t:Trail:Location {id:'TRL-ABC-04'}) SET t.name='Bamboo → Deurali',        t.route='ABC', t.segment=4, t.distance_km=6,  t.elevation_gain_m=850,  t.walking_hours=4, t.start_alt_m=2310, t.end_alt_m=3230, t.coords=point({latitude:28.4453,longitude:83.8458});
MERGE (t:Trail:Location {id:'TRL-ABC-05'}) SET t.name='Deurali → MBC',           t.route='ABC', t.segment=5, t.distance_km=4,  t.elevation_gain_m=470,  t.walking_hours=3, t.start_alt_m=3230, t.end_alt_m=3700, t.coords=point({latitude:28.4852,longitude:83.8585});
MERGE (t:Trail:Location {id:'TRL-ABC-06'}) SET t.name='MBC → ABC',               t.route='ABC', t.segment=6, t.distance_km=3,  t.elevation_gain_m=430,  t.walking_hours=2, t.start_alt_m=3700, t.end_alt_m=4130, t.coords=point({latitude:28.5307,longitude:83.8776});

// ABC trail connections
MERGE (t1:Trail {id:'TRL-ABC-01'}) MERGE (t2:Trail {id:'TRL-ABC-02'}) MERGE (t1)-[:CONNECTS {direction:'forward'}]->(t2);
MERGE (t2:Trail {id:'TRL-ABC-02'}) MERGE (t3:Trail {id:'TRL-ABC-03'}) MERGE (t2)-[:CONNECTS {direction:'forward'}]->(t3);
MERGE (t3:Trail {id:'TRL-ABC-03'}) MERGE (t4:Trail {id:'TRL-ABC-04'}) MERGE (t3)-[:CONNECTS {direction:'forward'}]->(t4);
MERGE (t4:Trail {id:'TRL-ABC-04'}) MERGE (t5:Trail {id:'TRL-ABC-05'}) MERGE (t4)-[:CONNECTS {direction:'forward'}]->(t5);
MERGE (t5:Trail {id:'TRL-ABC-05'}) MERGE (t6:Trail {id:'TRL-ABC-06'}) MERGE (t5)-[:CONNECTS {direction:'forward'}]->(t6);

MATCH (a:Area {id:'A-ANAP'})
MATCH (t:Trail) WHERE t.route = 'ABC'
MERGE (t)-[:PART_OF]->(a);

// ---- Annapurna Circuit Route ----
MERGE (t:Trail:Location {id:'TRL-ANC-01'}) SET t.name='Besisahar → Chame',          t.route='ANC', t.segment=1, t.distance_km=52, t.elevation_gain_m=1900, t.walking_hours=3, t.start_alt_m=760,  t.end_alt_m=2670, t.note='Usually 3 days', t.coords=point({latitude:28.3946,longitude:84.3100});
MERGE (t:Trail:Location {id:'TRL-ANC-02'}) SET t.name='Chame → Pisang',             t.route='ANC', t.segment=2, t.distance_km=16, t.elevation_gain_m=530,  t.walking_hours=5, t.start_alt_m=2670, t.end_alt_m=3200, t.coords=point({latitude:28.5916,longitude:84.1981});
MERGE (t:Trail:Location {id:'TRL-ANC-03'}) SET t.name='Pisang → Manang',            t.route='ANC', t.segment=3, t.distance_km=19, t.elevation_gain_m=340,  t.walking_hours=6, t.start_alt_m=3200, t.end_alt_m=3540, t.coords=point({latitude:28.6475,longitude:84.0894});
MERGE (t:Trail:Location {id:'TRL-ANC-04'}) SET t.name='Manang → Thorong Phedi',     t.route='ANC', t.segment=4, t.distance_km=14, t.elevation_gain_m=985,  t.walking_hours=5, t.start_alt_m=3540, t.end_alt_m=4525, t.coords=point({latitude:28.7233,longitude:83.9607});
MERGE (t:Trail:Location {id:'TRL-ANC-05'}) SET t.name='Thorong Phedi → Muktinath',  t.route='ANC', t.segment=5, t.distance_km=14, t.elevation_gain_m=891,  t.elevation_loss_m=1600, t.walking_hours=8, t.start_alt_m=4525, t.end_alt_m=3710, t.note='Crosses Thorong La (5416m)', t.coords=point({latitude:28.7975,longitude:83.9307});
MERGE (t:Trail:Location {id:'TRL-ANC-06'}) SET t.name='Muktinath → Jomsom',         t.route='ANC', t.segment=6, t.distance_km=21, t.elevation_gain_m=0,    t.elevation_loss_m=940, t.walking_hours=6, t.start_alt_m=3710, t.end_alt_m=2720, t.coords=point({latitude:28.7987,longitude:83.7969});

// ANC trail connections
MERGE (t1:Trail {id:'TRL-ANC-01'}) MERGE (t2:Trail {id:'TRL-ANC-02'}) MERGE (t1)-[:CONNECTS {direction:'forward'}]->(t2);
MERGE (t2:Trail {id:'TRL-ANC-02'}) MERGE (t3:Trail {id:'TRL-ANC-03'}) MERGE (t2)-[:CONNECTS {direction:'forward'}]->(t3);
MERGE (t3:Trail {id:'TRL-ANC-03'}) MERGE (t4:Trail {id:'TRL-ANC-04'}) MERGE (t3)-[:CONNECTS {direction:'forward'}]->(t4);
MERGE (t4:Trail {id:'TRL-ANC-04'}) MERGE (t5:Trail {id:'TRL-ANC-05'}) MERGE (t4)-[:CONNECTS {direction:'forward'}]->(t5);
MERGE (t5:Trail {id:'TRL-ANC-05'}) MERGE (t6:Trail {id:'TRL-ANC-06'}) MERGE (t5)-[:CONNECTS {direction:'forward'}]->(t6);

MATCH (a:Area {id:'A-ANAP'})
MATCH (t:Trail) WHERE t.route = 'ANC'
MERGE (t)-[:PART_OF]->(a);

// ---- Langtang Route ----
MERGE (t:Trail:Location {id:'TRL-LNG-01'}) SET t.name='Syabrubesi → Lama Hotel',     t.route='LNG', t.segment=1, t.distance_km=14, t.elevation_gain_m=900,  t.walking_hours=6, t.start_alt_m=1460, t.end_alt_m=2480, t.coords=point({latitude:28.1868,longitude:85.3682});
MERGE (t:Trail:Location {id:'TRL-LNG-02'}) SET t.name='Lama Hotel → Langtang Village', t.route='LNG', t.segment=2, t.distance_km=13, t.elevation_gain_m=950,  t.walking_hours=6, t.start_alt_m=2480, t.end_alt_m=3430, t.coords=point({latitude:28.1984,longitude:85.4441});
MERGE (t:Trail:Location {id:'TRL-LNG-03'}) SET t.name='Langtang Village → Kyanjin Gompa', t.route='LNG', t.segment=3, t.distance_km=7, t.elevation_gain_m=440, t.walking_hours=3, t.start_alt_m=3430, t.end_alt_m=3870, t.coords=point({latitude:28.2052,longitude:85.5456});

MERGE (t1:Trail {id:'TRL-LNG-01'}) MERGE (t2:Trail {id:'TRL-LNG-02'}) MERGE (t1)-[:CONNECTS {direction:'forward'}]->(t2);
MERGE (t2:Trail {id:'TRL-LNG-02'}) MERGE (t3:Trail {id:'TRL-LNG-03'}) MERGE (t2)-[:CONNECTS {direction:'forward'}]->(t3);

MATCH (a:Area {id:'A-LANG'})
MATCH (t:Trail) WHERE t.route = 'LNG'
MERGE (t)-[:PART_OF]->(a);


// ==================== ADDITIONAL AREAS ====================
MERGE (a:Area:Location {id:'A-TPLP'})
SET a.name='Terai Plains',
    a.tags=['lowland','wildlife','subtropical'],
    a.coords=point({latitude:27.0,longitude:84.5});

MERGE (a:Area:Location {id:'A-HMBU'})
SET a.name='Helambu Region',
    a.tags=['trekking','tamang-culture','accessible'],
    a.coords=point({latitude:27.9,longitude:85.5});

MERGE (a:Area:Location {id:'A-LMNP'})
SET a.name='Lo Manthang (Upper Mustang Capital)',
    a.tags=['restricted','tibetan-culture','walled-city'],
    a.altitude_m=3840,
    a.coords=point({latitude:29.1796,longitude:83.9583});

MATCH (d:District {id:'D-SDP'}) MATCH (a:Area {id:'A-HMBU'}) MERGE (a)-[:PART_OF]->(d);
MATCH (d:District {id:'D-MST'}) MATCH (a:Area {id:'A-LMNP'}) MERGE (a)-[:PART_OF]->(d);
// Terai area spans multiple districts — attach to Chitwan as representative
MATCH (d:District {id:'D-CHT'}) MATCH (a:Area {id:'A-TPLP'}) MERGE (a)-[:PART_OF]->(d);


// ==================== ADDITIONAL POIs ====================
// Janakpur temple
MERGE (p:POI:Location {id:'POI-JNK'})
SET p.name='Janaki Mandir',
    p.category='Temple',
    p.note='Grand marble temple, important Hindu pilgrimage site',
    p.coords=point({latitude:26.7298,longitude:85.9268});

// Bandipur viewpoint
MERGE (p:POI:Location {id:'POI-BNDP'})
SET p.name='Bandipur Heritage Area',
    p.category='HeritageSite',
    p.note='Preserved Newari town, hilltop views of Himalaya',
    p.coords=point({latitude:27.9367,longitude:84.4100});

// Tansen palace
MERGE (p:POI:Location {id:'POI-TNSN'})
SET p.name='Tansen Durbar (Palpa)',
    p.category='HeritageSite',
    p.note='Hilltop Rana-era palace with panoramic views',
    p.coords=point({latitude:27.8694,longitude:83.5444});

// Ilam tea gardens
MERGE (p:POI:Location {id:'POI-ILMT'})
SET p.name='Ilam Tea Gardens',
    p.category='Plantation',
    p.note='Nepal\'s premier tea-growing region',
    p.coords=point({latitude:26.9150,longitude:87.9300});

// Koshi Barrage
MERGE (p:POI:Location {id:'POI-KBAR'})
SET p.name='Koshi Barrage',
    p.category='Infrastructure',
    p.note='Bird watching hotspot, migratory birds',
    p.coords=point({latitude:26.5333,longitude:86.9167});

// Wire additional POIs
MATCH (c:City {id:'CT-JNK'}) MATCH (p:POI {id:'POI-JNK'}) MERGE (p)-[:PART_OF]->(c);
MATCH (c:City {id:'CT-BDP'}) MATCH (p:POI {id:'POI-BNDP'}) MERGE (p)-[:PART_OF]->(c);
MATCH (c:City {id:'CT-TNS'}) MATCH (p:POI {id:'POI-TNSN'}) MERGE (p)-[:PART_OF]->(c);
MATCH (c:City {id:'CT-ILM'}) MATCH (p:POI {id:'POI-ILMT'}) MERGE (p)-[:PART_OF]->(c);
MATCH (d:District {id:'D-SUN'}) MATCH (p:POI {id:'POI-KBAR'}) MERGE (p)-[:PART_OF]->(d);


// ==================== SCHEMA UPDATES FOR NEW NODE TYPES ====================
CREATE CONSTRAINT landborder_id   IF NOT EXISTS FOR (n:LandBorder) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT peak_id         IF NOT EXISTS FOR (n:Peak)       REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT pass_id         IF NOT EXISTS FOR (n:Pass)       REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT trail_id        IF NOT EXISTS FOR (n:Trail)      REQUIRE n.id IS UNIQUE;


// ==================== SUMMARY ====================
MATCH (l:Location)
WITH count(l) AS total
MATCH (d:District)
WITH total, count(d) AS districts
MATCH (c:City)
WITH total, districts, count(c) AS cities
MATCH (p:POI)
WITH total, districts, cities, count(p) AS pois
MATCH (t:Trail)
WITH total, districts, cities, pois, count(t) AS trails
MATCH (lb:LandBorder)
WITH total, districts, cities, pois, trails, count(lb) AS borders
MATCH (pk:Peak)
RETURN
  "08_geography_complete loaded" AS status,
  total AS total_locations,
  districts AS total_districts,
  cities AS total_cities,
  pois AS total_pois,
  trails AS total_trail_segments,
  borders AS total_land_borders,
  count(pk) AS total_peaks;
