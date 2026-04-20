// =============================================================
// 12_service_providers.cypher — Phase 5: Service Providers Expansion
// Adds ~100 new nodes:
//   - 20 Travel Agencies (city-wise across Nepal)
//   - 20 Guides (region-specialized)
//   - 15 Porters (route-specialized)
//   - 10 Photography/Videography services
//   - 8  Equipment Rental shops
//   - 6  Language/Culture schools
//   - 5  Volunteer/Internship organizations
//   - 4  Mountain flight operators (scenic)
//   - Full relationship wiring
// All MERGE-based, idempotent.
// =============================================================
// DOES NOT duplicate existing from 03_catalog.cypher:
//   TA-HG, TA-NTR, TA-MNT, TA-AET, TA-PLG
//   GUI-PEM, GUI-DAW, GUI-RAM, GUI-CUL
//   POR-TEN, POR-MIN, POR-BIR
// =============================================================


// ============ SCHEMA ============
CREATE CONSTRAINT photographer_id  IF NOT EXISTS FOR (n:Photographer)    REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT equiprental_id   IF NOT EXISTS FOR (n:EquipmentRental) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT school_id        IF NOT EXISTS FOR (n:LanguageSchool)  REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT volunteer_id     IF NOT EXISTS FOR (n:VolunteerOrg)    REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT scenicflight_id  IF NOT EXISTS FOR (n:ScenicFlight)    REQUIRE n.id IS UNIQUE;


// ================================================================
//  SECTION 1: TRAVEL AGENCIES (20 new)
// ================================================================

UNWIND [
  // Kathmandu-based
  {id:'TA-INT',  name:'Intrepid Travel Nepal',       city_id:'CT-KTM', specialty:'Small Group Adventures',  license:'TAAN', website:'intrepidtravel.com',
   services:['Trekking','Cultural','Wildlife'], languages:['EN','NP'], rating:4.6},
  {id:'TA-GWT',  name:'G Adventures Nepal',          city_id:'CT-KTM', specialty:'Group Overland',          license:'TAAN', website:'gadventures.com',
   services:['Trekking','Adventure','Cultural'], languages:['EN','NP'], rating:4.5},
  {id:'TA-RNJ',  name:'Rinjani Treks & Expeditions', city_id:'CT-KTM', specialty:'Trekking & Expeditions',  license:'TAAN',
   services:['EBC','ANC','Manaslu','Peak Climbing'], languages:['EN','NP','FR'], rating:4.7},
  {id:'TA-SWT',  name:'Swiss Family Treks',          city_id:'CT-KTM', specialty:'Family Trekking',         license:'TAAN',
   services:['Family Treks','Cultural','Easy Treks'], languages:['EN','NP','DE','FR'], rating:4.6},
  {id:'TA-THR',  name:'Three Sisters Adventure Trekking', city_id:'CT-POK', specialty:'Women-only Trekking', license:'TAAN',
   services:['Women Guides','Trekking','Empowerment'], languages:['EN','NP'], rating:4.8, note:'Pioneer in female trekking guides'},
  {id:'TA-NJR',  name:'Nepal Jatra Routes',          city_id:'CT-KTM', specialty:'Festival & Cultural',     license:'NATTA',
   services:['Festival Tours','Heritage Walks','Photography'], languages:['EN','NP','JA'], rating:4.4},
  {id:'TA-EVT',  name:'Everest Summiteers Treks',    city_id:'CT-KTM', specialty:'Mountaineering',          license:'NMA',
   services:['8000m Expeditions','Peak Climbing','EBC'], languages:['EN','NP'], rating:4.7},
  {id:'TA-BWN',  name:'Biking with Nepal',           city_id:'CT-KTM', specialty:'Mountain Biking',         license:'TAAN',
   services:['MTB Tours','Cycling','E-Bike Rental'], languages:['EN','NP'], rating:4.5},
  {id:'TA-JUN',  name:'Jungle Safari Nepal',         city_id:'CT-BPR', specialty:'Wildlife',                license:'NATTA',
   services:['Chitwan Safari','Bardiya Safari','Bird Watching'], languages:['EN','NP','HI'], rating:4.4},
  {id:'TA-EKO',  name:'Eco Holidays Nepal',          city_id:'CT-KTM', specialty:'Eco & Sustainable',       license:'TAAN',
   services:['Community Treks','Homestays','Carbon Offset'], languages:['EN','NP'], rating:4.5},

  // Pokhara-based
  {id:'TA-FLY',  name:'Blue Sky Paragliding',        city_id:'CT-POK', specialty:'Paragliding',             license:'NATTA',
   services:['Tandem Paragliding','Training','Ultralight'], languages:['EN','NP','FR'], rating:4.7},
  {id:'TA-PKA',  name:'Pokhara Adventure Hub',       city_id:'CT-POK', specialty:'Adventure Sports',        license:'TAAN',
   services:['Rafting','Kayaking','Canyoning','ZipFlyer'], languages:['EN','NP'], rating:4.3},
  {id:'TA-ANM',  name:'Annapurna Mandala Treks',     city_id:'CT-POK', specialty:'Annapurna Region',        license:'TAAN',
   services:['ABC','ANC','Mardi Himal','Poon Hill'], languages:['EN','NP','ES'], rating:4.6},

  // Regional agencies
  {id:'TA-CHW',  name:'Chitwan Wildlife Tours',      city_id:'CT-SWR', specialty:'Chitwan National Park',   license:'NATTA',
   services:['Jungle Walk','Canoe','Elephant Safari','Bird Watching'], languages:['EN','NP','HI'], rating:4.4},
  {id:'TA-LUM',  name:'Lumbini Pilgrimage Services', city_id:'CT-LUM', specialty:'Buddhist Pilgrimage',     license:'NATTA',
   services:['Lumbini Circuit','Kapilvastu','Devdaha'], languages:['EN','NP','TH','ZH'], rating:4.2},
  {id:'TA-MUS',  name:'Mustang Heritage Trekking',   city_id:'CT-JOM', specialty:'Upper Mustang',           license:'TAAN',
   services:['Upper Mustang','Muktinath','Jomsom'], languages:['EN','NP','TIB'], rating:4.5},
  {id:'TA-KHU',  name:'Khumbu Climbing Center Tours', city_id:'CT-NMC', specialty:'Khumbu Region',          license:'NMA',
   services:['EBC','Three Passes','Island Peak','Mera Peak'], languages:['EN','NP','SHE'], rating:4.6},
  {id:'TA-BRD',  name:'Bardiya Jungle Cottage Tours', city_id:'CT-NPG', specialty:'Bardiya National Park',  license:'NATTA',
   services:['Tiger Safari','Jungle Walk','Dolphin Watching'], languages:['EN','NP','TH'], rating:4.3},
  {id:'TA-ILM',  name:'Ilam Tea Garden Tours',       city_id:'CT-ILM', specialty:'Tea Tourism',             license:'NATTA',
   services:['Tea Garden Walks','Mai Pokhari','Kanyam'], languages:['EN','NP'], rating:4.1},
  {id:'TA-JNK',  name:'Janakpur Spiritual Tours',    city_id:'CT-JNK', specialty:'Hindu Pilgrimage',        license:'NATTA',
   services:['Janaki Mandir','Ram-Sita Circuit','Chhath Festival'], languages:['EN','NP','HI','MAI'], rating:4.2}
] AS ta MERGE (t:TravelAgency {id:ta.id})
SET t.name=ta.name, t.specialty=ta.specialty, t.license=ta.license,
    t.website=ta.website, t.services=ta.services,
    t.languages=ta.languages, t.rating=ta.rating, t.note=ta.note,
    t.tmp_city_id=ta.city_id;


