// =============================================================
// 17_local_services.cypher — Phase 10: Local Services & Remaining Gaps
// Adds ~75+ new nodes:
//   - 8  Laundry Services
//   - 10 Spa & Wellness Centers
//   - 10 Shopping Zones
//   - 6  Photography Services
//   - 8  Coworking Spaces
//   - 8  Postal / Courier Services
//   - 4  Translation Services
//   - 3  Pet Care Services
//   - 4  Childcare / Family Services
//   - Full relationship wiring
// All MERGE-based, idempotent.
// =============================================================


// ============ SCHEMA ============
CREATE CONSTRAINT laundryservice_id    IF NOT EXISTS FOR (n:LaundryService)     REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT spawellness_id       IF NOT EXISTS FOR (n:SpaWellness)        REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT shoppingzone_id      IF NOT EXISTS FOR (n:ShoppingZone)       REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT photographyservice_id IF NOT EXISTS FOR (n:PhotographyService) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT coworkingspace_id    IF NOT EXISTS FOR (n:CoworkingSpace)     REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT postalservice_id     IF NOT EXISTS FOR (n:PostalService)      REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT translationservice_id IF NOT EXISTS FOR (n:TranslationService) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT petcareservice_id    IF NOT EXISTS FOR (n:PetCareService)     REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT childcareservice_id  IF NOT EXISTS FOR (n:ChildcareService)   REQUIRE n.id IS UNIQUE;


// ================================================================
//  SECTION 1: LAUNDRY SERVICES (8)
// ================================================================

UNWIND [
  {id:'LND-THA1', name:'Thamel Express Laundry',          city_id:'CT-KTM', area_id:'A-THAM',
   turnaround_hours:6, price_per_kg_npr:150, has_ironing:true, has_dry_clean:true,
   coords:point({latitude:27.7152,longitude:85.3118}),
   note:'Same-day service if dropped before 10AM. Popular with trekkers returning from EBC'},
  {id:'LND-THA2', name:'Clean Trek Laundry Thamel',       city_id:'CT-KTM', area_id:'A-THAM',
   turnaround_hours:4, price_per_kg_npr:180, has_ironing:true, has_dry_clean:false,
   coords:point({latitude:27.7148,longitude:85.3125}),
   note:'Express 4-hour service. Specializes in trekking gear — sleeping bag cleaning available'},
  {id:'LND-BOU',  name:'Boudhanath Laundry',              city_id:'CT-KTM', area_id:'A-BOUD',
   turnaround_hours:12, price_per_kg_npr:120, has_ironing:true, has_dry_clean:false,
   coords:point({latitude:27.7212,longitude:85.3618})},
  {id:'LND-LKS1', name:'Lakeside Laundry Pokhara',        city_id:'CT-POK', area_id:'A-LKSD',
   turnaround_hours:8, price_per_kg_npr:130, has_ironing:true, has_dry_clean:false,
   coords:point({latitude:28.2090,longitude:83.9558}),
   note:'Drop off before trek, pick up after. Storage available'},
  {id:'LND-LKS2', name:'Quick Wash Lakeside',             city_id:'CT-POK', area_id:'A-LKSD',
   turnaround_hours:4, price_per_kg_npr:200, has_ironing:true, has_dry_clean:true,
   coords:point({latitude:28.2095,longitude:83.9555})},
  {id:'LND-NMC',  name:'Namche Bazaar Laundry',           city_id:'CT-NMC', area_id:'A-KHMB',
   turnaround_hours:24, price_per_kg_npr:400, has_ironing:false, has_dry_clean:false,
   coords:point({latitude:27.8058,longitude:86.7108}),
   note:'Most expensive laundry in Nepal — cold water only, air dry. Limited capacity in peak season'},
  {id:'LND-SWR',  name:'Sauraha Laundry Service',         city_id:'CT-SWR',
   turnaround_hours:12, price_per_kg_npr:100, has_ironing:true, has_dry_clean:false,
   coords:point({latitude:27.5832,longitude:84.4960})},
  {id:'LND-PAT',  name:'Patan Laundry & Dry Clean',       city_id:'CT-PAT',
   turnaround_hours:24, price_per_kg_npr:100, has_ironing:true, has_dry_clean:true,
   coords:point({latitude:27.6705,longitude:85.3248})}
] AS l MERGE (ls:LaundryService {id:l.id})
SET ls.name=l.name, ls.turnaround_hours=l.turnaround_hours,
    ls.price_per_kg_npr=l.price_per_kg_npr,
    ls.has_ironing=l.has_ironing, ls.has_dry_clean=l.has_dry_clean,
    ls.coords=l.coords, ls.note=l.note,
    ls.tmp_city_id=l.city_id, ls.tmp_area_id=l.area_id;


// ================================================================
//  SECTION 2: SPA & WELLNESS (10)
// ================================================================

