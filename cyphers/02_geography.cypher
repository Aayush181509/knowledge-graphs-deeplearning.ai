// =============================================================
// 02_geography.cypher — Nepal's geographic spine
// Country → Province → District → City → Area → POI
// All spatial nodes carry :Location (secondary label) + WGS-84 point.
// Idempotent (MERGE by id).
// =============================================================

// -------------------- COUNTRY --------------------
MERGE (np:Country:Location {id:'C-NP'})
SET np.name='Nepal',
    np.iso2='NP',
    np.iso3='NPL',
    np.capital='Kathmandu',
    np.coords=point({latitude:28.3949, longitude:84.1240}),
    np.population=30500000,
    np.currency='NPR';

// -------------------- PROVINCES (7) --------------------
MERGE (p1:Province:Location {id:'P-KOS'}) SET p1.name='Koshi',         p1.number=1, p1.capital='Biratnagar', p1.coords=point({latitude:26.8,longitude:87.3});
MERGE (p2:Province:Location {id:'P-MAD'}) SET p2.name='Madhesh',       p2.number=2, p2.capital='Janakpur',   p2.coords=point({latitude:26.7,longitude:85.9});
MERGE (p3:Province:Location {id:'P-BAG'}) SET p3.name='Bagmati',       p3.number=3, p3.capital='Hetauda',    p3.coords=point({latitude:27.8,longitude:85.4});
MERGE (p4:Province:Location {id:'P-GAN'}) SET p4.name='Gandaki',       p4.number=4, p4.capital='Pokhara',    p4.coords=point({latitude:28.2,longitude:83.9});
MERGE (p5:Province:Location {id:'P-LUM'}) SET p5.name='Lumbini',       p5.number=5, p5.capital='Deukhuri',   p5.coords=point({latitude:27.9,longitude:82.7});
MERGE (p6:Province:Location {id:'P-KAR'}) SET p6.name='Karnali',       p6.number=6, p6.capital='Birendranagar', p6.coords=point({latitude:29.0,longitude:82.0});
MERGE (p7:Province:Location {id:'P-SUD'}) SET p7.name='Sudurpashchim', p7.number=7, p7.capital='Godawari',   p7.coords=point({latitude:29.3,longitude:80.7});

MATCH (np:Country {id:'C-NP'})
MATCH (p:Province)
MERGE (p)-[:PART_OF]->(np);

// -------------------- KEY DISTRICTS --------------------
// Bagmati
MERGE (d:District:Location {id:'D-KTM'})    SET d.name='Kathmandu',       d.coords=point({latitude:27.7172,longitude:85.3240});
MERGE (d:District:Location {id:'D-LLP'})    SET d.name='Lalitpur',        d.coords=point({latitude:27.6588,longitude:85.3247});
MERGE (d:District:Location {id:'D-BKT'})    SET d.name='Bhaktapur',       d.coords=point({latitude:27.6710,longitude:85.4298});
MERGE (d:District:Location {id:'D-SDP'})    SET d.name='Sindhupalchok',   d.coords=point({latitude:27.9486,longitude:85.6844});
MERGE (d:District:Location {id:'D-RAS'})    SET d.name='Rasuwa',          d.coords=point({latitude:28.1167,longitude:85.2833});
MERGE (d:District:Location {id:'D-MKN'})    SET d.name='Makwanpur',       d.coords=point({latitude:27.4340,longitude:85.0326});
// Gandaki
MERGE (d:District:Location {id:'D-KAS'})    SET d.name='Kaski',           d.coords=point({latitude:28.2096,longitude:83.9856});
MERGE (d:District:Location {id:'D-MST'})    SET d.name='Mustang',         d.coords=point({latitude:29.1892,longitude:83.9316});
MERGE (d:District:Location {id:'D-MNG'})    SET d.name='Manang',          d.coords=point({latitude:28.6670,longitude:84.0167});
MERGE (d:District:Location {id:'D-GOR'})    SET d.name='Gorkha',          d.coords=point({latitude:28.0000,longitude:84.6333});
// Koshi
MERGE (d:District:Location {id:'D-SOL'})    SET d.name='Solukhumbu',      d.coords=point({latitude:27.7000,longitude:86.7167});
MERGE (d:District:Location {id:'D-TAP'})    SET d.name='Taplejung',       d.coords=point({latitude:27.3500,longitude:87.6667});
MERGE (d:District:Location {id:'D-SNK'})    SET d.name='Sankhuwasabha',   d.coords=point({latitude:27.6167,longitude:87.2833});
// Lumbini
MERGE (d:District:Location {id:'D-RUP'})    SET d.name='Rupandehi',       d.coords=point({latitude:27.6000,longitude:83.4667});
MERGE (d:District:Location {id:'D-CHT'})    SET d.name='Chitwan',         d.coords=point({latitude:27.5291,longitude:84.3542});
// Karnali
MERGE (d:District:Location {id:'D-MUG'})    SET d.name='Mugu',            d.coords=point({latitude:29.6667,longitude:82.3000});
MERGE (d:District:Location {id:'D-DOL'})    SET d.name='Dolpa',           d.coords=point({latitude:29.0000,longitude:82.9000});
// Sudurpashchim
MERGE (d:District:Location {id:'D-BAJ'})    SET d.name='Bajhang',         d.coords=point({latitude:29.5333,longitude:81.2000});
MERGE (d:District:Location {id:'D-BRD'})    SET d.name='Bardiya',         d.coords=point({latitude:28.3000,longitude:81.4333});