// ================================================================
//  SECTION 2: GUIDES (20 new)
// ================================================================

UNWIND [
  // Mountaineering / High Altitude
  {id:'GUI-ANG',  name:'Ang Tshering Sherpa',   license:'NMA Climbing', languages:['EN','NP','SHE'],
   specialties:['8000m Expeditions','Ama Dablam','Cho Oyu'], experience_years:18, summits:['Everest x4','Lhotse','Cho Oyu'], region:'Khumbu'},
  {id:'GUI-NIM',  name:'Nima Nuru Sherpa',       license:'NMA Climbing', languages:['EN','NP','SHE'],
   specialties:['Everest','Island Peak','Mera Peak'], experience_years:15, summits:['Everest x3','Ama Dablam'], region:'Khumbu'},
  {id:'GUI-PAS',  name:'Pasang Dawa Sherpa',     license:'NMA Climbing', languages:['EN','NP','SHE','ZH'],
   specialties:['Everest','Dhaulagiri','Manaslu'], experience_years:20, summits:['Everest x7'], region:'Khumbu'},
  {id:'GUI-LAK',  name:'Lakpa Sherpa',           license:'NMA Climbing', languages:['EN','NP','SHE'],
   specialties:['Island Peak','Lobuche East','Yala Peak'], experience_years:12, region:'Khumbu'},

  // Trekking — Annapurna
  {id:'GUI-KRS',  name:'Krishna Gurung',         license:'TAAN Trekking', languages:['EN','NP','GUR'],
   specialties:['ANC','ABC','Mardi Himal','Poon Hill'], experience_years:14, region:'Annapurna'},
  {id:'GUI-SAR',  name:'Sarita Gurung',          license:'TAAN Trekking', languages:['EN','NP','GUR','FR'],
   specialties:['ABC','Poon Hill','Women Treks'], experience_years:8, region:'Annapurna', note:'Female trekking guide — Three Sisters alumna'},
  {id:'GUI-RJN',  name:'Rajan Thapa',            license:'TAAN Trekking', languages:['EN','NP'],
   specialties:['ANC','Manaslu','Naar-Phu'], experience_years:16, region:'Annapurna/Manaslu'},
  {id:'GUI-TEN',  name:'Tenzin Lama',            license:'TAAN Trekking', languages:['EN','NP','TIB'],
   specialties:['Upper Mustang','Tsum Valley','Muktinath'], experience_years:10, region:'Mustang/Manaslu'},

  // Trekking — Langtang / Helambu
  {id:'GUI-TSR',  name:'Tsering Tamang',         license:'TAAN Trekking', languages:['EN','NP','TAM'],
   specialties:['Langtang','Gosaikunda','Tamang Heritage'], experience_years:13, region:'Langtang'},
  {id:'GUI-SGY',  name:'Sangye Lama',            license:'TAAN Trekking', languages:['EN','NP','TIB'],
   specialties:['Langtang','Helambu','Gosaikunda'], experience_years:11, region:'Langtang/Helambu'},

  // Trekking — Eastern / Remote
  {id:'GUI-KMB',  name:'Kambar Rai',             license:'TAAN Trekking', languages:['EN','NP','RAI'],
   specialties:['Kanchenjunga','Makalu','Pikey Peak'], experience_years:15, region:'Eastern Nepal'},
  {id:'GUI-PHR',  name:'Phurba Sherpa',          license:'TAAN Trekking', languages:['EN','NP','SHE'],
   specialties:['Three Passes','Gokyo','Jiri-EBC'], experience_years:17, region:'Khumbu'},

  // Trekking — Western / Remote
  {id:'GUI-DLL',  name:'Dil Bahadur Shahi',      license:'TAAN Trekking', languages:['EN','NP'],
   specialties:['Upper Dolpo','Rara Lake','Karnali'], experience_years:20, region:'Western Nepal'},
  {id:'GUI-JYT',  name:'Jyoti Bhandari',         license:'TAAN Trekking', languages:['EN','NP','HI'],
   specialties:['Ruby Valley','Dhading','Ganesh Himal'], experience_years:9, region:'Central Nepal'},

  // Wildlife / Nature
  {id:'GUI-RAJ',  name:'Rajesh Tharu',           license:'NATTA Nature', languages:['EN','NP','THA','HI'],
   specialties:['Chitwan Safari','Bird Watching','Canoe'], experience_years:18, region:'Chitwan'},
  {id:'GUI-SUN',  name:'Sunder Chaudhary',       license:'NATTA Nature', languages:['EN','NP','THA'],
   specialties:['Bardiya Tiger Safari','Koshi Tappu'], experience_years:14, region:'Bardiya/Koshi'},

  // Cultural / City
  {id:'GUI-ANJ',  name:'Anjali Shakya',          license:'NATTA Cultural', languages:['EN','NP','NEW','JA'],
   specialties:['Patan Heritage','Metal Casting','Photography Tour'], experience_years:10, region:'Kathmandu Valley'},
  {id:'GUI-BDR',  name:'Bidur Shrestha',         license:'NATTA Cultural', languages:['EN','NP','NEW','ZH'],
   specialties:['Bhaktapur','Newari Culture','Pottery Tour'], experience_years:12, region:'Kathmandu Valley'},

  // Spiritual / Pilgrimage
  {id:'GUI-TIK',  name:'Tikaram Pandey',         license:'NATTA Cultural', languages:['EN','NP','HI','SAN'],
   specialties:['Lumbini','Janakpur','Muktinath','Pashupatinath'], experience_years:15, region:'Pilgrimage'},
  {id:'GUI-KUS',  name:'Kusho Lama',             license:'NATTA Cultural', languages:['EN','NP','TIB'],
   specialties:['Buddhist Sites','Namo Buddha','Boudhanath'], experience_years:10, region:'Buddhist Circuit'}
] AS g MERGE (gu:Guide {id:g.id})
SET gu.name=g.name, gu.license=g.license, gu.languages=g.languages,
    gu.specialties=g.specialties, gu.experience_years=g.experience_years,
    gu.summits=g.summits, gu.region=g.region, gu.note=g.note;