UNWIND [
  // Kathmandu
  {id:'SPA-THA1', name:'Thamel Spa & Wellness Center',     city_id:'CT-KTM', area_id:'A-THAM',
   services:['Thai Massage','Swedish Massage','Hot Stone','Facial','Foot Reflexology'],
   price_range:'$$', reservation_required:false,
   coords:point({latitude:27.7155,longitude:85.3120}),
   note:'Walk-ins welcome. Post-trek massage popular with trekkers'},
  {id:'SPA-THA2', name:'Himalayan Healing Spa',            city_id:'CT-KTM', area_id:'A-THAM',
   services:['Ayurveda','Panchakarma','Herbal Steam','Shirodhara','Yoga'],
   price_range:'$$$', reservation_required:true,
   coords:point({latitude:27.7148,longitude:85.3115}),
   note:'Traditional Ayurvedic center. Multi-day Panchakarma packages available'},
  {id:'SPA-BOU',  name:'Boudha Peace Spa',                 city_id:'CT-KTM', area_id:'A-BOUD',
   services:['Tibetan Massage','Singing Bowl Therapy','Meditation','Foot Bath'],
   price_range:'$$', reservation_required:false,
   coords:point({latitude:27.7220,longitude:85.3625}),
   note:'Tibetan healing traditions near Boudhanath Stupa'},
  {id:'SPA-DWR',  name:'Dwarika Hotel Pancha Kosha Spa',   city_id:'CT-KTM',
   services:['Ayurveda','Yoga','Meditation','Panchakarma','Pool','Steam','Jacuzzi'],
   price_range:'$$$$', reservation_required:true,
   coords:point({latitude:27.6830,longitude:85.3470}),
   note:'Luxury heritage spa — one of the finest in Nepal. Full-day retreat packages'},
  {id:'SPA-PAT',  name:'Patan Ayurveda Center',            city_id:'CT-PAT',
   services:['Ayurveda','Herbal Treatments','Yoga','Meditation'],
   price_range:'$$', reservation_required:true,
   coords:point({latitude:27.6710,longitude:85.3255})},

  // Pokhara
  {id:'SPA-LKS1', name:'Lakeside Spa & Massage',           city_id:'CT-POK', area_id:'A-LKSD',
   services:['Thai Massage','Swedish Massage','Hot Stone','Aromatherapy'],
   price_range:'$$', reservation_required:false,
   coords:point({latitude:28.2093,longitude:83.9558}),
   note:'Popular post-trek spot. 90-min deep tissue for NPR 3000'},
  {id:'SPA-LKS2', name:'Pokhara Yoga & Healing Center',    city_id:'CT-POK', area_id:'A-LKSD',
   services:['Yoga Classes','Meditation Retreat','Reiki','Sound Healing','Acupuncture'],
   price_range:'$$', reservation_required:true,
   coords:point({latitude:28.2098,longitude:83.9552}),
   note:'Multi-day yoga retreats with lake views. Teacher training courses available'},

  // Chitwan
  {id:'SPA-SWR',  name:'Chitwan Resort Spa',               city_id:'CT-SWR',
   services:['Thai Massage','Herbal Bath','Tharu Traditional Massage'],
   price_range:'$$', reservation_required:false,
   coords:point({latitude:27.5835,longitude:84.4968}),
   note:'Tharu traditional massage unique to Chitwan — uses local herbs'},

  // Nagarkot
  {id:'SPA-NAG',  name:'Club Himalaya Spa Nagarkot',       city_id:'CT-NAG',
   services:['Himalayan Salt Stone','Hot Tub','Sauna','Swedish Massage','Aromatherapy'],
   price_range:'$$$', reservation_required:true,
   coords:point({latitude:27.7160,longitude:85.5210}),
   note:'Mountain view spa — sunrise massage packages'},

  // Lumbini
  {id:'SPA-LUM',  name:'Lumbini Meditation & Wellness',    city_id:'CT-LUM',
   services:['Meditation','Yoga','Vipassana Retreat','Ayurveda Consultation'],
   price_range:'$', reservation_required:true,
   coords:point({latitude:27.4835,longitude:83.2765}),
   note:'Buddhist meditation retreats in the birthplace of Buddha. Free 10-day Vipassana courses'}
] AS s MERGE (sp:SpaWellness {id:s.id})
SET sp.name=s.name, sp.services=s.services,
    sp.price_range=s.price_range, sp.reservation_required=s.reservation_required,
    sp.coords=s.coords, sp.note=s.note,
    sp.tmp_city_id=s.city_id, sp.tmp_area_id=s.area_id;


// ================================================================
//  SECTION 3: SHOPPING ZONES (10)
// ================================================================