// District → Province links
MATCH (p:Province {id:'P-BAG'})
MATCH (d:District) WHERE d.id IN ['D-KTM','D-LLP','D-BKT','D-SDP','D-RAS','D-MKN']
MERGE (d)-[:PART_OF]->(p);

MATCH (p:Province {id:'P-GAN'})
MATCH (d:District) WHERE d.id IN ['D-KAS','D-MST','D-MNG','D-GOR']
MERGE (d)-[:PART_OF]->(p);

MATCH (p:Province {id:'P-KOS'})
MATCH (d:District) WHERE d.id IN ['D-SOL','D-TAP','D-SNK']
MERGE (d)-[:PART_OF]->(p);

MATCH (p:Province {id:'P-LUM'})
MATCH (d:District) WHERE d.id IN ['D-RUP','D-CHT']
MERGE (d)-[:PART_OF]->(p);

MATCH (p:Province {id:'P-KAR'})
MATCH (d:District) WHERE d.id IN ['D-MUG','D-DOL']
MERGE (d)-[:PART_OF]->(p);

MATCH (p:Province {id:'P-SUD'})
MATCH (d:District) WHERE d.id IN ['D-BAJ','D-BRD']
MERGE (d)-[:PART_OF]->(p);

// -------------------- KEY CITIES --------------------
MERGE (c:City:Location {id:'CT-KTM'}) SET c.name='Kathmandu Metropolitan',  c.coords=point({latitude:27.7172,longitude:85.3240}), c.population=1500000;
MERGE (c:City:Location {id:'CT-PAT'}) SET c.name='Lalitpur (Patan)',         c.coords=point({latitude:27.6588,longitude:85.3247}), c.population=284000;
MERGE (c:City:Location {id:'CT-BKT'}) SET c.name='Bhaktapur',                c.coords=point({latitude:27.6710,longitude:85.4298}), c.population=81000;
MERGE (c:City:Location {id:'CT-POK'}) SET c.name='Pokhara',                  c.coords=point({latitude:28.2096,longitude:83.9856}), c.population=500000;
MERGE (c:City:Location {id:'CT-LUM'}) SET c.name='Lumbini',                  c.coords=point({latitude:27.4698,longitude:83.2756}), c.population=25000;
MERGE (c:City:Location {id:'CT-BPR'}) SET c.name='Bharatpur',                c.coords=point({latitude:27.6833,longitude:84.4333}), c.population=280000;
MERGE (c:City:Location {id:'CT-SWR'}) SET c.name='Sauraha',                  c.coords=point({latitude:27.5790,longitude:84.4950}), c.population=9000;
MERGE (c:City:Location {id:'CT-NMC'}) SET c.name='Namche Bazaar',            c.coords=point({latitude:27.8053,longitude:86.7121}), c.population=1650;
MERGE (c:City:Location {id:'CT-LKL'}) SET c.name='Lukla',                    c.coords=point({latitude:27.6869,longitude:86.7297}), c.population=3000;
MERGE (c:City:Location {id:'CT-JOM'}) SET c.name='Jomsom',                   c.coords=point({latitude:28.7808,longitude:83.7228}), c.population=1400;
MERGE (c:City:Location {id:'CT-MUK'}) SET c.name='Muktinath',                c.coords=point({latitude:28.8166,longitude:83.8708}), c.population=500;
MERGE (c:City:Location {id:'CT-NAG'}) SET c.name='Nagarkot',                 c.coords=point({latitude:27.7153,longitude:85.5208}), c.population=4600;