// ================================================================
//  SECTION 3: PORTERS (15 new)
// ================================================================

UNWIND [
  // Khumbu region
  {id:'POR-ANG',  name:'Ang Dawa Sherpa',    max_load_kg:30, region:'Khumbu',    routes:['EBC','Three Passes','Island Peak']},
  {id:'POR-PAS',  name:'Pasang Norbu',       max_load_kg:25, region:'Khumbu',    routes:['EBC','Gokyo','Jiri-EBC']},
  {id:'POR-TSH',  name:'Tshering Dorje',     max_load_kg:30, region:'Khumbu',    routes:['EBC','Mera Peak','Makalu']},

  // Annapurna region
  {id:'POR-GOM',  name:'Goma Gurung',        max_load_kg:25, region:'Annapurna', routes:['ANC','ABC','Mardi Himal']},
  {id:'POR-KAL',  name:'Kali Pun',           max_load_kg:25, region:'Annapurna', routes:['ABC','Poon Hill','Khopra']},
  {id:'POR-RAJ',  name:'Rajesh Magar',       max_load_kg:25, region:'Annapurna', routes:['ANC','Naar-Phu','Manaslu']},

  // Langtang / Central
  {id:'POR-LAM',  name:'Lama Tamang',        max_load_kg:25, region:'Langtang',  routes:['Langtang','Gosaikunda','Helambu']},
  {id:'POR-PEM',  name:'Pemba Tamang',       max_load_kg:25, region:'Langtang',  routes:['Langtang','Tamang Heritage']},

  // Manaslu
  {id:'POR-SOL',  name:'Sonam Lama',         max_load_kg:30, region:'Manaslu',   routes:['Manaslu Circuit','Tsum Valley']},
  {id:'POR-DOR',  name:'Dorje Gurung',       max_load_kg:25, region:'Manaslu',   routes:['Manaslu Circuit','Naar-Phu']},

  // Mustang / Upper
  {id:'POR-TIB',  name:'Tashi Bista',        max_load_kg:25, region:'Mustang',   routes:['Upper Mustang','Muktinath','Jomsom']},

  // Eastern Nepal
  {id:'POR-KIR',  name:'Kiram Rai',          max_load_kg:30, region:'Eastern',   routes:['Kanchenjunga','Makalu']},
  {id:'POR-DIL',  name:'Dil Limbu',          max_load_kg:25, region:'Eastern',   routes:['Kanchenjunga','Pikey Peak']},

  // Western / Remote
  {id:'POR-BHD',  name:'Bhadra Shahi',       max_load_kg:25, region:'Western',   routes:['Upper Dolpo','Rara Lake']},
  {id:'POR-JNG',  name:'Jangbu Lama',        max_load_kg:30, region:'Western',   routes:['Upper Dolpo','Karnali']}
] AS p MERGE (po:Porter {id:p.id})
SET po.name=p.name, po.max_load_kg=p.max_load_kg,
    po.region=p.region, po.routes=p.routes;


// ================================================================
//  SECTION 4: PHOTOGRAPHY / VIDEOGRAPHY SERVICES (10 new)
// ================================================================

UNWIND [
  {id:'PHO-TRK',  name:'Trek Lens Nepal',           city_id:'CT-KTM', type:'TrekPhotography',
   services:['Trek Documentation','Drone Aerial','Summit Photography'], price_range:'$200-$1500/trip', languages:['EN','NP'],
   coords:point({latitude:27.7155,longitude:85.3125}), area_id:'A-THAM'},
  {id:'PHO-EVT',  name:'Nepal Event Photography',   city_id:'CT-KTM', type:'EventPhotography',
   services:['Festival Coverage','Wedding','Cultural Events'], price_range:'$150-$800/day', languages:['EN','NP'],
   coords:point({latitude:27.7148,longitude:85.3115}), area_id:'A-THAM'},
  {id:'PHO-DRN',  name:'Himalayan Drone Nepal',     city_id:'CT-KTM', type:'DronePhotography',
   services:['Aerial Photography','4K Drone Video','Mapping'], price_range:'$300-$2000/project', languages:['EN','NP'],
   note:'CAAN licensed drone operator'},
  {id:'PHO-WED',  name:'Destination Wedding Nepal', city_id:'CT-POK', type:'WeddingPhotography',
   services:['Pre-wedding Shoot','Wedding Day','Trash the Dress'], price_range:'$500-$3000/event', languages:['EN','NP'],
   coords:point({latitude:28.2095,longitude:83.9560}), area_id:'A-LKSD'},
  {id:'PHO-MTN',  name:'Mountain Vistas Photography', city_id:'CT-KTM', type:'Landscape',
   services:['Himalayan Landscape','Time-lapse','Night Sky'], price_range:'$400-$2500/expedition', languages:['EN','NP','FR']},
  {id:'PHO-BRD',  name:'Nepal Birding Photography', city_id:'CT-KTM', type:'WildlifePhotography',
   services:['Bird Photography','Wildlife Hide','Chitwan Photo Safari'], price_range:'$150-$800/day', languages:['EN','NP']},
  {id:'PHO-STR',  name:'Street Stories Nepal',      city_id:'CT-KTM', type:'StreetPhotography',
   services:['Street Photography Tour','Culture Documentation','Photo Walk'], price_range:'$50-$200/session', languages:['EN','NP','JA'],
   area_id:'A-DBSQ'},
  {id:'PHO-PKH',  name:'Pokhara Paraglide Cam',     city_id:'CT-POK', type:'ActionPhotography',
   services:['Paragliding Video','GoPro Package','Aerial Portrait'], price_range:'$30-$80/session', languages:['EN','NP'],
   area_id:'A-SARK'},
  {id:'PHO-VLG',  name:'Vlog Nepal Productions',    city_id:'CT-KTM', type:'Videography',
   services:['Travel Vlog Production','YouTube Editing','Social Media Content'], price_range:'$200-$1500/project', languages:['EN','NP'],
   area_id:'A-THAM'},
  {id:'PHO-EBC',  name:'EBC Photo Guide',           city_id:'CT-NMC', type:'TrekPhotography',
   services:['EBC Photo Trek','Sunrise Shoots','Kala Patthar Session'], price_range:'$300-$1000/trek', languages:['EN','NP','SHE'],
   area_id:'A-KHMB'}
] AS ph MERGE (p:Photographer {id:ph.id})
SET p.name=ph.name, p.type=ph.type, p.services=ph.services,
    p.price_range=ph.price_range, p.languages=ph.languages,
    p.note=ph.note, p.coords=ph.coords,
    p.tmp_city_id=ph.city_id, p.tmp_area_id=ph.area_id;