UNWIND [
  // Kathmandu
  {id:'SHZ-ASAN',  name:'Asan Market',                    city_id:'CT-KTM',
   specialty:['Spices','Local Produce','Dried Goods','Traditional Snacks','Incense'],
   best_for:['Local atmosphere','Spice shopping','Street photography','Food culture'],
   coords:point({latitude:27.7080,longitude:85.3120}),
   note:'Oldest trading square in Kathmandu. Best for authentic spice shopping. Crowded but vibrant'},
  {id:'SHZ-NWRD',  name:'New Road Shopping Area',         city_id:'CT-KTM',
   specialty:['Electronics','Clothing','Gold & Jewelry','Department Stores'],
   best_for:['Electronics','Local fashion','Jewelry'],
   coords:point({latitude:27.7030,longitude:85.3130}),
   note:'Main commercial strip. Good for electronics and local brand clothing'},
  {id:'SHZ-THAM',  name:'Thamel Shopping District',       city_id:'CT-KTM', area_id:'A-THAM',
   specialty:['Trekking Gear','Souvenirs','Handicrafts','Pashmina','Singing Bowls','Thangka Paintings','T-shirts'],
   best_for:['Trekking gear (real & fake)','Souvenirs','Bargain shopping','Pashmina shawls'],
   coords:point({latitude:27.7152,longitude:85.3118}),
   note:'Bargaining expected — start at 50% of asking price. Beware fake North Face gear'},
  {id:'SHZ-PAT',   name:'Patan Handicraft District',      city_id:'CT-PAT',
   specialty:['Metal Crafts','Woodcarving','Thangka Painting','Paubha Art','Brass Statues'],
   best_for:['Authentic Newari crafts','Fine art','Metal statuary','Traditional woodwork'],
   coords:point({latitude:27.6715,longitude:85.3255}),
   note:'Higher quality and higher prices than Thamel. Artists\' workshops open to visitors'},
  {id:'SHZ-BOUD',  name:'Boudhanath Souvenir Market',     city_id:'CT-KTM', area_id:'A-BOUD',
   specialty:['Tibetan Artifacts','Prayer Flags','Singing Bowls','Tibetan Jewelry','Incense','Buddhist Art'],
   best_for:['Tibetan souvenirs','Buddhist artifacts','Prayer wheels','Monastery gifts'],
   coords:point({latitude:27.7218,longitude:85.3622}),
   note:'Authentic Tibetan goods from refugee artisans. Fixed-price shops near the stupa'},

  // Bhaktapur
  {id:'SHZ-BKT',   name:'Bhaktapur Pottery Square',       city_id:'CT-BKT',
   specialty:['Pottery','Ceramics','Traditional Clay Work','Souvenir Pottery'],
   best_for:['Pottery demonstrations','Handmade ceramics','Photography'],
   coords:point({latitude:27.6740,longitude:85.4300}),
   note:'Watch potters work in the open square. Buy directly from makers — best prices'},

  // Pokhara
  {id:'SHZ-LKS',   name:'Lakeside Shopping Strip',        city_id:'CT-POK', area_id:'A-LKSD',
   specialty:['Trekking Gear','Souvenirs','Clothing','Jewelry','Coffee','Books'],
   best_for:['Pre-trek gear','Post-trek souvenirs','Secondhand books','Coffee beans'],
   coords:point({latitude:28.2095,longitude:83.9558}),
   note:'Similar to Thamel but more relaxed. Good secondhand bookshops'},

  // Border shopping
  {id:'SHZ-BHW',   name:'Bhairahawa Bazaar',              city_id:'CT-BHW',
   specialty:['Indian Goods','Textiles','Electronics','Cross-border Trade'],
   best_for:['Indian products at Nepal prices','Textiles','Wholesale'],
   coords:point({latitude:27.5055,longitude:83.4510}),
   note:'Close to Belahiya border — Indian goods at competitive prices'},

  // Chitwan
  {id:'SHZ-SWR',   name:'Sauraha Craft Market',           city_id:'CT-SWR',
   specialty:['Tharu Handicrafts','Wildlife Art','Wooden Carvings','Local Honey'],
   best_for:['Tharu traditional crafts','Wildlife souvenirs','Local honey'],
   coords:point({latitude:27.5832,longitude:84.4965}),
   note:'Community-run craft shops. Proceeds support Tharu artisans'},

  // Lumbini
  {id:'SHZ-LUM',   name:'Lumbini Pilgrimage Market',      city_id:'CT-LUM',
   specialty:['Buddhist Artifacts','Prayer Beads','Incense','Religious Books','Miniature Stupas'],
   best_for:['Buddhist souvenirs','Pilgrimage items','Religious texts'],
   coords:point({latitude:27.4830,longitude:83.2760}),
   note:'Small market near main gate. Most items sourced from India and China'}
] AS sz MERGE (s:ShoppingZone {id:sz.id})
SET s:Area,
    s.name=sz.name, s.specialty=sz.specialty, s.best_for=sz.best_for,
    s.coords=sz.coords, s.note=sz.note,
    s.tmp_city_id=sz.city_id, s.tmp_area_id=sz.area_id;


// ================================================================
//  SECTION 4: PHOTOGRAPHY SERVICES (6)
// ================================================================

UNWIND [
  {id:'PHS-DRN1', name:'Nepal Drone Photography',          city_id:'CT-KTM', area_id:'A-THAM',
   services:['Aerial Photography','Drone Video','Wedding Shoots','Real Estate'],
   price_usd:150, price_unit:'per session (2hr)',
   coords:point({latitude:27.7148,longitude:85.3118}),
   note:'Licensed drone operator. Handles PMT-DRN permit process for clients'},
  {id:'PHS-TRK1', name:'Trek Photography Guide — EBC',     city_id:'CT-KTM',
   services:['Trek Photography','Landscape Coaching','Night Sky','Time-lapse','Editing Workshops'],
   price_usd:80, price_unit:'per day',
   note:'Accompanies EBC/ABC treks. Provides camera settings guidance + golden hour planning'},
  {id:'PHS-TRK2', name:'Annapurna Photography Tours',      city_id:'CT-POK', area_id:'A-LKSD',
   services:['Trek Photography','Portrait Sessions','Cultural Photography','Sunrise Shoots'],
   price_usd:70, price_unit:'per day',
   coords:point({latitude:28.2095,longitude:83.9555}),
   note:'Specializes in Poon Hill sunrise and Annapurna panoramas'},
  {id:'PHS-HER',  name:'Heritage Photography Walks',       city_id:'CT-KTM',
   services:['Heritage Walking Tour','Temple Photography','Street Photography','Photo Editing'],
   price_usd:50, price_unit:'per half-day',
   coords:point({latitude:27.7040,longitude:85.3075}),
   note:'Guided walks through Kathmandu, Patan, and Bhaktapur Durbar Squares with pro tips'},
  {id:'PHS-WLD',  name:'Wildlife Photography Guide Chitwan', city_id:'CT-SWR',
   services:['Wildlife Photography','Bird Photography','Hide Sessions','Safari Photo Tours'],
   price_usd:100, price_unit:'per day',
   coords:point({latitude:27.5830,longitude:84.4960}),
   note:'Knows best tiger sighting spots and bird hides. Brings portable hides'},
  {id:'PHS-EVT',  name:'Kathmandu Event Photographer',     city_id:'CT-KTM',
   services:['Festival Documentation','Event Photography','Portrait Sessions','Corporate'],
   price_usd:200, price_unit:'per event',
   coords:point({latitude:27.7120,longitude:85.3140}),
   note:'Captures festival moments — Holi, Dashain, Tihar, Indra Jatra'}
] AS ps MERGE (p:PhotographyService {id:ps.id})
SET p.name=ps.name, p.services=ps.services,
    p.price_usd=ps.price_usd, p.price_unit=ps.price_unit,
    p.coords=ps.coords, p.note=ps.note,
    p.tmp_city_id=ps.city_id, p.tmp_area_id=ps.area_id;