// City → District
MATCH (d:District {id:'D-KTM'}) MATCH (c:City {id:'CT-KTM'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-LLP'}) MATCH (c:City {id:'CT-PAT'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-BKT'}) MATCH (c:City {id:'CT-BKT'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-KAS'}) MATCH (c:City {id:'CT-POK'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-RUP'}) MATCH (c:City {id:'CT-LUM'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-CHT'}) MATCH (c:City {id:'CT-BPR'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-CHT'}) MATCH (c:City {id:'CT-SWR'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-SOL'}) MATCH (c:City {id:'CT-NMC'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-SOL'}) MATCH (c:City {id:'CT-LKL'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-MST'}) MATCH (c:City {id:'CT-JOM'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-MST'}) MATCH (c:City {id:'CT-MUK'}) MERGE (c)-[:PART_OF]->(d);
MATCH (d:District {id:'D-BKT'}) MATCH (c:City {id:'CT-NAG'}) MERGE (c)-[:PART_OF]->(d);

// -------------------- KEY AREAS / NEIGHBOURHOODS --------------------
MERGE (a:Area:Location {id:'A-THAM'}) SET a.name='Thamel',      a.tags=['tourist','nightlife','shopping'], a.coords=point({latitude:27.7156,longitude:85.3113});
MERGE (a:Area:Location {id:'A-BOUD'}) SET a.name='Boudhanath',  a.tags=['buddhist','heritage'],            a.coords=point({latitude:27.7215,longitude:85.3620});
MERGE (a:Area:Location {id:'A-SWYM'}) SET a.name='Swayambhu',   a.tags=['buddhist','heritage'],            a.coords=point({latitude:27.7149,longitude:85.2904});
MERGE (a:Area:Location {id:'A-PASH'}) SET a.name='Pashupatinath',a.tags=['hindu','heritage'],              a.coords=point({latitude:27.7104,longitude:85.3488});
MERGE (a:Area:Location {id:'A-DBSQ'}) SET a.name='Kathmandu Durbar Square', a.tags=['heritage','unesco'],  a.coords=point({latitude:27.7044,longitude:85.3076});
MERGE (a:Area:Location {id:'A-PTSQ'}) SET a.name='Patan Durbar Square',     a.tags=['heritage','unesco'],  a.coords=point({latitude:27.6727,longitude:85.3255});
MERGE (a:Area:Location {id:'A-BKSQ'}) SET a.name='Bhaktapur Durbar Square', a.tags=['heritage','unesco'],  a.coords=point({latitude:27.6722,longitude:85.4281});
MERGE (a:Area:Location {id:'A-LKSD'}) SET a.name='Lakeside (Baidam)',       a.tags=['tourist','lake','nightlife'], a.coords=point({latitude:28.2108,longitude:83.9549});
MERGE (a:Area:Location {id:'A-SARK'}) SET a.name='Sarangkot',               a.tags=['viewpoint','paragliding'],    a.coords=point({latitude:28.2445,longitude:83.9466});
MERGE (a:Area:Location {id:'A-KHMB'}) SET a.name='Khumbu (Everest) Region', a.tags=['trekking','mountaineering'],  a.coords=point({latitude:27.9,longitude:86.8});
MERGE (a:Area:Location {id:'A-ANAP'}) SET a.name='Annapurna Region',        a.tags=['trekking','conservation'],    a.coords=point({latitude:28.5,longitude:83.9});
MERGE (a:Area:Location {id:'A-LANG'}) SET a.name='Langtang Region',         a.tags=['trekking','conservation'],    a.coords=point({latitude:28.2,longitude:85.5});
MERGE (a:Area:Location {id:'A-MANA'}) SET a.name='Manaslu Region',          a.tags=['trekking','restricted'],      a.coords=point({latitude:28.5,longitude:84.5});
MERGE (a:Area:Location {id:'A-UMST'}) SET a.name='Upper Mustang',           a.tags=['restricted','tibetan-culture'], a.coords=point({latitude:29.0,longitude:83.9});
MERGE (a:Area:Location {id:'A-DOLP'}) SET a.name='Upper Dolpo',             a.tags=['restricted','remote'],        a.coords=point({latitude:29.3,longitude:82.9});