// ================================================================
//  SECTION 5: EQUIPMENT RENTAL (8 new)
// ================================================================

UNWIND [
  {id:'EQR-SHN',  name:'Shona Alpine Equipment',    area_id:'A-THAM', city_id:'CT-KTM',
   equipment:['down-jacket','sleeping-bag','trekking-poles','crampons','ice-axe','harness','helmet','boots'],
   price_range:'$2-$15/day per item', rating:4.5, coords:point({latitude:27.7158,longitude:85.3120}),
   note:'Largest gear rental in Thamel, quality brands'},
  {id:'EQR-HME',  name:'Himalayan Mountaineering Equipment', area_id:'A-THAM', city_id:'CT-KTM',
   equipment:['expedition-tent','climbing-rope','ice-screw','oxygen-cylinder','down-suit'],
   price_range:'$5-$50/day per item', rating:4.4, coords:point({latitude:27.7150,longitude:85.3118}),
   note:'Expedition-grade gear for 8000m climbs'},
  {id:'EQR-TRK',  name:'Trek Nepal Equipment',      area_id:'A-THAM', city_id:'CT-KTM',
   equipment:['daypack','trekking-poles','sleeping-bag','rain-jacket','gaiters','headlamp'],
   price_range:'$1-$8/day per item', rating:4.2, coords:point({latitude:27.7145,longitude:85.3112})},
  {id:'EQR-PKR',  name:'Pokhara Gear Rental',       area_id:'A-LKSD', city_id:'CT-POK',
   equipment:['down-jacket','sleeping-bag','trekking-poles','daypack','rain-gear'],
   price_range:'$2-$10/day per item', rating:4.1, coords:point({latitude:28.2098,longitude:83.9555})},
  {id:'EQR-NMC',  name:'Namche Equipment Hire',     city_id:'CT-NMC',
   equipment:['down-jacket','sleeping-bag','crampons','trekking-poles'],
   price_range:'$3-$12/day per item', rating:4.0, coords:point({latitude:27.8048,longitude:86.7102}),
   note:'Last gear rental point before EBC higher camps'},
  {id:'EQR-MTB',  name:'Nepal Mountain Bike Rental', area_id:'A-THAM', city_id:'CT-KTM',
   equipment:['mountain-bike','helmet','gloves','repair-kit','GPS','e-bike'],
   price_range:'$10-$35/day', rating:4.3, coords:point({latitude:27.7152,longitude:85.3125}),
   note:'Quality hardtail and full-suspension MTB'},
  {id:'EQR-CAM',  name:'Camera Gear Nepal',         area_id:'A-THAM', city_id:'CT-KTM',
   equipment:['DSLR','telephoto-lens','drone','GoPro','tripod','gimbal'],
   price_range:'$15-$80/day', rating:4.2, coords:point({latitude:27.7147,longitude:85.3116})},
  {id:'EQR-RAT',  name:'River Adventure Tools',     city_id:'CT-POK',
   equipment:['kayak','paddle','life-jacket','dry-bag','wetsuit','helmet'],
   price_range:'$10-$30/day', rating:4.0, coords:point({latitude:28.2085,longitude:83.9548}),
   note:'White water equipment for self-guided trips'}
] AS eq MERGE (e:EquipmentRental {id:eq.id})
SET e.name=eq.name, e.equipment=eq.equipment,
    e.price_range=eq.price_range, e.rating=eq.rating,
    e.note=eq.note, e.coords=eq.coords,
    e.tmp_area_id=eq.area_id, e.tmp_city_id=eq.city_id;


// ================================================================
//  SECTION 6: LANGUAGE / CULTURE SCHOOLS (6 new)
// ================================================================

UNWIND [
  {id:'SCH-RAN',  name:'Rangjung Yeshe Institute',      city_id:'CT-KTM', type:'Buddhist Studies',
   courses:['Tibetan Language','Buddhist Philosophy','Meditation'], duration_weeks:'2-16',
   area_id:'A-BOUD', coords:point({latitude:27.7215,longitude:85.3610}),
   note:'University-level Buddhist studies at Boudhanath'},
  {id:'SCH-NEP',  name:'Kathmandu Institute of Nepali Language', city_id:'CT-KTM', type:'Language',
   courses:['Nepali Beginner','Nepali Intermediate','Survival Nepali'], duration_weeks:'1-12',
   area_id:'A-THAM', coords:point({latitude:27.7148,longitude:85.3118})},
  {id:'SCH-SRT',  name:'Saraswati Language School',     city_id:'CT-KTM', type:'Language',
   courses:['Nepali','Hindi','Tibetan','Sanskrit'], duration_weeks:'2-8',
   area_id:'A-PASH', coords:point({latitude:27.7100,longitude:85.3485})},
  {id:'SCH-YOG',  name:'Nepal Yoga Academy',            city_id:'CT-POK', type:'YogaTeacherTraining',
   courses:['200hr YTT','300hr YTT','Yin Yoga','Ayurveda'], duration_weeks:'3-6',
   area_id:'A-LKSD', coords:point({latitude:28.2090,longitude:83.9555}),
   note:'Yoga Alliance certified, mountain setting'},
  {id:'SCH-THN',  name:'Thangka Art School Boudha',     city_id:'CT-KTM', type:'Art',
   courses:['Thangka Painting','Buddhist Iconography','Gold Gilding'], duration_weeks:'2-24',
   area_id:'A-BOUD', coords:point({latitude:27.7210,longitude:85.3605})},
  {id:'SCH-COK',  name:'Nepal Cooking Academy',         city_id:'CT-KTM', type:'Culinary',
   courses:['Nepali Cuisine','Newari Cuisine','Momos Masterclass','Thakali Set'], duration_weeks:'1-4',
   area_id:'A-THAM', coords:point({latitude:27.7155,longitude:85.3120}),
   note:'Hands-on cooking with market tour included'}
] AS s MERGE (sc:LanguageSchool {id:s.id})
SET sc.name=s.name, sc.type=s.type, sc.courses=s.courses,
    sc.duration_weeks=s.duration_weeks, sc.note=s.note, sc.coords=s.coords,
    sc.tmp_city_id=s.city_id, sc.tmp_area_id=s.area_id;