// ================================================================
//  SECTION 5: COWORKING SPACES (8)
// ================================================================

UNWIND [
  // Kathmandu
  {id:'CWK-IHK', name:'Impact Hub Kathmandu',              city_id:'CT-KTM',
   day_pass_usd:10, monthly_usd:100, has_meeting_rooms:true,
   internet_speed_mbps:50, amenities:['Coffee','Printing','Locker','Events','Mentorship'],
   coords:point({latitude:27.7130,longitude:85.3180}),
   note:'Largest coworking in Nepal. Regular startup events and networking'},
  {id:'CWK-BIK', name:'Bikalpa Art Center & Coworking',    city_id:'CT-KTM',
   day_pass_usd:7, monthly_usd:70, has_meeting_rooms:true,
   internet_speed_mbps:30, amenities:['Coffee','Art Gallery','Events','Workshops'],
   coords:point({latitude:27.7100,longitude:85.3190}),
   note:'Creative coworking space with art exhibitions. Great for designers and writers'},
  {id:'CWK-YAL', name:'Yala Coworking',                    city_id:'CT-PAT',
   day_pass_usd:8, monthly_usd:80, has_meeting_rooms:true,
   internet_speed_mbps:40, amenities:['Coffee','Printing','Standing Desks','Terrace'],
   coords:point({latitude:27.6710,longitude:85.3250}),
   note:'Quiet Patan location with rooftop terrace. Heritage building ambiance'},
  {id:'CWK-DIG', name:'Digital Nomad Hub Thamel',          city_id:'CT-KTM', area_id:'A-THAM',
   day_pass_usd:6, monthly_usd:60, has_meeting_rooms:false,
   internet_speed_mbps:50, amenities:['Coffee','Snacks','Phone Booths','24hr Access'],
   coords:point({latitude:27.7155,longitude:85.3122}),
   note:'24/7 access. Most popular with digital nomads — social atmosphere'},
  {id:'CWK-KNG', name:'King\'s College Innovation Center',  city_id:'CT-KTM',
   day_pass_usd:5, monthly_usd:50, has_meeting_rooms:true,
   internet_speed_mbps:30, amenities:['Coffee','Library','Seminar Room'],
   coords:point({latitude:27.7080,longitude:85.3210})},

  // Pokhara
  {id:'CWK-PKR1', name:'Pokhara Coworking Hub',            city_id:'CT-POK', area_id:'A-LKSD',
   day_pass_usd:5, monthly_usd:50, has_meeting_rooms:true,
   internet_speed_mbps:30, amenities:['Coffee','Lake View','Terrace','Lounge'],
   coords:point({latitude:28.2095,longitude:83.9555}),
   note:'Lake views while you work. Popular with long-stay travelers'},
  {id:'CWK-PKR2', name:'Nomad Station Pokhara',            city_id:'CT-POK',
   day_pass_usd:4, monthly_usd:40, has_meeting_rooms:false,
   internet_speed_mbps:25, amenities:['Coffee','Printing','Garden'],
   coords:point({latitude:28.2120,longitude:83.9870}),
   note:'Budget-friendly option away from tourist strip. Quiet environment'},

  // Bhaktapur
  {id:'CWK-BKT', name:'Bhaktapur Heritage Coworking',      city_id:'CT-BKT',
   day_pass_usd:4, monthly_usd:40, has_meeting_rooms:true,
   internet_speed_mbps:20, amenities:['Coffee','Heritage Building','Courtyard','Library'],
   coords:point({latitude:27.6720,longitude:85.4280}),
   note:'Work in a restored Newari building. Peaceful alternative to Kathmandu'}
] AS c MERGE (cw:CoworkingSpace {id:c.id})
SET cw.name=c.name, cw.day_pass_usd=c.day_pass_usd, cw.monthly_usd=c.monthly_usd,
    cw.has_meeting_rooms=c.has_meeting_rooms,
    cw.internet_speed_mbps=c.internet_speed_mbps,
    cw.amenities=c.amenities, cw.coords=c.coords, cw.note=c.note,
    cw.tmp_city_id=c.city_id, cw.tmp_area_id=c.area_id;


// ================================================================
//  SECTION 6: POSTAL / COURIER SERVICES (8)
// ================================================================