// Area → City/District
MATCH (c:City {id:'CT-KTM'})
MATCH (a:Area) WHERE a.id IN ['A-THAM','A-BOUD','A-SWYM','A-PASH','A-DBSQ']
MERGE (a)-[:PART_OF]->(c);

MATCH (c:City {id:'CT-PAT'})
MATCH (a:Area) WHERE a.id IN ['A-PTSQ']
MERGE (a)-[:PART_OF]->(c);

MATCH (c:City {id:'CT-BKT'})
MATCH (a:Area) WHERE a.id IN ['A-BKSQ']
MERGE (a)-[:PART_OF]->(c);

MATCH (c:City {id:'CT-POK'})
MATCH (a:Area) WHERE a.id IN ['A-LKSD','A-SARK']
MERGE (a)-[:PART_OF]->(c);

MATCH (d:District {id:'D-SOL'}) MATCH (a:Area {id:'A-KHMB'}) MERGE (a)-[:PART_OF]->(d);
MATCH (d:District {id:'D-KAS'}) MATCH (a:Area {id:'A-ANAP'}) MERGE (a)-[:PART_OF]->(d);
MATCH (d:District {id:'D-RAS'}) MATCH (a:Area {id:'A-LANG'}) MERGE (a)-[:PART_OF]->(d);
MATCH (d:District {id:'D-GOR'}) MATCH (a:Area {id:'A-MANA'}) MERGE (a)-[:PART_OF]->(d);
MATCH (d:District {id:'D-MST'}) MATCH (a:Area {id:'A-UMST'}) MERGE (a)-[:PART_OF]->(d);
MATCH (d:District {id:'D-DOL'}) MATCH (a:Area {id:'A-DOLP'}) MERGE (a)-[:PART_OF]->(d);