// ================================================================
//  SECTION 7: VOLUNTEER / INTERNSHIP ORGANIZATIONS (5 new)
// ================================================================

UNWIND [
  {id:'VOL-ALL', name:'All Hands & Hearts Nepal',     city_id:'CT-KTM', focus:'Disaster Recovery',
   programs:['School Rebuilding','Community Infrastructure','Earthquake Recovery'], min_weeks:2, max_weeks:12,
   cost_per_week_usd:0, note:'No program fees, housing provided'},
  {id:'VOL-VIN', name:'Volunteer Initiative Nepal',    city_id:'CT-KTM', focus:'Education & Health',
   programs:['Teaching English','Women Empowerment','Health Camp','Orphanage Support'], min_weeks:2, max_weeks:24,
   cost_per_week_usd:250},
  {id:'VOL-MMC', name:'Mountain Medicine Volunteer',   city_id:'CT-KTM', focus:'Healthcare',
   programs:['Rural Health Camp','Altitude Medicine Research','First Aid Training'], min_weeks:4, max_weeks:12,
   cost_per_week_usd:300, note:'For medical professionals'},
  {id:'VOL-WWF', name:'WWF Nepal Conservation Volunteer', city_id:'CT-KTM', focus:'Conservation',
   programs:['Chitwan Wildlife Monitoring','Snow Leopard Survey','Community Forest'], min_weeks:4, max_weeks:16,
   cost_per_week_usd:350},
  {id:'VOL-HFH', name:'Habitat for Humanity Nepal',   city_id:'CT-KTM', focus:'Housing',
   programs:['House Building','Community Sanitation','Disaster-Resilient Construction'], min_weeks:1, max_weeks:8,
   cost_per_week_usd:400}
] AS v MERGE (vo:VolunteerOrg {id:v.id})
SET vo.name=v.name, vo.focus=v.focus, vo.programs=v.programs,
    vo.min_weeks=v.min_weeks, vo.max_weeks=v.max_weeks,
    vo.cost_per_week_usd=v.cost_per_week_usd, vo.note=v.note,
    vo.tmp_city_id=v.city_id;


// ================================================================
//  SECTION 8: SCENIC / MOUNTAIN FLIGHTS (4 new)
// ================================================================

UNWIND [
  {id:'SF-BUD', name:'Buddha Air Mountain Flight',    operator_id:'AL-BU', duration_min:60,
   route:'KTM-Everest-KTM', price_usd:210, aircraft:'Beechcraft 1900D',
   peaks_visible:['Everest','Lhotse','Makalu','Cho Oyu','Kanchenjunga','Langtang','Gauri Shankar'],
   description:'1-hour scenic flight along the Himalayan range, guaranteed window seat'},
  {id:'SF-YET', name:'Yeti Airlines Everest Express',  operator_id:'AL-YT', duration_min:60,
   route:'KTM-Everest-KTM', price_usd:200, aircraft:'Jetstream 41',
   peaks_visible:['Everest','Lhotse','Nuptse','Ama Dablam','Makalu'],
   description:'Early morning Everest panorama flight'},
  {id:'SF-SIM', name:'Simrik Air EBC Helicopter Tour', operator_id:'HEL-SIM', duration_min:180,
   route:'KTM-Lukla-EBC-Kalapatthar-KTM', price_usd:1200, aircraft:'AS350 B3e Ecureuil',
   peaks_visible:['Everest','Lhotse','Nuptse','Ama Dablam','Pumori'],
   description:'Land at Kalapatthar & EBC, breakfast at Everest View Hotel'},
  {id:'SF-ANC', name:'Annapurna Heli Tour',           operator_id:'HEL-FSH', duration_min:120,
   route:'POK-ABC-Machhapuchhre-POK', price_usd:800, aircraft:'AS350 B3e',
   peaks_visible:['Annapurna I','Machhapuchhre','Annapurna South','Hiunchuli','Dhaulagiri'],
   description:'Land near ABC, fly past Machhapuchhre, return to Pokhara'}
] AS sf MERGE (s:ScenicFlight {id:sf.id})
SET s.name=sf.name, s.duration_min=sf.duration_min,
    s.route=sf.route, s.price_usd=sf.price_usd,
    s.aircraft=sf.aircraft, s.peaks_visible=sf.peaks_visible,
    s.description=sf.description,
    s.tmp_operator_id=sf.operator_id;


// ================================================================
//  SECTION 9: RESOLVE ALL RELATIONSHIPS
// ================================================================

// --- Travel Agencies → Cities ---
MATCH (ta:TravelAgency) WHERE ta.tmp_city_id IS NOT NULL
MATCH (c:City {id: ta.tmp_city_id})
MERGE (ta)-[:LOCATED_IN]->(c)
WITH ta SET ta.tmp_city_id = null;

// --- Photographers → Cities ---
MATCH (p:Photographer) WHERE p.tmp_city_id IS NOT NULL
MATCH (c:City {id: p.tmp_city_id})
MERGE (p)-[:LOCATED_IN]->(c)
WITH p SET p.tmp_city_id = null;

// --- Photographers → Areas ---
MATCH (p:Photographer) WHERE p.tmp_area_id IS NOT NULL
MATCH (a:Area {id: p.tmp_area_id})
MERGE (p)-[:LOCATED_IN]->(a)
WITH p SET p.tmp_area_id = null;

// --- Equipment Rental → Areas ---
MATCH (e:EquipmentRental) WHERE e.tmp_area_id IS NOT NULL
MATCH (a:Area {id: e.tmp_area_id})
MERGE (e)-[:LOCATED_IN]->(a)
WITH e SET e.tmp_area_id = null;