UNWIND [
  // Government post offices
  {id:'POST-GPO', name:'General Post Office Kathmandu',     city_id:'CT-KTM',
   operator:'Nepal Post', services:['domestic','international','registered','EMS','stamps','philatelic'],
   has_packing:false, estimated_days_intl:14,
   coords:point({latitude:27.7040,longitude:85.3140}),
   note:'Send postcards from Sundhara GPO. Philatelic counter for stamp collectors'},
  {id:'POST-THA', name:'Thamel Post Office',                city_id:'CT-KTM', area_id:'A-THAM',
   operator:'Nepal Post', services:['domestic','international','registered','postcards'],
   has_packing:false, estimated_days_intl:14,
   coords:point({latitude:27.7150,longitude:85.3120})},
  {id:'POST-PKR', name:'Pokhara Main Post Office',          city_id:'CT-POK',
   operator:'Nepal Post', services:['domestic','international','registered','EMS'],
   has_packing:false, estimated_days_intl:14,
   coords:point({latitude:28.2150,longitude:83.9870})},

  // International couriers
  {id:'POST-DHL', name:'DHL Express Kathmandu',             city_id:'CT-KTM',
   operator:'DHL', services:['international','express','tracking','door_to_door','heavy_cargo'],
   has_packing:true, estimated_days_intl:5,
   coords:point({latitude:27.7020,longitude:85.3200}),
   note:'Best option for shipping trekking gear home. Packing service available. Customs clearance assistance'},
  {id:'POST-FDX', name:'FedEx Nepal',                       city_id:'CT-KTM',
   operator:'FedEx', services:['international','express','tracking','door_to_door'],
   has_packing:true, estimated_days_intl:5,
   coords:point({latitude:27.6950,longitude:85.3300}),
   note:'Document and parcel express. More expensive than DHL for heavy items'},
  {id:'POST-UPS', name:'UPS Nepal (via Agent)',              city_id:'CT-KTM',
   operator:'UPS', services:['international','express','tracking'],
   has_packing:false, estimated_days_intl:7,
   coords:point({latitude:27.7010,longitude:85.3190}),
   note:'Agent-based, not direct office. Limited hours'},

  // Thamel gear shipping specialist
  {id:'POST-GEAR', name:'Thamel Gear Ship Home',            city_id:'CT-KTM', area_id:'A-THAM',
   operator:'Independent', services:['international','packing','gear_shipping','excess_baggage'],
   has_packing:true, estimated_days_intl:21,
   coords:point({latitude:27.7152,longitude:85.3122}),
   note:'Specializes in shipping trekking/climbing gear via sea freight. Cheapest option for heavy items. ~$8-15/kg to USA/Europe'},

  // Pokhara courier
  {id:'POST-PKR-DHL', name:'DHL Pokhara Agent',             city_id:'CT-POK',
   operator:'DHL', services:['international','express','tracking'],
   has_packing:false, estimated_days_intl:6,
   coords:point({latitude:28.2160,longitude:83.9880}),
   note:'Agent office — drop off only, limited packing services'}
] AS ps MERGE (p:PostalService {id:ps.id})
SET p.name=ps.name, p.operator=ps.operator, p.services=ps.services,
    p.has_packing=ps.has_packing, p.estimated_days_intl=ps.estimated_days_intl,
    p.coords=ps.coords, p.note=ps.note,
    p.tmp_city_id=ps.city_id, p.tmp_area_id=ps.area_id;


// ================================================================
//  SECTION 7: TRANSLATION SERVICES (4)
// ================================================================

UNWIND [
  {id:'TRN-KTM1', name:'Nepal Translation Services',       city_id:'CT-KTM',
   languages:['EN','NP','HI','ZH','JP','KR','FR','DE','ES','RU','TIB'],
   hourly_rate_usd:15, services:['Document Translation','Interpretation','Legal Translation','Notarization'],
   coords:point({latitude:27.7120,longitude:85.3180}),
   note:'Government-certified translations for legal/visa documents'},
  {id:'TRN-KTM2', name:'Thamel Tourist Translation Desk',  city_id:'CT-KTM', area_id:'A-THAM',
   languages:['EN','NP','HI','ZH','JP','KR','FR'],
   hourly_rate_usd:10, services:['Interpretation','Tour Guide Translation','Phone Translation'],
   coords:point({latitude:27.7150,longitude:85.3118}),
   note:'Walk-in translation assistance for tourists. Helps with police reports, hospital visits'},
  {id:'TRN-PKR', name:'Pokhara Language Assistance',        city_id:'CT-POK',
   languages:['EN','NP','HI','FR','DE','HE'],
   hourly_rate_usd:12, services:['Interpretation','Document Translation','Tour Guide Translation'],
   coords:point({latitude:28.2095,longitude:83.9560}),
   note:'Hebrew included due to large Israeli trekker community'},
  {id:'TRN-LEG', name:'Legal Translation Nepal',            city_id:'CT-KTM',
   languages:['EN','NP','HI','ZH','JP'],
   hourly_rate_usd:25, services:['Legal Translation','Court Interpretation','Notarization','Apostille Assistance'],
   coords:point({latitude:27.6920,longitude:85.3410}),
   note:'Near Dept. of Immigration. Specializes in visa/legal paperwork translation'}
] AS t MERGE (ts:TranslationService {id:t.id})
SET ts.name=t.name, ts.languages=t.languages,
    ts.hourly_rate_usd=t.hourly_rate_usd,
    ts.services=t.services, ts.coords=t.coords, ts.note=t.note,
    ts.tmp_city_id=t.city_id, ts.tmp_area_id=t.area_id;