// -------------------- POINTS OF INTEREST --------------------
// UNESCO / heritage
MERGE (p:POI:Location {id:'POI-PASH'}) SET p.name='Pashupatinath Temple',      p.category='Temple',       p.unesco=true,  p.coords=point({latitude:27.7104,longitude:85.3488});
MERGE (p:POI:Location {id:'POI-BOUD'}) SET p.name='Boudhanath Stupa',          p.category='Stupa',        p.unesco=true,  p.coords=point({latitude:27.7215,longitude:85.3620});
MERGE (p:POI:Location {id:'POI-SWYM'}) SET p.name='Swayambhunath Stupa',       p.category='Stupa',        p.unesco=true,  p.coords=point({latitude:27.7149,longitude:85.2904});
MERGE (p:POI:Location {id:'POI-KDS'})  SET p.name='Kathmandu Durbar Square',   p.category='HeritageSite', p.unesco=true,  p.coords=point({latitude:27.7044,longitude:85.3076});
MERGE (p:POI:Location {id:'POI-PDS'})  SET p.name='Patan Durbar Square',       p.category='HeritageSite', p.unesco=true,  p.coords=point({latitude:27.6727,longitude:85.3255});
MERGE (p:POI:Location {id:'POI-BDS'})  SET p.name='Bhaktapur Durbar Square',   p.category='HeritageSite', p.unesco=true,  p.coords=point({latitude:27.6722,longitude:85.4281});
MERGE (p:POI:Location {id:'POI-55W'})  SET p.name='55-Window Palace',          p.category='HeritageSite', p.coords=point({latitude:27.6725,longitude:85.4286});

// Lumbini
MERGE (p:POI:Location {id:'POI-MAYA'}) SET p.name='Maya Devi Temple',          p.category='Temple',       p.unesco=true,  p.description='Birthplace of Lord Buddha', p.coords=point({latitude:27.4694,longitude:83.2756});
MERGE (p:POI:Location {id:'POI-ASOK'}) SET p.name='Ashoka Pillar',             p.category='Monument',     p.coords=point({latitude:27.4691,longitude:83.2764});
MERGE (p:POI:Location {id:'POI-WPP'})  SET p.name='World Peace Pagoda (Lumbini)', p.category='Monument',  p.coords=point({latitude:27.4917,longitude:83.2742});

// Pokhara
MERGE (p:POI:Location {id:'POI-PHEW'}) SET p.name='Phewa Lake',                p.category='Lake',         p.coords=point({latitude:28.2108,longitude:83.9549});
MERGE (p:POI:Location {id:'POI-TAAL'}) SET p.name='Tal Barahi Temple',         p.category='Temple',       p.coords=point({latitude:28.2102,longitude:83.9577});
MERGE (p:POI:Location {id:'POI-WPP2'}) SET p.name='World Peace Pagoda (Pokhara)', p.category='Monument',  p.coords=point({latitude:28.2019,longitude:83.9589});
MERGE (p:POI:Location {id:'POI-IMUS'}) SET p.name='International Mountain Museum', p.category='Museum',   p.coords=point({latitude:28.1967,longitude:83.9893});
MERGE (p:POI:Location {id:'POI-DAVS'}) SET p.name='Davis Falls',                p.category='Waterfall',   p.coords=point({latitude:28.1908,longitude:83.9548});
MERGE (p:POI:Location {id:'POI-SARK'}) SET p.name='Sarangkot Viewpoint',        p.category='Viewpoint',   p.altitude_m=1600, p.coords=point({latitude:28.2445,longitude:83.9466});

// Everest region
MERGE (p:POI:Location {id:'POI-TNGB'}) SET p.name='Tengboche Monastery',        p.category='Monastery',   p.altitude_m=3867, p.coords=point({latitude:27.8361,longitude:86.7639});
MERGE (p:POI:Location {id:'POI-EBC'})  SET p.name='Everest Base Camp',          p.category='BaseCamp',    p.altitude_m=5364, p.coords=point({latitude:28.0026,longitude:86.8528});
MERGE (p:POI:Location {id:'POI-KALA'}) SET p.name='Kala Patthar',               p.category='Viewpoint',   p.altitude_m=5545, p.coords=point({latitude:27.9881,longitude:86.8280});
MERGE (p:POI:Location {id:'POI-GOKY'}) SET p.name='Gokyo Lakes',                p.category='Lake',        p.altitude_m=4700, p.coords=point({latitude:27.9539,longitude:86.6944});