// --- Equipment Rental → Cities ---
MATCH (e:EquipmentRental) WHERE e.tmp_city_id IS NOT NULL
MATCH (c:City {id: e.tmp_city_id})
MERGE (e)-[:LOCATED_IN]->(c)
WITH e SET e.tmp_city_id = null;

// --- Language Schools → Areas ---
MATCH (sc:LanguageSchool) WHERE sc.tmp_area_id IS NOT NULL
MATCH (a:Area {id: sc.tmp_area_id})
MERGE (sc)-[:LOCATED_IN]->(a)
WITH sc SET sc.tmp_area_id = null;

// --- Language Schools → Cities ---
MATCH (sc:LanguageSchool) WHERE sc.tmp_city_id IS NOT NULL
MATCH (c:City {id: sc.tmp_city_id})
MERGE (sc)-[:LOCATED_IN]->(c)
WITH sc SET sc.tmp_city_id = null;

// --- Volunteer Orgs → Cities ---
MATCH (vo:VolunteerOrg) WHERE vo.tmp_city_id IS NOT NULL
MATCH (c:City {id: vo.tmp_city_id})
MERGE (vo)-[:LOCATED_IN]->(c)
WITH vo SET vo.tmp_city_id = null;

// --- Scenic Flights → Operators (Airline or Helicopter) ---
MATCH (sf:ScenicFlight) WHERE sf.tmp_operator_id IS NOT NULL AND sf.tmp_operator_id STARTS WITH 'AL-'
MATCH (al:Airline {id: sf.tmp_operator_id})
MERGE (sf)-[:OPERATED_BY]->(al)
WITH sf SET sf.tmp_operator_id = null;

MATCH (sf:ScenicFlight) WHERE sf.tmp_operator_id IS NOT NULL AND sf.tmp_operator_id STARTS WITH 'HEL-'
MATCH (hel:HelicopterOperator {id: sf.tmp_operator_id})
MERGE (sf)-[:OPERATED_BY]->(hel)
WITH sf SET sf.tmp_operator_id = null;


// ================================================================
//  SECTION 10: GUIDE ↔ ACTIVITY LINKS
// ================================================================

// Mountaineering guides → high-altitude activities
MATCH (g:Guide {id:'GUI-ANG'}), (act:Activity) WHERE act.id IN ['ACT-EVE','ACT-AMAD','ACT-CHOYU','ACT-LHOT'] MERGE (g)-[:CAN_GUIDE]->(act);
MATCH (g:Guide {id:'GUI-NIM'}), (act:Activity) WHERE act.id IN ['ACT-EVE','ACT-ISLP','ACT-MERA'] MERGE (g)-[:CAN_GUIDE]->(act);
MATCH (g:Guide {id:'GUI-PAS'}), (act:Activity) WHERE act.id IN ['ACT-EVE','ACT-DHAU','ACT-MAN'] MERGE (g)-[:CAN_GUIDE]->(act);
MATCH (g:Guide {id:'GUI-LAK'}), (act:Activity) WHERE act.id IN ['ACT-ISLP','ACT-LOBE','ACT-YALA'] MERGE (g)-[:CAN_GUIDE]->(act);
MATCH (g:Guide {id:'GUI-PEM'}), (act:Activity) WHERE act.id IN ['ACT-EVE','ACT-EBC','ACT-ISLP'] MERGE (g)-[:CAN_GUIDE]->(act);

// Annapurna guides
MATCH (g:Guide {id:'GUI-KRS'}), (act:Activity) WHERE act.id IN ['ACT-ANC','ACT-ABC','ACT-MARD','ACT-POON'] MERGE (g)-[:CAN_GUIDE]->(act);
MATCH (g:Guide {id:'GUI-SAR'}), (act:Activity) WHERE act.id IN ['ACT-ABC','ACT-POON','ACT-MOHA'] MERGE (g)-[:CAN_GUIDE]->(act);
MATCH (g:Guide {id:'GUI-RJN'}), (act:Activity) WHERE act.id IN ['ACT-ANC','ACT-MAN','ACT-NFAN'] MERGE (g)-[:CAN_GUIDE]->(act);
MATCH (g:Guide {id:'GUI-TEN'}), (act:Activity) WHERE act.id IN ['ACT-UMS','ACT-TSUM','ACT-PIL-MUKT'] MERGE (g)-[:CAN_GUIDE]->(act);
MATCH (g:Guide {id:'GUI-DAW'}), (act:Activity) WHERE act.id IN ['ACT-ANC','ACT-MAN'] MERGE (g)-[:CAN_GUIDE]->(act);
MATCH (g:Guide {id:'GUI-RAM'}), (act:Activity) WHERE act.id IN ['ACT-ANC','ACT-UMS'] MERGE (g)-[:CAN_GUIDE]->(act);

// Langtang guides
MATCH (g:Guide {id:'GUI-TSR'}), (act:Activity) WHERE act.id IN ['ACT-LANG','ACT-GGSL','ACT-TAMT'] MERGE (g)-[:CAN_GUIDE]->(act);
MATCH (g:Guide {id:'GUI-SGY'}), (act:Activity) WHERE act.id IN ['ACT-LANG','ACT-HELM','ACT-GGSL'] MERGE (g)-[:CAN_GUIDE]->(act);

// Eastern Nepal guides
MATCH (g:Guide {id:'GUI-KMB'}), (act:Activity) WHERE act.id IN ['ACT-KBC','ACT-MKL','ACT-PIKE'] MERGE (g)-[:CAN_GUIDE]->(act);
MATCH (g:Guide {id:'GUI-PHR'}), (act:Activity) WHERE act.id IN ['ACT-3PAS','ACT-EBC','ACT-JIRI'] MERGE (g)-[:CAN_GUIDE]->(act);

// Western Nepal guides
MATCH (g:Guide {id:'GUI-DLL'}), (act:Activity) WHERE act.id IN ['ACT-DOL','ACT-RARA'] MERGE (g)-[:CAN_GUIDE]->(act);

// Wildlife guides
MATCH (g:Guide {id:'GUI-RAJ'}), (act:Activity) WHERE act.id IN ['ACT-CHT-SAF','ACT-ELEP','ACT-GHAR'] MERGE (g)-[:CAN_GUIDE]->(act);
MATCH (g:Guide {id:'GUI-SUN'}), (act:Activity) WHERE act.id IN ['ACT-BRD-SAF','ACT-KOSH'] MERGE (g)-[:CAN_GUIDE]->(act);