// ================================================================
//  SECTION 8: PET CARE SERVICES (3)
// ================================================================

UNWIND [
  {id:'PET-KTM', name:'Kathmandu Animal Treatment Centre', city_id:'CT-KTM',
   services:['Quarantine Boarding','Veterinary Checkup','Vaccination','Pet Passport Processing'],
   quarantine_days:30, cost_per_day_usd:15,
   coords:point({latitude:27.7050,longitude:85.3250}),
   note:'Nepal requires 30-day quarantine for imported pets. Rabies vaccination + health certificate mandatory. Import permit from Dept. of Livestock required'},
  {id:'PET-VET', name:'Central Veterinary Hospital',        city_id:'CT-KTM',
   services:['Veterinary Emergency','Surgery','Vaccination','Lab Tests'],
   cost_per_day_usd:null,
   coords:point({latitude:27.6950,longitude:85.3300}),
   note:'Government vet hospital. Can issue health certificates for pet travel'},
  {id:'PET-PKR', name:'Pokhara Pet Care',                   city_id:'CT-POK',
   services:['Veterinary Checkup','Pet Boarding','Vaccination'],
   cost_per_day_usd:10,
   coords:point({latitude:28.2150,longitude:83.9880}),
   note:'Small private clinic. Limited boarding capacity — book ahead'}
] AS pc MERGE (p:PetCareService {id:pc.id})
SET p.name=pc.name, p.services=pc.services,
    p.quarantine_days=pc.quarantine_days, p.cost_per_day_usd=pc.cost_per_day_usd,
    p.coords=pc.coords, p.note=pc.note,
    p.tmp_city_id=pc.city_id;


// ================================================================
//  SECTION 9: CHILDCARE / FAMILY SERVICES (4)
// ================================================================

UNWIND [
  {id:'CHD-HOT', name:'Hotel Babysitting Network Kathmandu', city_id:'CT-KTM',
   services:['Hotel Babysitting','Nanny Service','Child Minding'],
   age_range:'1-10 years', cost_per_hour_usd:5,
   note:'Available through major hotels (Hyatt, Marriott, Yak & Yeti). Book 24hr in advance'},
  {id:'CHD-KID', name:'KidFriendly Nepal Adventures',       city_id:'CT-KTM',
   services:['Family Treks','Cultural Workshops for Kids','Pottery Classes','Cooking Classes','Nature Walks'],
   age_range:'5-15 years', cost_per_day_usd:30,
   coords:point({latitude:27.7120,longitude:85.3140}),
   note:'Guided family-friendly activities — Nagarkot hikes, pottery in Bhaktapur, cooking in Thamel'},
  {id:'CHD-SWR', name:'Chitwan Family Safari Experience',    city_id:'CT-SWR',
   services:['Child-Safe Safari','Elephant Breeding Center','Tharu Village Tour','Nature Education'],
   age_range:'3-15 years', cost_per_day_usd:25,
   coords:point({latitude:27.5830,longitude:84.4960}),
   note:'Shorter, gentler safari routes for families with young children'},
  {id:'CHD-PKR', name:'Pokhara Family Fun Center',           city_id:'CT-POK',
   services:['Boating','Easy Hiking','Indoor Play','Swimming','Bike Rides'],
   age_range:'2-12 years', cost_per_day_usd:15,
   coords:point({latitude:28.2095,longitude:83.9555}),
   note:'Lake boating, World Peace Pagoda easy hike, indoor play area at Lakeside mall'}
] AS ch MERGE (cs:ChildcareService {id:ch.id})
SET cs.name=ch.name, cs.services=ch.services,
    cs.age_range=ch.age_range, cs.cost_per_hour_usd=ch.cost_per_hour_usd,
    cs.cost_per_day_usd=ch.cost_per_day_usd,
    cs.coords=ch.coords, cs.note=ch.note,
    cs.tmp_city_id=ch.city_id;


// ================================================================
//  SECTION 10: RESOLVE RELATIONSHIPS — Geography
// ================================================================

// Laundry Services → Cities
MATCH (ls:LaundryService) WHERE ls.tmp_city_id IS NOT NULL
MATCH (c:City {id:ls.tmp_city_id})
MERGE (ls)-[:LOCATED_IN]->(c)
WITH ls SET ls.tmp_city_id = null;

// Laundry Services → Areas
MATCH (ls:LaundryService) WHERE ls.tmp_area_id IS NOT NULL
MATCH (a:Area {id:ls.tmp_area_id})
MERGE (ls)-[:LOCATED_IN]->(a)
WITH ls SET ls.tmp_area_id = null;

// Spa & Wellness → Cities
MATCH (sp:SpaWellness) WHERE sp.tmp_city_id IS NOT NULL
MATCH (c:City {id:sp.tmp_city_id})
MERGE (sp)-[:LOCATED_IN]->(c)
WITH sp SET sp.tmp_city_id = null;

// Spa & Wellness → Areas
MATCH (sp:SpaWellness) WHERE sp.tmp_area_id IS NOT NULL
MATCH (a:Area {id:sp.tmp_area_id})
MERGE (sp)-[:LOCATED_IN]->(a)
WITH sp SET sp.tmp_area_id = null;