// Annapurna region
MERGE (p:POI:Location {id:'POI-ABC'})  SET p.name='Annapurna Base Camp',        p.category='BaseCamp',    p.altitude_m=4130, p.coords=point({latitude:28.5307,longitude:83.8776});
MERGE (p:POI:Location {id:'POI-THOR'}) SET p.name='Thorong La Pass',            p.category='Pass',        p.altitude_m=5416, p.coords=point({latitude:28.7941,longitude:83.9364});
MERGE (p:POI:Location {id:'POI-POON'}) SET p.name='Poon Hill',                  p.category='Viewpoint',   p.altitude_m=3210, p.coords=point({latitude:28.4014,longitude:83.6897});
MERGE (p:POI:Location {id:'POI-MUKT'}) SET p.name='Muktinath Temple',           p.category='Temple',      p.altitude_m=3710, p.coords=point({latitude:28.8166,longitude:83.8708});

// Chitwan
MERGE (p:POI:Location {id:'POI-CNP'})  SET p.name='Chitwan National Park',      p.category='NationalPark', p.unesco=true, p.coords=point({latitude:27.5291,longitude:84.3542});

// Bardiya / Karnali / Sudurpashchim
MERGE (p:POI:Location {id:'POI-BNP'})  SET p.name='Bardiya National Park',      p.category='NationalPark', p.coords=point({latitude:28.3824,longitude:81.4844});
MERGE (p:POI:Location {id:'POI-RARA'}) SET p.name='Rara Lake',                  p.category='Lake',        p.altitude_m=2990, p.coords=point({latitude:29.5326,longitude:82.0889});
MERGE (p:POI:Location {id:'POI-KHPN'}) SET p.name='Khaptad National Park',      p.category='NationalPark', p.coords=point({latitude:29.3667,longitude:81.1500});

// Langtang
MERGE (p:POI:Location {id:'POI-KGMP'}) SET p.name='Kyanjin Gompa',              p.category='Monastery',   p.altitude_m=3870, p.coords=point({latitude:28.2103,longitude:85.5711});
MERGE (p:POI:Location {id:'POI-GLAK'}) SET p.name='Gosaikunda Lake',            p.category='Lake',        p.altitude_m=4380, p.coords=point({latitude:28.0833,longitude:85.4167});

// Cable cars & viewpoints
MERGE (p:POI:Location {id:'POI-MANAK'}) SET p.name='Manakamana Temple',          p.category='Temple',      p.cable_car=true, p.coords=point({latitude:27.8794,longitude:84.6900});
MERGE (p:POI:Location {id:'POI-CHND'}) SET p.name='Chandragiri Hills',          p.category='Viewpoint',   p.cable_car=true, p.altitude_m=2551, p.coords=point({latitude:27.6758,longitude:85.2120});

// Airports (tagged as both :POI and :Airport; Airport label gets specific rels later)
MERGE (p:POI:Airport:Location {id:'AIR-TIA'}) SET p.name='Tribhuvan International Airport',   p.iata='KTM', p.type='International', p.coords=point({latitude:27.6966,longitude:85.3591});
MERGE (p:POI:Airport:Location {id:'AIR-GBA'}) SET p.name='Gautam Buddha International Airport', p.iata='BWA', p.type='International', p.coords=point({latitude:27.5056,longitude:83.4167});
MERGE (p:POI:Airport:Location {id:'AIR-PIA'}) SET p.name='Pokhara International Airport',    p.iata='PKR', p.type='International', p.coords=point({latitude:28.1356,longitude:83.9933});
MERGE (p:POI:Airport:Location {id:'AIR-LUA'}) SET p.name='Tenzing-Hillary Airport (Lukla)',  p.iata='LUA', p.type='Domestic',      p.weather_dependent=true, p.coords=point({latitude:27.6869,longitude:86.7297});
MERGE (p:POI:Airport:Location {id:'AIR-JOM'}) SET p.name='Jomsom Airport',                   p.iata='JMO', p.type='Domestic',      p.coords=point({latitude:28.7814,longitude:83.7231});