// Cultural guides
MATCH (g:Guide {id:'GUI-ANJ'}), (act:Activity) WHERE act.id IN ['ACT-HPHO','ACT-METL','ACT-HER-VAL'] MERGE (g)-[:CAN_GUIDE]->(act);
MATCH (g:Guide {id:'GUI-BDR'}), (act:Activity) WHERE act.id IN ['ACT-POTT','ACT-WOOD','ACT-KUMR'] MERGE (g)-[:CAN_GUIDE]->(act);
MATCH (g:Guide {id:'GUI-CUL'}), (act:Activity) WHERE act.id IN ['ACT-HER-VAL','ACT-COOK','ACT-ASON'] MERGE (g)-[:CAN_GUIDE]->(act);

// Pilgrimage guides
MATCH (g:Guide {id:'GUI-TIK'}), (act:Activity) WHERE act.id IN ['ACT-LBCR','ACT-JNKP','ACT-PIL-MUKT'] MERGE (g)-[:CAN_GUIDE]->(act);
MATCH (g:Guide {id:'GUI-KUS'}), (act:Activity) WHERE act.id IN ['ACT-NAMO','ACT-LBCR','ACT-THNG'] MERGE (g)-[:CAN_GUIDE]->(act);


// ================================================================
//  SECTION 11: GUIDE ↔ TRAVEL AGENCY LINKS
// ================================================================

// Mountaineering guides work with expedition agencies
MATCH (g:Guide) WHERE g.id IN ['GUI-ANG','GUI-NIM','GUI-PAS','GUI-PEM']
MATCH (ta:TravelAgency) WHERE ta.id IN ['TA-EVT','TA-HG','TA-MNT','TA-KHU']
MERGE (g)-[:WORKS_WITH]->(ta);

// Annapurna guides with Pokhara agencies
MATCH (g:Guide) WHERE g.id IN ['GUI-KRS','GUI-SAR','GUI-RJN']
MATCH (ta:TravelAgency) WHERE ta.id IN ['TA-ANM','TA-THR']
MERGE (g)-[:WORKS_WITH]->(ta);

// Wildlife guides with safari agencies
MATCH (g:Guide {id:'GUI-RAJ'}), (ta:TravelAgency) WHERE ta.id IN ['TA-CHW','TA-JUN'] MERGE (g)-[:WORKS_WITH]->(ta);
MATCH (g:Guide {id:'GUI-SUN'}), (ta:TravelAgency) WHERE ta.id IN ['TA-BRD'] MERGE (g)-[:WORKS_WITH]->(ta);


// ================================================================
//  SECTION 12: TRAVEL AGENCY ↔ ACTIVITY LINKS
// ================================================================

MATCH (ta:TravelAgency {id:'TA-INT'}), (act:Activity) WHERE act.id IN ['ACT-EBC','ACT-ANC','ACT-CHT-SAF'] MERGE (ta)-[:OFFERS]->(act);
MATCH (ta:TravelAgency {id:'TA-GWT'}), (act:Activity) WHERE act.id IN ['ACT-EBC','ACT-ABC','ACT-ANC'] MERGE (ta)-[:OFFERS]->(act);
MATCH (ta:TravelAgency {id:'TA-EVT'}), (act:Activity) WHERE act.id IN ['ACT-EVE','ACT-AMAD','ACT-CHOYU','ACT-LHOT','ACT-DHAU'] MERGE (ta)-[:OFFERS]->(act);
MATCH (ta:TravelAgency {id:'TA-ANM'}), (act:Activity) WHERE act.id IN ['ACT-ABC','ACT-ANC','ACT-MARD','ACT-POON'] MERGE (ta)-[:OFFERS]->(act);
MATCH (ta:TravelAgency {id:'TA-FLY'}), (act:Activity) WHERE act.id IN ['ACT-PARA','ACT-ULTR'] MERGE (ta)-[:OFFERS]->(act);
MATCH (ta:TravelAgency {id:'TA-PKA'}), (act:Activity) WHERE act.id IN ['ACT-RAFT-TR','ACT-CANY','ACT-ZIP','ACT-KAYP'] MERGE (ta)-[:OFFERS]->(act);
MATCH (ta:TravelAgency {id:'TA-CHW'}), (act:Activity) WHERE act.id IN ['ACT-CHT-SAF','ACT-ELEP','ACT-GHAR'] MERGE (ta)-[:OFFERS]->(act);
MATCH (ta:TravelAgency {id:'TA-KHU'}), (act:Activity) WHERE act.id IN ['ACT-EBC','ACT-3PAS','ACT-ISLP','ACT-MERA'] MERGE (ta)-[:OFFERS]->(act);
MATCH (ta:TravelAgency {id:'TA-MUS'}), (act:Activity) WHERE act.id IN ['ACT-UMS','ACT-PIL-MUKT'] MERGE (ta)-[:OFFERS]->(act);
MATCH (ta:TravelAgency {id:'TA-LUM'}), (act:Activity) WHERE act.id IN ['ACT-LBCR'] MERGE (ta)-[:OFFERS]->(act);
MATCH (ta:TravelAgency {id:'TA-JNK'}), (act:Activity) WHERE act.id IN ['ACT-JNKP'] MERGE (ta)-[:OFFERS]->(act);
MATCH (ta:TravelAgency {id:'TA-BWN'}), (act:Activity) WHERE act.id IN ['ACT-MTB-PK','ACT-MTBK'] MERGE (ta)-[:OFFERS]->(act);
MATCH (ta:TravelAgency {id:'TA-BRD'}), (act:Activity) WHERE act.id IN ['ACT-BRD-SAF'] MERGE (ta)-[:OFFERS]->(act);
MATCH (ta:TravelAgency {id:'TA-THR'}), (act:Activity) WHERE act.id IN ['ACT-ABC','ACT-POON','ACT-MOHA'] MERGE (ta)-[:OFFERS]->(act);
MATCH (ta:TravelAgency {id:'TA-HG'}),  (act:Activity) WHERE act.id IN ['ACT-EBC','ACT-ANC','ACT-MAN','ACT-ISLP'] MERGE (ta)-[:OFFERS]->(act);
MATCH (ta:TravelAgency {id:'TA-EKO'}), (act:Activity) WHERE act.id IN ['ACT-TAMT','ACT-HELM','ACT-PIKE'] MERGE (ta)-[:OFFERS]->(act);