// Shopping Zones → Cities
MATCH (sz:ShoppingZone) WHERE sz.tmp_city_id IS NOT NULL
MATCH (c:City {id:sz.tmp_city_id})
MERGE (sz)-[:LOCATED_IN]->(c)
WITH sz SET sz.tmp_city_id = null;

// Shopping Zones → Areas (if nested within existing areas)
MATCH (sz:ShoppingZone) WHERE sz.tmp_area_id IS NOT NULL
MATCH (a:Area {id:sz.tmp_area_id})
MERGE (sz)-[:LOCATED_IN]->(a)
WITH sz SET sz.tmp_area_id = null;

// Photography Services → Cities
MATCH (ps:PhotographyService) WHERE ps.tmp_city_id IS NOT NULL
MATCH (c:City {id:ps.tmp_city_id})
MERGE (ps)-[:LOCATED_IN]->(c)
WITH ps SET ps.tmp_city_id = null;

// Photography Services → Areas
MATCH (ps:PhotographyService) WHERE ps.tmp_area_id IS NOT NULL
MATCH (a:Area {id:ps.tmp_area_id})
MERGE (ps)-[:LOCATED_IN]->(a)
WITH ps SET ps.tmp_area_id = null;

// Coworking Spaces → Cities
MATCH (cw:CoworkingSpace) WHERE cw.tmp_city_id IS NOT NULL
MATCH (c:City {id:cw.tmp_city_id})
MERGE (cw)-[:LOCATED_IN]->(c)
WITH cw SET cw.tmp_city_id = null;

// Coworking Spaces → Areas
MATCH (cw:CoworkingSpace) WHERE cw.tmp_area_id IS NOT NULL
MATCH (a:Area {id:cw.tmp_area_id})
MERGE (cw)-[:LOCATED_IN]->(a)
WITH cw SET cw.tmp_area_id = null;

// Postal Services → Cities
MATCH (ps:PostalService) WHERE ps.tmp_city_id IS NOT NULL
MATCH (c:City {id:ps.tmp_city_id})
MERGE (ps)-[:LOCATED_IN]->(c)
WITH ps SET ps.tmp_city_id = null;

// Postal Services → Areas
MATCH (ps:PostalService) WHERE ps.tmp_area_id IS NOT NULL
MATCH (a:Area {id:ps.tmp_area_id})
MERGE (ps)-[:LOCATED_IN]->(a)
WITH ps SET ps.tmp_area_id = null;

// Translation Services → Cities
MATCH (ts:TranslationService) WHERE ts.tmp_city_id IS NOT NULL
MATCH (c:City {id:ts.tmp_city_id})
MERGE (ts)-[:LOCATED_IN]->(c)
WITH ts SET ts.tmp_city_id = null;

// Translation Services → Areas
MATCH (ts:TranslationService) WHERE ts.tmp_area_id IS NOT NULL
MATCH (a:Area {id:ts.tmp_area_id})
MERGE (ts)-[:LOCATED_IN]->(a)
WITH ts SET ts.tmp_area_id = null;

// Pet Care → Cities
MATCH (pc:PetCareService) WHERE pc.tmp_city_id IS NOT NULL
MATCH (c:City {id:pc.tmp_city_id})
MERGE (pc)-[:LOCATED_IN]->(c)
WITH pc SET pc.tmp_city_id = null;

// Childcare → Cities
MATCH (cs:ChildcareService) WHERE cs.tmp_city_id IS NOT NULL
MATCH (c:City {id:cs.tmp_city_id})
MERGE (cs)-[:LOCATED_IN]->(c)
WITH cs SET cs.tmp_city_id = null;


// ================================================================
//  SECTION 11: LIFECYCLE STAGE BINDINGS — All → STG-LOC
// ================================================================

MATCH (ls:LaundryService), (stg:LifecycleStage {id:'STG-LOC'})
MERGE (ls)-[:RELEVANT_TO_STAGE]->(stg);

MATCH (sp:SpaWellness), (stg:LifecycleStage {id:'STG-LOC'})
MERGE (sp)-[:RELEVANT_TO_STAGE]->(stg);

MATCH (sz:ShoppingZone), (stg:LifecycleStage {id:'STG-LOC'})
MERGE (sz)-[:RELEVANT_TO_STAGE]->(stg);

MATCH (ps:PhotographyService), (stg:LifecycleStage {id:'STG-LOC'})
MERGE (ps)-[:RELEVANT_TO_STAGE]->(stg);

MATCH (cw:CoworkingSpace), (stg:LifecycleStage {id:'STG-LOC'})
MERGE (cw)-[:RELEVANT_TO_STAGE]->(stg);

MATCH (po:PostalService), (stg:LifecycleStage {id:'STG-LOC'})
MERGE (po)-[:RELEVANT_TO_STAGE]->(stg);

MATCH (ts:TranslationService), (stg:LifecycleStage {id:'STG-LOC'})
MERGE (ts)-[:RELEVANT_TO_STAGE]->(stg);

MATCH (pc:PetCareService), (stg:LifecycleStage {id:'STG-LOC'})
MERGE (pc)-[:RELEVANT_TO_STAGE]->(stg);

MATCH (cs:ChildcareService), (stg:LifecycleStage {id:'STG-LOC'})
MERGE (cs)-[:RELEVANT_TO_STAGE]->(stg);

// Spas also relevant to activities stage
MATCH (sp:SpaWellness), (stg:LifecycleStage {id:'STG-ACT'})
MERGE (sp)-[:RELEVANT_TO_STAGE]->(stg);