// -------------------- POI → Area/City/District --------------------
MATCH (a:Area  {id:'A-PASH'}) MATCH (p:POI {id:'POI-PASH'}) MERGE (p)-[:PART_OF]->(a);
MATCH (a:Area  {id:'A-BOUD'}) MATCH (p:POI {id:'POI-BOUD'}) MERGE (p)-[:PART_OF]->(a);
MATCH (a:Area  {id:'A-SWYM'}) MATCH (p:POI {id:'POI-SWYM'}) MERGE (p)-[:PART_OF]->(a);
MATCH (a:Area  {id:'A-DBSQ'}) MATCH (p:POI {id:'POI-KDS'})  MERGE (p)-[:PART_OF]->(a);
MATCH (a:Area  {id:'A-PTSQ'}) MATCH (p:POI {id:'POI-PDS'})  MERGE (p)-[:PART_OF]->(a);
MATCH (a:Area  {id:'A-BKSQ'}) MATCH (p:POI {id:'POI-BDS'})  MERGE (p)-[:PART_OF]->(a);
MATCH (a:Area  {id:'A-BKSQ'}) MATCH (p:POI {id:'POI-55W'})  MERGE (p)-[:PART_OF]->(a);

MATCH (c:City  {id:'CT-LUM'}) MATCH (p:POI) WHERE p.id IN ['POI-MAYA','POI-ASOK','POI-WPP']  MERGE (p)-[:PART_OF]->(c);
MATCH (c:City  {id:'CT-POK'}) MATCH (p:POI) WHERE p.id IN ['POI-PHEW','POI-TAAL','POI-WPP2','POI-IMUS','POI-DAVS'] MERGE (p)-[:PART_OF]->(c);
MATCH (a:Area  {id:'A-SARK'}) MATCH (p:POI {id:'POI-SARK'}) MERGE (p)-[:PART_OF]->(a);

MATCH (a:Area  {id:'A-KHMB'}) MATCH (p:POI) WHERE p.id IN ['POI-TNGB','POI-EBC','POI-KALA','POI-GOKY','AIR-LUA'] MERGE (p)-[:PART_OF]->(a);
MATCH (a:Area  {id:'A-ANAP'}) MATCH (p:POI) WHERE p.id IN ['POI-ABC','POI-THOR','POI-POON','POI-MUKT','AIR-JOM'] MERGE (p)-[:PART_OF]->(a);
MATCH (a:Area  {id:'A-LANG'}) MATCH (p:POI) WHERE p.id IN ['POI-KGMP','POI-GLAK'] MERGE (p)-[:PART_OF]->(a);

MATCH (d:District {id:'D-CHT'}) MATCH (p:POI {id:'POI-CNP'})  MERGE (p)-[:PART_OF]->(d);
MATCH (d:District {id:'D-BRD'}) MATCH (p:POI {id:'POI-BNP'})  MERGE (p)-[:PART_OF]->(d);
MATCH (d:District {id:'D-MUG'}) MATCH (p:POI {id:'POI-RARA'}) MERGE (p)-[:PART_OF]->(d);
MATCH (d:District {id:'D-BAJ'}) MATCH (p:POI {id:'POI-KHPN'}) MERGE (p)-[:PART_OF]->(d);

MATCH (d:District {id:'D-GOR'}) MATCH (p:POI {id:'POI-MANAK'}) MERGE (p)-[:PART_OF]->(d);
MATCH (c:City     {id:'CT-KTM'}) MATCH (p:POI {id:'POI-CHND'}) MERGE (p)-[:PART_OF]->(c);

MATCH (c:City {id:'CT-KTM'}) MATCH (a:POI {id:'AIR-TIA'}) MERGE (a)-[:PART_OF]->(c);
MATCH (c:City {id:'CT-LUM'}) MATCH (a:POI {id:'AIR-GBA'}) MERGE (a)-[:PART_OF]->(c);
MATCH (c:City {id:'CT-POK'}) MATCH (a:POI {id:'AIR-PIA'}) MERGE (a)-[:PART_OF]->(c);

MATCH (l:Location)
RETURN "geography loaded" AS status, count(l) AS total_locations;