// ================================================================
//  SECTION 13: PORTER ↔ TREK ACTIVITY LINKS
// ================================================================

// Khumbu porters
MATCH (p:Porter) WHERE p.id IN ['POR-ANG','POR-PAS','POR-TSH','POR-TEN','POR-MIN']
MATCH (act:Activity) WHERE act.id IN ['ACT-EBC','ACT-3PAS','ACT-JIRI']
MERGE (p)-[:AVAILABLE_FOR]->(act);

// Annapurna porters
MATCH (p:Porter) WHERE p.id IN ['POR-GOM','POR-KAL','POR-RAJ','POR-BIR']
MATCH (act:Activity) WHERE act.id IN ['ACT-ANC','ACT-ABC','ACT-MARD','ACT-POON']
MERGE (p)-[:AVAILABLE_FOR]->(act);

// Langtang porters
MATCH (p:Porter) WHERE p.id IN ['POR-LAM','POR-PEM']
MATCH (act:Activity) WHERE act.id IN ['ACT-LANG','ACT-TAMT','ACT-HELM','ACT-GGSL']
MERGE (p)-[:AVAILABLE_FOR]->(act);

// Manaslu porters
MATCH (p:Porter) WHERE p.id IN ['POR-SOL','POR-DOR']
MATCH (act:Activity) WHERE act.id IN ['ACT-MAN','ACT-TSUM','ACT-NFAN']
MERGE (p)-[:AVAILABLE_FOR]->(act);

// Mustang porter
MATCH (p:Porter {id:'POR-TIB'}), (act:Activity) WHERE act.id IN ['ACT-UMS','ACT-PIL-MUKT']
MERGE (p)-[:AVAILABLE_FOR]->(act);

// Eastern Nepal porters
MATCH (p:Porter) WHERE p.id IN ['POR-KIR','POR-DIL']
MATCH (act:Activity) WHERE act.id IN ['ACT-KBC','ACT-MKL']
MERGE (p)-[:AVAILABLE_FOR]->(act);

// Western Nepal porters
MATCH (p:Porter) WHERE p.id IN ['POR-BHD','POR-JNG']
MATCH (act:Activity) WHERE act.id IN ['ACT-DOL','ACT-RARA']
MERGE (p)-[:AVAILABLE_FOR]->(act);


// ================================================================
//  SECTION 14: EQUIPMENT ↔ ACTIVITY LINKS
// ================================================================

// Trekking gear shops serve trekkers
MATCH (e:EquipmentRental) WHERE e.id IN ['EQR-SHN','EQR-TRK','EQR-PKR','EQR-NMC']
MATCH (act:Activity) WHERE act.category = 'Trekking'
MERGE (e)-[:PROVIDES_GEAR_FOR]->(act);

// Mountaineering gear
MATCH (e:EquipmentRental {id:'EQR-HME'})
MATCH (act:Activity) WHERE act.category IN ['PeakClimbing','Mountaineering']
MERGE (e)-[:PROVIDES_GEAR_FOR]->(act);

// MTB gear
MATCH (e:EquipmentRental {id:'EQR-MTB'})
MATCH (act:Activity) WHERE act.id IN ['ACT-MTB-PK','ACT-MTBK']
MERGE (e)-[:PROVIDES_GEAR_FOR]->(act);

// Rafting gear
MATCH (e:EquipmentRental {id:'EQR-RAT'})
MATCH (act:Activity) WHERE act.category = 'Adventure' AND act.name CONTAINS 'Raft'
MERGE (e)-[:PROVIDES_GEAR_FOR]->(act);


// ================================================================
//  SECTION 15: LIFECYCLE STAGE BINDINGS
// ================================================================

// Service providers → STG-PRE (pre-arrival planning)
MATCH (ta:TravelAgency), (stg:LifecycleStage {id:'STG-PRE'})
MERGE (ta)-[:RELEVANT_TO_STAGE]->(stg);

// Equipment → STG-ARR (arrival stage — gear up)
MATCH (e:EquipmentRental), (stg:LifecycleStage {id:'STG-ARR'})
MERGE (e)-[:RELEVANT_TO_STAGE]->(stg);

// Guides & Porters → STG-ACT (activity stage)
MATCH (g:Guide), (stg:LifecycleStage {id:'STG-ACT'})
MERGE (g)-[:RELEVANT_TO_STAGE]->(stg);

MATCH (p:Porter), (stg:LifecycleStage {id:'STG-ACT'})
MERGE (p)-[:RELEVANT_TO_STAGE]->(stg);

// Schools → STG-ACT
MATCH (sc:LanguageSchool), (stg:LifecycleStage {id:'STG-ACT'})
MERGE (sc)-[:RELEVANT_TO_STAGE]->(stg);

// Volunteer orgs → STG-ACT
MATCH (vo:VolunteerOrg), (stg:LifecycleStage {id:'STG-ACT'})
MERGE (vo)-[:RELEVANT_TO_STAGE]->(stg);

// Photographers → STG-ACT
MATCH (p:Photographer), (stg:LifecycleStage {id:'STG-ACT'})
MERGE (p)-[:RELEVANT_TO_STAGE]->(stg);

// Scenic flights → STG-ACT
MATCH (sf:ScenicFlight), (stg:LifecycleStage {id:'STG-ACT'})
MERGE (sf)-[:RELEVANT_TO_STAGE]->(stg);


// ================================================================
//  SUMMARY
// ================================================================
MATCH (ta:TravelAgency) WITH count(ta) AS agencies
MATCH (g:Guide)         WITH agencies, count(g) AS guides
MATCH (p:Porter)        WITH agencies, guides, count(p) AS porters
MATCH (ph:Photographer) WITH agencies, guides, porters, count(ph) AS photographers
MATCH (e:EquipmentRental) WITH agencies, guides, porters, photographers, count(e) AS equip_shops
MATCH (sc:LanguageSchool) WITH agencies, guides, porters, photographers, equip_shops, count(sc) AS schools
MATCH (vo:VolunteerOrg)  WITH agencies, guides, porters, photographers, equip_shops, schools, count(vo) AS vol_orgs
MATCH (sf:ScenicFlight)  WITH agencies, guides, porters, photographers, equip_shops, schools, vol_orgs, count(sf) AS flights
RETURN
  "12_service_providers loaded" AS status,
  agencies, guides, porters, photographers, equip_shops, schools, vol_orgs, flights,
  agencies + guides + porters + photographers + equip_shops + schools + vol_orgs + flights AS total_service_nodes;