// Coworking → STG-COM (connectivity)
MATCH (cw:CoworkingSpace), (stg:LifecycleStage {id:'STG-COM'})
MERGE (cw)-[:RELEVANT_TO_STAGE]->(stg);

// Postal → STG-EXI (exit — ship gear before departure)
MATCH (po:PostalService), (stg:LifecycleStage {id:'STG-EXI'})
MERGE (po)-[:RELEVANT_TO_STAGE]->(stg);

// Translation → STG-SAF (safety — police reports, hospital comms)
MATCH (ts:TranslationService), (stg:LifecycleStage {id:'STG-SAF'})
MERGE (ts)-[:RELEVANT_TO_STAGE]->(stg);

// Translation → STG-ENT (entry — visa/immigration help)
MATCH (ts:TranslationService), (stg:LifecycleStage {id:'STG-ENT'})
MERGE (ts)-[:RELEVANT_TO_STAGE]->(stg);

// Childcare & pet care → STG-STA (stay planning)
MATCH (cs:ChildcareService), (stg:LifecycleStage {id:'STG-STA'})
MERGE (cs)-[:RELEVANT_TO_STAGE]->(stg);

MATCH (pc:PetCareService), (stg:LifecycleStage {id:'STG-STA'})
MERGE (pc)-[:RELEVANT_TO_STAGE]->(stg);


// ================================================================
//  SECTION 12: CROSS-LINKS
// ================================================================

// Photography services — drone photography needs permit
MATCH (ps:PhotographyService {id:'PHS-DRN1'}), (p:Permit {id:'PMT-DRN'})
MERGE (ps)-[:REQUIRES_PERMIT]->(p);

// Wildlife photography → Chitwan activities
MATCH (ps:PhotographyService {id:'PHS-WLD'}), (act:Activity)
WHERE act.id IN ['ACT-JNG-SAF','ACT-ELE-SAF','ACT-BRD-SAF']
MERGE (ps)-[:ENHANCES]->(act);

// Trek photography services → trekking activities
MATCH (ps:PhotographyService {id:'PHS-TRK1'}), (act:Activity)
WHERE act.id LIKE 'ACT-EBC%'
MERGE (ps)-[:ENHANCES]->(act);

MATCH (ps:PhotographyService {id:'PHS-TRK2'}), (act:Activity)
WHERE act.id IN ['ACT-ABC','ACT-PHILL']
MERGE (ps)-[:ENHANCES]->(act);

// Gear shipping service useful after trekking
MATCH (ps:PostalService {id:'POST-GEAR'}), (a:Area)
WHERE a.id IN ['A-KHMB','A-ANAP','A-LANG']
MERGE (ps)-[:SERVES_TREKKERS_FROM]->(a);

// Coworking + long-stay insurance link
MATCH (cw:CoworkingSpace), (ip:InsuranceProduct {id:'INSP-LONGSTAY'})
MERGE (cw)-[:RECOMMENDED_INSURANCE]->(ip);

// Spa services near trekking areas → post-trek recovery
MATCH (sp:SpaWellness) WHERE sp.id IN ['SPA-LKS1','SPA-LKS2']
MATCH (a:Area {id:'A-ANAP'})
MERGE (sp)-[:POST_TREK_RECOVERY]->(a);

MATCH (sp:SpaWellness) WHERE sp.id IN ['SPA-THA1','SPA-THA2']
MATCH (a:Area) WHERE a.id IN ['A-KHMB','A-LANG']
MERGE (sp)-[:POST_TREK_RECOVERY]->(a);

// Shopping zones — connect to existing areas where applicable
MATCH (sz:ShoppingZone {id:'SHZ-THAM'}), (a:Area {id:'A-THAM'})
MERGE (sz)-[:OVERLAPS_AREA]->(a);

MATCH (sz:ShoppingZone {id:'SHZ-BOUD'}), (a:Area {id:'A-BOUD'})
MERGE (sz)-[:OVERLAPS_AREA]->(a);

MATCH (sz:ShoppingZone {id:'SHZ-LKS'}), (a:Area {id:'A-LKSD'})
MERGE (sz)-[:OVERLAPS_AREA]->(a);


// ================================================================
//  SUMMARY
// ================================================================
MATCH (ls:LaundryService)       WITH count(ls) AS laundry
MATCH (sp:SpaWellness)          WITH laundry, count(sp) AS spa
MATCH (sz:ShoppingZone)         WITH laundry, spa, count(sz) AS shopping
MATCH (ps:PhotographyService)   WITH laundry, spa, shopping, count(ps) AS photo
MATCH (cw:CoworkingSpace)       WITH laundry, spa, shopping, photo, count(cw) AS coworking
MATCH (po:PostalService)        WITH laundry, spa, shopping, photo, coworking, count(po) AS postal
MATCH (ts:TranslationService)   WITH laundry, spa, shopping, photo, coworking, postal, count(ts) AS translation
MATCH (pc:PetCareService)       WITH laundry, spa, shopping, photo, coworking, postal, translation, count(pc) AS petcare
MATCH (cs:ChildcareService)     WITH laundry, spa, shopping, photo, coworking, postal, translation, petcare, count(cs) AS childcare
RETURN
  "17_local_services loaded" AS status,
  laundry, spa, shopping, photo, coworking, postal, translation, petcare, childcare,
  laundry + spa + shopping + photo + coworking + postal + translation + petcare + childcare AS total_local_services_nodes;
