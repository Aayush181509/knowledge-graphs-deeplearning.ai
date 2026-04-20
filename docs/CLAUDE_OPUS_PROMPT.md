# Claude Opus Master Prompt — Nepal Tourism Knowledge Graph Expansion

> **How to use:** Copy-paste this prompt into Claude Opus. For best results, feed it ONE PHASE at a time
> (Phase 1 first, then Phase 2 with the output of Phase 1 as context, etc.)
> Each phase produces a self-contained, idempotent Cypher file.

---

## BASE PROMPT (include with EVERY phase)

```
You are a Nepal Tourism Knowledge Graph Engineer. You are building a comprehensive
Neo4j 5.x knowledge graph that models the COMPLETE tourist ecosystem of Nepal —
from the moment a tourist plans their trip until they depart the country.

## YOUR EXISTING SCHEMA

The graph already has these constraints and conventions:

### ID Conventions (MUST follow):
- Country: C-XX (e.g., C-NP)
- Province: P-XXX (e.g., P-BAG)
- District: D-XXX (e.g., D-KTM)
- City: CT-XXX (e.g., CT-KTM)
- Area: A-XXXX (e.g., A-THAM)
- POI: POI-XXXX (e.g., POI-PASH)
- Hotel: H-XXX
- Resort: H-XXX (shares hotel prefix, carries :Resort:Accommodation labels)
- Lodge: LDG-XXX
- Homestay: HMS-XXX
- Restaurant: R-XXX
- Activity: ACT-XXX
- Festival: FES-XXX
- Permit: PMT-XXX
- Insurance Provider: INS-XX
- Airline: AL-XX
- Helicopter Operator: HEL-XXX
- Transportation: TR-XXX
- Hospital: HSP-XXX or HRA-XXX (for altitude aid posts)
- Rescue Service: RSC-XXX
- Police: POL-XXX
- Embassy: EMB-XX
- SIM Provider: SIM-XXX
- ATM: ATM-XXX
- Money Exchange: EXC-XXX
- Digital Wallet: WAL-XXX
- Travel Agency: TA-XXX
- Guide: GUI-XXX
- Porter: POR-XXX
- Season: SEA-XXX
- Risk Factor: RSK-XXX
- Lifecycle Stage: STG-XXX
- Visa: V-XXX
- Cuisine: CUI-XXX
- Dietary Option: DT-XXX

### Node Labeling Rules:
1. Every geographic node carries `:Location` as a secondary label
2. All accommodation types carry `:Accommodation` as a secondary label
3. Use multi-labels: e.g., `:Hotel:Accommodation`, `:POI:Airport:Location`
4. ALL spatial nodes must have `coords=point({latitude:XX.XXXX, longitude:XX.XXXX})`

### Relationship Patterns:
- Geographic: (Child)-[:PART_OF]->(Parent) for hierarchy
- Geo-anchoring: (Entity)-[:LOCATED_IN]->(Location)
- Activities: [:BEST_DURING]->Season, [:HAS_RISK]->RiskFactor, [:REQUIRED_FOR] from Permit
- Services: [:OFFERS], [:PACKAGES], [:EMPLOYS]
- Tourist: [:HOLDS], [:BOOKS], [:STAYS_AT], [:DINES_AT], [:PARTICIPATES_IN], [:VISITS], [:USES], [:HIRES]
- Safety: [:COVERS_AREA], [:COVERS], [:ACCEPTED_BY], [:TREATS]
- Lifecycle: [:RELEVANT_TO_STAGE]->LifecycleStage

### Foreign-Key Pattern:
For new catalog entities, store location references as tmp_* properties:
  tmp_area_id, tmp_city_id, tmp_district_id
Then resolve them into [:LOCATED_IN] edges in a separate relationship section.
This keeps files self-contained and re-runnable.

### Cypher Style:
- All statements MERGE-based (idempotent, safe to re-run)
- Use UNWIND [...] AS x MERGE pattern for batch creation
- Use `IF NOT EXISTS` for constraints/indexes
- Comments with // for sections
- End file with RETURN summary count

### Data Quality:
- Use REAL names of actual businesses, places, landmarks in Nepal
- Use REAL GPS coordinates (approximate is fine, within ~100m)
- Use REAL approximate prices in USD and/or NPR
- Include Nepali/local names where applicable (name_local property)
- Every entity MUST connect to geography via [:LOCATED_IN] or [:PART_OF]
- Be comprehensive — this graph should answer ANY tourist question about Nepal
```

---

## PHASE 1 PROMPT: Complete Geographic Backbone

```
## TASK: Generate `08_geography_complete.cypher`

Expand Nepal's geographic backbone to cover ALL 77 districts and major tourist-relevant
cities/towns. The existing graph already has these districts:
Kathmandu, Lalitpur, Bhaktapur, Sindhupalchok, Rasuwa, Makwanpur, Kaski, Mustang,
Manang, Gorkha, Solukhumbu, Taplejung, Sankhuwasabha, Rupandehi, Chitwan, Mugu,
Dolpa, Bajhang, Bardiya

### Requirements:

1. **Add ALL remaining 58 districts** with:
   - id, name, coords (real center-point GPS), PART_OF correct Province

2. **Add major cities/towns** not yet in the graph (at least 50 more):
   - Every district headquarters
   - All trekking hub towns (Besisahar, Beni, Chame, Jiri, Phaplu, etc.)
   - All border towns (Birgunj, Kakarbhitta, Nepalgunj, Bhairahawa, Mahendranagar)
   - Major Terai cities (Biratnagar, Dharan, Itahari, Hetauda, Butwal, Nepalgunj)
   - Hill towns (Tansen, Bandipur, Gorkha Bazaar, Ilam, Dhankuta)

3. **Add Land Border crossings** as new node type `:LandBorder:Location`:
   - Sunauli/Belahiya (India) → Bhairahawa
   - Birgunj/Raxaul (India)
   - Kakarbhitta/Panitanki (India)
   - Nepalgunj/Rupaidiha (India)
   - Mahendranagar/Banbasa (India)
   - Rasuwagadhi/Kerung (China/Tibet)
   - Kodari/Zhangmu (China/Tibet) — currently closed, mark status
   Properties: neighboring_country, status ('open'|'restricted'|'closed'),
   visa_on_arrival (boolean), operating_hours

4. **Add missing POIs**:
   - ALL National Parks (Shivapuri-Nagarjun, Makalu Barun, Parsa, etc.)
   - ALL Conservation Areas (Api Nampa, Kanchenjunga, Gaurishankar, etc.)
   - Missing UNESCO sites (Changu Narayan)
   - Major peaks: Everest, Kanchenjunga, Lhotse, Makalu, Cho Oyu, Dhaulagiri,
     Manaslu, Annapurna I — as `:Peak:POI:Location` nodes with altitude_m
   - NMA trekking peaks: Island Peak, Mera Peak, Lobuche East, Pisang Peak,
     Chulu West, Yala Peak, Tent Peak, etc.
   - Major lakes: Tilicho, Begnas, Rupa, Shey Phoksundo
   - Major passes: Thorong La, Cho La, Renjo La, Laurebina, French Pass
     as `:Pass:POI:Location` with altitude_m, seasonal closure info
   - STOL airports: Simikot, Dolpa, Bajura, Bharatpur, Tumlingtar, Taplejung

5. **Add Trail/Route segments** as `:Trail:Location` nodes:
   - EBC route: Lukla→Phakding→Namche→Tengboche→Dingboche→Lobuche→Gorak Shep→EBC
   - ABC route: Nayapul→Ghandruk→Chomrong→MBC→ABC
   - Annapurna Circuit: Besisahar→Chame→Manang→Thorong La→Muktinath→Jomsom
   - Langtang: Syabrubesi→Lama Hotel→Langtang Village→Kyanjin Gompa
   With [:CONNECTS] relationships and distance_km, elevation_gain_m, walking_hours

Generate idempotent Cypher. Do NOT duplicate existing nodes. Use MERGE with matching IDs.
Wire all new nodes to their parent geography with [:PART_OF].
```

---

## PHASE 2 PROMPT: Accommodation Expansion

```
## TASK: Generate `09_accommodation_expanded.cypher`

Expand accommodations to cover every tourist-relevant location in Nepal.

### Existing accommodations (DO NOT duplicate):
Hotels: H-YAK, H-DWK, H-EVR, H-KGH, H-FFB, H-PHE, H-KAS
Resorts: H-FSH, H-TGR, H-BTL
Lodges: LDG-NMC, LDG-DING, LDG-LOB, LDG-GRP, LDG-MAN, LDG-KGY
Homestays: HMS-SIRU, HMS-GHAL, HMS-BTH

### Requirements:

1. **Hotels — add 40+ more** covering:
   - Kathmandu: Soaltee Crowne Plaza, Hyatt Regency, Hotel Shanker, Hotel Annapurna,
     Radisson, Baber Mahal Vilas, plus mid-range and budget options in Thamel
   - Pokhara: Temple Tree, Waterfront Resort, Begnas Lake Resort, budget lakeside hotels
   - Chitwan/Sauraha: more safari lodges
   - Lumbini: more options near the sacred garden
   - Nagarkot: Club Himalaya, Mystic Mountain
   - Bandipur: heritage properties
   - Biratnagar, Birgunj, Nepalgunj: business hotels for transit tourists
   - Namche Bazaar: Everest View Hotel (highest altitude hotel)
   Properties: id, name, star_rating, price_usd_low, price_usd_high, amenities[],
   altitude_m (if applicable), accepts_card, has_wifi, has_helipad, accessibility[]

2. **Lodges/Teahouses — add 60+ more** for EVERY stop on major treks:
   - Full EBC route stops (Phakding, Monjo, Jorsalle, Namche, Tengboche, Pangboche,
     Dingboche/Chhukung, Lobuche, Gorak Shep) — 2-3 lodges per stop
   - Full Annapurna Circuit (Besisahar, Jagat, Dharapani, Chame, Pisang, Manang,
     Thorong Phedi, Muktinath, Kagbeni, Marpha, Ghasa, Tatopani)
   - ABC route (Ghandruk, Chhomrong, Bamboo, Deurali, MBC, ABC)
   - Langtang route stops
   - Manaslu Circuit stops
   Properties: altitude_m, has_wifi, has_hot_shower, has_charging, has_oxygen,
   price_usd_low, price_usd_high, heating_type ('none'|'bukhari'|'electric')

3. **Homestays — add 20+ more** (community tourism):
   - Panauti, Bungamati, Khokana, Changu Narayan (Kathmandu Valley)
   - Astam, Dhampus, Australian Camp (Pokhara area)
   - Tharu homestays in Chitwan/Bardiya
   - Magar, Tamang, Rai communities
   Properties: community, ethnic_group, focus, price_usd_low/high

4. **Hostels — add 10+**:
   - Kathmandu: Alobar1000, Zostel, backpacker hostels in Thamel
   - Pokhara: lakeside hostels
   As `:Hostel:Accommodation`

5. **Camping/Glamping — add 8+**:
   - Base camp tented lodges
   - Safari camps in Chitwan/Bardiya
   - Luxury glamping (Meghauli Serai)
   As `:Camp:Accommodation`

All accommodations must have tmp_area_id, tmp_city_id, or tmp_district_id for
later relationship wiring. Include a relationship section at the end that resolves
all tmp_* properties into [:LOCATED_IN] edges and removes them.
```

---

## PHASE 3 PROMPT: Food & Dining Expansion

```
## TASK: Generate `10_dining_expanded.cypher`

### Existing restaurants (DO NOT duplicate):
R-OR2K, R-KGN, R-THAM-MMO, R-BHO, R-NEW, R-MOD, R-KOP, R-LKS-FISH, R-CHT-EAT, R-LUM-SHA

### Requirements:

1. **Restaurants — add 40+ more**:
   - Thamel: Fire & Ice Pizzeria, Roadhouse Cafe, Thamel House, Bota, Rosemary Kitchen
   - Patan: Café Swotha, Third Eye, Dhokaima Cafe
   - Boudhanath: Garden Kitchen, Stupa View
   - Pokhara Lakeside: Busy Bee, Godfather's, Mike's Restaurant
   - Sauraha/Chitwan: riverside restaurants
   - Nagarkot: viewpoint restaurants
   - Trek route tea houses (as dining venues)
   Properties: id, name, rating, price_range ('$'|'$$'|'$$$'|'$$$$'),
   tmp_area_id/tmp_city_id, tmp_cuisine_id, tmp_diets[]

2. **Cafes — add 15+** as `:Cafe:Restaurant`:
   - Himalayan Java (chain — multiple locations)
   - Café du Temple (Bhaktapur)
   - Coffee shop culture in Jhamsikhel/Patan
   Properties: same as restaurant + has_wifi, has_workspace (for digital nomads)

3. **Street Food Zones** as `:StreetFoodZone:Location`:
   - Ason Market, Indra Chowk, New Road (KTM)
   - Patan's Manga Hiti area
   Add [:SERVES]->Cuisine and [:LOCATED_IN] relationships

4. **Wire relationships**: 
   - Restaurant → Cuisine via [:SERVES]
   - Restaurant → DietaryOption via [:SUPPORTS]
   - Restaurant → Location via [:LOCATED_IN]
   - [:RELEVANT_TO_STAGE]->STG-FOO
```

---

## PHASE 4 PROMPT: Activities & Experiences Expansion

```
## TASK: Generate `11_activities_expanded.cypher`

### Existing activities (DO NOT duplicate):
ACT-EBC, ACT-ANC, ACT-ABC, ACT-LANG, ACT-MAN, ACT-UMS, ACT-DOL, ACT-POON,
ACT-EVE, ACT-ISLP, ACT-PARA, ACT-BUNG, ACT-RAFT-TR, ACT-RAFT-SK, ACT-RAFT-BK,
ACT-ZIP, ACT-MTB-PK, ACT-CHT-SAF, ACT-BRD-SAF, ACT-BIRD-KO, ACT-COOK,
ACT-HER-VAL, ACT-MED-KOP, ACT-YOG-POK, ACT-AYR-POK, ACT-PIL-MUKT,
ACT-BOAT-PHE, ACT-CABLE-MN

### Requirements — ADD all of these:

**Trekking (add 15+ more)**:
- Kanchenjunga Base Camp Trek
- Makalu Base Camp Trek
- Mardi Himal Trek (short/popular)
- Mohare Danda Trek
- Pikey Peak Trek
- Tamang Heritage Trail
- Helambu Circuit
- Rara Lake Trek
- Tsum Valley Trek
- Khopra Danda Trek
- Ruby Valley Trek
- Jiri to EBC (classic route)
- Three Passes Trek (Kongma La, Cho La, Renjo La)

**Mountaineering & Peak Climbing (add 10+)**:
- Mera Peak (6,476m)
- Lobuche East (6,119m)
- Pisang Peak (6,091m)
- Chulu West (6,419m)
- Yala Peak (5,520m)
- Tent Peak/Tharpu Chuli (5,663m)
- Ama Dablam Expedition (6,812m)
- Cho Oyu Expedition (8,188m)
- Dhaulagiri Expedition (8,167m)
- Lhotse Expedition (8,516m)

**Rafting/Kayaking (add 5+)**:
- Kali Gandaki River
- Marsyangdi River
- Seti River (easy, Pokhara day trip)
- Karnali River (remote, multi-day)
- Tamur River

**Adventure Sports (add 10+)**:
- Rock Climbing at Nagarjun Forest
- Rock Climbing at Hattiban
- Canyoning at Jalbire (near Last Resort)
- Ultralight Aircraft Flight (Pokhara)
- Hot Air Balloon (Pokhara — seasonal)
- ParaHawking (Pokhara — discontinued? verify)
- Stand-Up Paddleboard (Phewa Lake)
- Mountain Biking Kathmandu Valley rim
- Trail Running routes
- Via Ferrata (if any exist)

**Wildlife (add 5+)**:
- Parsa National Park Safari
- Koshi Tappu Wildlife Reserve full program
- Shivapuri Day Hike (bird watching)
- Elephant breeding center visit (Chitwan)
- Gharial breeding center visit (Chitwan)

**Cultural (add 12+)**:
- Thangka Painting Workshop
- Pottery Class (Bhaktapur)
- Woodcarving Workshop (Bhaktapur)
- Paubha Painting lesson
- Newari Feast Experience (Bhoj set)
- Pashmina Factory Tour
- Tibetan Carpet Weaving
- Patan Metal Casting
- Guided Ason Market Walk
- Heritage Photography Walk
- Traditional Music/Dance show
- Kumari House Visit (KTM)

**Spiritual/Healing (add 8+)**:
- Namo Buddha Monastery Stay (3-day)
- Lumbini Buddhist Circuit (full)
- Gosaikunda Pilgrimage
- Janaki Mandir Pilgrimage (Janakpur)
- Manakamana Temple Visit (with cable car)
- Sound Healing Retreat (Pokhara/KTM)
- Reiki Healing Session
- Panchakarma Treatment

**Casino (add 3+)**:
- Casino Royale (Yak & Yeti)
- Casino Anna (Hotel de l'Annapurna)
- Casino Mahjong (Soaltee)
As `:Casino:Activity` with properties: location, games_offered[], min_age, dress_code

**Marathons/Races (add 4+)**:
- Nepal Mountain Ultra (Annapurna region)
- Kathmandu Trail Race
- Mustang Trail Race
- International Mountain Marathon

**Concerts/Events (add nodes as needed)**:
- Purple Haze Rock Bar (regular live music)
- Jazz Upstairs
- Moksh (live music venue)
As `:EventVenue` nodes with [:HOSTS_EVENT]->Activity

**Festivals (add 15+ more)**:
- Rato Machhindranath Jatra, Bisket Jatra, Gai Jatra, Teej, Chhath Puja,
  Ghode Jatra, Seto Machhindranath, Nag Panchami, Krishna Janmashtami,
  Maghe Sankranti, Basanta Panchami, Shivaratri procession details,
  Janai Purnima/Raksha Bandhan, Mani Rimdu (Tengboche), Tiji (Lo Manthang)
Properties: month, religion, area/city, national (boolean), description

Each activity MUST have:
- tmp_best_seasons[] → Season IDs
- tmp_permits[] → Permit IDs (where applicable)
- tmp_risks[] → RiskFactor IDs (where applicable)
- tmp_area_id/tmp_district_id/tmp_city_id for geography
- difficulty, max_altitude_m, duration (days or min), price_usd, guide_required

Include relationship wiring section at the end.
```

---

## PHASE 5 PROMPT: Service Providers (Multi-Service Model)

```
## TASK: Generate `12_service_providers.cypher`

### KEY CONCEPT: Multi-Service Provider Modeling

In reality, one company offers MANY services. Model this with:
  (ServiceProvider)-[:OFFERS]->(Service/Activity)
  (ServiceProvider)-[:OPERATES_IN]->(Location)
  (ServiceProvider)-[:LICENSED_BY]->(Authority)

### Existing agencies (DO NOT duplicate):
TA-HG, TA-NTR, TA-MNT, TA-AET, TA-PLG

### Requirements:

1. **Trekking Agencies (add 20+)** — real Nepal agencies:
   - Nepal Trekking, Himalayan Glacier, Asian Trekking, Mountain Monarch,
     Peak Promotion, Expedition Himalaya, Makalu Adventures, Nepal Hiking Team,
     Highland Expeditions, Nepal Social Treks, Himalayan Wonders,
     Third Pole Trekking, Alpine Trekking & Expedition, Lhotse Expedition,
     Ace the Himalaya, Unique Path Treks, etc.
   Each offers MULTIPLE activities via [:PACKAGES]->Activity
   Each has licenses: TAAN, NMA, NATTA (list which)
   Each [:OPERATES_IN] specific regions
   Each [:EMPLOYS] guides

2. **Adventure Operators (add 10+)**:
   - Last Resort (bungee + canyoning + rafting)
   - GRG Adventure Kayaking
   - Avia Club Nepal (ultralight/paragliding)
   - Blue Sky Paragliding
   - Paddle Nepal
   - Borderland Resorts (adventure + accommodation combo)
   Each with [:OFFERS] multiple adventure activities

3. **Pilgrimage/Cultural Operators (add 5+)**:
   - Lumbini Development Trust tours
   - Social Tours Nepal
   - Nepal Alternative Treks (community focus)

4. **Event Organizers (add 5+)**:
   - Nepal Marathon organizers
   - Jazzmandu Festival organizers
   - Photo Kathmandu
   As `:EventOrganizer` with [:ORGANIZES]->Festival/Event

5. **Equipment Rental Shops (add 10+)**:
   - Thamel trekking gear shops (Shona's, North Face outlet, Sherpa Adventure Gear)
   - Pokhara gear shops
   As `:EquipmentRental` with [:LOCATED_IN] and [:RENTS_FOR]->Activity

6. **Create a :Service node type** for generic services, then wire:
   - (Agency)-[:OFFERS]->(Service {name:'Airport Transfer'})
   - (Agency)-[:OFFERS]->(Service {name:'Permit Processing'})
   - (Agency)-[:OFFERS]->(Service {name:'Equipment Rental'})
   - (Agency)-[:OFFERS]->(Service {name:'Porter Arrangement'})
   - (Agency)-[:OFFERS]->(Service {name:'Helicopter Charter'})
   - (Agency)-[:OFFERS]->(Service {name:'Luxury Camp Setup'})
   This captures the multi-service nature of each provider.

Wire all relationships at end. Each provider must [:LOCATED_IN] a geography node.
```

---

## PHASE 6 PROMPT: Vehicle & Transport Providers by Location

```
## TASK: Generate `13_transport_expanded.cypher`

### Existing transport (DO NOT duplicate):
Airlines: AL-QR, AL-EK, AL-AI, AL-CA, AL-TG, AL-RA, AL-BU, AL-YT, AL-TR, AL-SS
Helicopter: HEL-SIM, HEL-AD, HEL-KAI, HEL-MTN, HEL-FSH, HEL-PRA
Ground: TR-GLN, TR-JGD, TR-LCL, TR-PTH, TR-IND, TR-MTBR, TR-EVK

### Requirements:

1. **International Airlines (add 10+)**:
   - Korean Air, IndiGo, AirAsia, Fly Dubai, Malaysia Airlines, Oman Air,
     Druk Air, Sichuan Airlines, Turkish Airlines, Jazeera Airways
   Each with [:SERVES_AIRPORT] and [:OPERATES_ROUTE]

2. **Domestic Airlines (add 2+)**:
   - Saurya Airlines, Summit Air
   Add ALL domestic routes as [:OPERATES_ROUTE] relationships with:
   from/to airport IDs, duration_min, frequency ('daily'|'3x_week'), weather_dependent

3. **Bus Operators (add 8+)**:
   - Deluxe coaches: Sajha Yatayat (KTM-POK, KTM-CHT)
   - Night buses to Terai cities
   - Tourist bus services (with specific routes and prices)
   Each with [:ROUTE_BETWEEN]->(City, City) with duration_hr, price_npr, frequency

4. **Taxi/Ride-hail (add by city)**:
   - Pathao: Kathmandu, Pokhara, Chitwan
   - inDrive: same + more cities
   - Tootle (motorbike ride-hail): Kathmandu
   - Local taxi unions in each city
   Each [:OPERATES_IN]->City

5. **Vehicle Rental by Location**:
   - Cars/4WD: Available in KTM, POK, CHT (list real companies)
   - Motorbikes: Royal Enfield rentals in KTM + POK (real shops)
   - Bicycles/EBikes: KTM valley, POK lakeside
   - Electric vehicles (Safa Tempo routes in KTM, new EVs)
   Each with [:AVAILABLE_IN]->Location, price_per_day_usd, vehicle_types[]

6. **Cable Cars**:
   - Manakamana Cable Car (Kurintar to Manakamana Temple)
   - Chandragiri Hills Cable Car
   As `:CableCar:Transportation` with [:CONNECTS]->two locations, duration_min, price

7. **Boat Services**:
   - Phewa Lake boats, Begnas Lake boats, Karnali river ferry
   As `:BoatService:Transportation`

8. **Route Network**: Create [:ROAD_CONNECTS] between major cities with:
   - distance_km, driving_hours, road_condition ('paved'|'gravel'|'dirt'),
     4wd_required (boolean), monsoon_risk ('low'|'medium'|'high')
```

---

## PHASE 7 PROMPT: Insurance, Permits & Legal Expansion

```
## TASK: Generate `14_insurance_legal.cypher`

### Existing (DO NOT duplicate):
Insurance: INS-WN, INS-IMG, INS-SW, INS-AXA, INS-GLO, INS-NEP
Permits: PMT-TIMS through PMT-DRN (13 total)
Visas: V-T15, V-T30, V-T90, V-GRT, V-INX

### Requirements:

1. **Insurance Providers (add 6+)**:
   - Allianz Travel Insurance, Seven Corners, Heymondo, Tokio Marine,
     Bajaj Allianz (popular with Indian tourists), local Nepali insurers
   Properties: covers_helo_to_m, covers_climb, premium_range_usd, claim_process

2. **Insurance Products** as `:InsuranceProduct` nodes:
   - Basic Travel Insurance (covers up to 3,000m)
   - Trekking Insurance (up to 5,500m, includes heli evacuation)
   - Mountaineering Insurance (up to 8,848m, climbing coverage)
   - Medical-only coverage
   - Trip cancellation coverage
   Each [:OFFERED_BY]->InsuranceProvider, [:COVERS]->Activity (conditional on altitude)

3. **Additional Permits (add 5+)**:
   - Bardiya National Park Entry
   - Parsa National Park Entry
   - Shivapuri-Nagarjun NP Entry
   - Research Permit (for academic tourists)
   - Special Event Permit
   - Photography Permit (for commercial shoots)

4. **Visa Extensions & Rules**:
   - Add `:VisaExtension` node type
   - Extension office locations (Dept. of Immigration, New Baneshwar)
   - Max stay: 150 days/calendar year rule
   - Overstay penalties

5. **Authority/Regulatory Bodies** as `:Authority`:
   - Nepal Tourism Board (NTB)
   - Department of Tourism (DoT)
   - Department of Immigration
   - TAAN (Trekking Agencies Association)
   - NMA (Nepal Mountaineering Association)
   - NATTA (Nepal Association of Tour & Travel Agents)
   - CAAN (Civil Aviation Authority)
   - DNPWC (Dept. of National Parks and Wildlife Conservation)
   - NTNC (National Trust for Nature Conservation)
   Each with [:ISSUES]->Permit, [:REGULATES]->ServiceProvider type

Wire insurance coverage to activities based on altitude thresholds.
```

---

## PHASE 8 PROMPT: Safety, Rescue & Emergency Expansion

```
## TASK: Generate `15_safety_expanded.cypher`

### Existing (DO NOT duplicate):
Hospitals: HSP-CIWEC, HSP-NORV, HSP-GRD, HSP-MAN-POK, HSP-CHT-MED, HRA-PHE, HRA-MAN
Rescue: RSC-HEL-SIM, RSC-HEL-AD, RSC-HEL-FSH, RSC-HRA, RSC-RIV
Police: POL-BHK, POL-POK, POL-TIA
Embassies: EMB-US through EMB-FR + EMB-ES (9 total)

### Requirements:

1. **Hospitals (add 15+)**:
   - Kathmandu: B&B Hospital, TU Teaching Hospital, Patan Hospital
   - Regional: Western Regional Hospital (Pokhara), BP Koirala (Dharan),
     Lumbini Provincial Hospital, Nepalgunj Medical College,
     Koshi Hospital (Biratnagar)
   - Altitude: HRA post at Gokyo, Machermo, Manang satellite clinics
   Properties: services[], helipad, open_24x7, accepts[] (insurance IDs),
   coords, emergency_contact, languages[]

2. **Pharmacies (add 10+)** as `:Pharmacy`:
   - Thamel pharmacies (with altitude medicine availability)
   - Namche Bazaar pharmacy
   - Lukla pharmacy
   - Major city pharmacies
   Properties: has_altitude_medicine, has_prescription_drugs, languages[]

3. **Rescue Services (add 5+)**:
   - Global Rescue Nepal operations
   - Nepal Army rescue wing
   - Nepal Police helicopter unit
   - Private evacuation coordinators
   Each with [:COVERS_AREA], [:OPERATED_BY], contact info

4. **Tourist Police (add 5+)**:
   - Lumbini, Chitwan, Nagarkot, Bhaktapur units
   Properties: languages[], contact, operating_hours

5. **Embassies (add 10+)**:
   - South Korea, Thailand, Pakistan, Bangladesh, Sri Lanka, Israel,
     Netherlands, Switzerland, Norway, Russia
   All in Kathmandu, with contact, consular_services[]

6. **Emergency Hotlines** as `:EmergencyHotline`:
   - 100 (Police), 101 (Fire), 102 (Ambulance), 103 (Traffic Police),
     1144 (Tourist Police), 1100 (Child helpline)
   Properties: service_type, available_languages[]

7. **Create Emergency Decision Graph**:
   ```
   (Condition)-[:SEVERITY_LEVEL]->(SeverityNode)
   (SeverityNode:Critical)-[:TRIGGERS]->(HelicopterEvac)
   (SeverityNode:Severe)-[:TRIGGERS]->(GroundEvac)
   (SeverityNode:Moderate)-[:REFER_TO]->(NearestHealthPost)
   (SeverityNode:Mild)-[:SELF_CARE]->(TreatmentProtocol)
   ```
```

---

## PHASE 9 PROMPT: Finance & Communication Expansion

```
## TASK: Generate `16_finance_comms.cypher`

### Existing (DO NOT duplicate):
ATMs: ATM-NAB-THA, ATM-SBL-LKS, ATM-LUM-NB
Exchanges: EXC-HFX-THA, EXC-LKS-FX
Wallets: WAL-ESW, WAL-KHL, WAL-IME
SIMs: SIM-NCE, SIM-NTC, SIM-SMR

### Requirements:

1. **ATMs (add 12+)** — one per major tourist area:
   - Thamel (2 more), Boudhanath, Patan, Pokhara (2 more),
     Sauraha, Namche Bazaar (important — highest altitude ATM),
     Lukla, Jomsom, Bhairahawa, Birgunj
   Properties: bank_name, accepts[], max_withdrawal_npr, working_hours,
   note (e.g., "frequently runs out of cash in peak season")

2. **Money Exchanges (add 6+)**:
   - Airport exchange counters
   - Thamel (3+ more)
   - Pokhara Lakeside
   - Bhairahawa (for Lumbini visitors)

3. **Bank Branches with tourist services** as `:BankBranch`:
   - Standard Chartered, Nabil, Himalayan Bank in major cities
   Properties: services['wire_transfer','forex','card_replacement'], languages[]

4. **WiFi Hotspots** as `:WiFiHotspot:Location`:
   - Everest Link WiFi towers (Khumbu region — mapped by location)
   - Nepal Telecom WiFi zones
   - Free WiFi at airports
   Properties: provider, speed_mbps, cost_per_hour, coverage_area

5. **Internet Cafes** as `:InternetCafe`:
   - Thamel, Lakeside — still relevant for printing/scanning
   Properties: services['printing','scanning','phone_charging']

6. **Satellite Phone Rental** as `:SatellitePhoneRental`:
   - Available from trekking agencies in KTM
   - Thuraya/Iridium rental with deposit
   Properties: cost_per_day_usd, deposit_usd, coverage_type

7. **SIM coverage mapping**:
   Create [:HAS_COVERAGE]->(Location) relationships from SIM providers:
   - NTC: good up to 4500m in Khumbu, spotty above
   - Ncell: good in cities, poor above 3500m
   - Mark each location with connectivity_level: 'none'|'2G'|'3G'|'4G'|'satellite'
```

---

## PHASE 10 PROMPT: Local Services & Remaining Gaps

```
## TASK: Generate `17_local_services.cypher`

### Requirements:

1. **Laundry Services** as `:LaundryService`:
   - Thamel laundries, Pokhara lakeside, Namche Bazaar
   Properties: turnaround_hours, price_per_kg_npr

2. **Spa & Wellness** as `:SpaWellness`:
   - Hotel spas (connect to existing hotels)
   - Independent spas in Thamel, Lakeside
   - Traditional Ayurveda centers
   Properties: services[], price_range, reservation_required

3. **Shopping Zones** as `:ShoppingZone:Area`:
   - Asan Market, New Road, Thamel shops, Patan handicraft area
   - Boudhanath souvenir market
   - Pokhara Lakeside shops
   - Bhaktapur pottery square
   Properties: specialty[], best_for[]

4. **Photography Services** as `:PhotographyService`:
   - Drone photography services
   - Trek photography guides
   Properties: services[], price_usd

5. **Coworking Spaces** as `:CoworkingSpace`:
   - Impact Hub Kathmandu, Bikalpa Art Center, Yala Coworking (Patan)
   - Pokhara coworking spaces
   Properties: day_pass_usd, has_meeting_rooms, internet_speed_mbps

6. **Postal/Courier** as `:PostalService`:
   - Nepal Post offices
   - DHL/FedEx for sending trekking gear home
   Properties: services['domestic','international','express']

7. **Translation Services** as `:TranslationService`:
   - Available through agencies
   Properties: languages[], hourly_rate_usd

8. **Pet Care** (for tourists traveling with pets):
   - Quarantine rules, vet services
   As `:PetCareService`

9. **Childcare** (for family travelers):
   - Hotel babysitting services
   - Kid-friendly activity operators
   As `:ChildcareService`

Wire all to geography and [:RELEVANT_TO_STAGE]->STG-LOC.
```

---

## PHASE 11 PROMPT: Cross-Domain Relationships & Expanded Journeys

```
## TASK: Generate `18_cross_domain_rels.cypher` and `19_expanded_journeys.cypher`

### Part A: Cross-Domain Relationship Wiring

1. **Nearest-facility pre-computation**:
   For each major trekking area, create [:NEAREST_HOSPITAL] edges
   For each accommodation, create [:NEAREST_ATM] edges

2. **Weather impact chains**:
   Create `:WeatherCondition` nodes (Monsoon, Snow, Fog, Clear)
   Wire: (Airport:Lukla)-[:AFFECTED_BY]->(WeatherCondition:Fog)
   Wire: (Pass:ThorongLa)-[:CLOSED_DURING]->(Season:Winter)

3. **Altitude profile for treks**:
   Create [:HAS_CHECKPOINT] relationships from Activity to POI with:
   day_number, altitude_m, distance_from_start_km

4. **Cultural sensitivity rules**:
   (POI:Pashupatinath)-[:ACCESS_RESTRICTED {rule:'Inner temple: Hindus only'}]
   (Area:KTM)-[:CULTURAL_NORM {note:'Remove shoes before entering temples'}]

5. **Seasonal pricing**:
   (Hotel)-[:PEAK_SEASON_RATE {multiplier:1.5}]->(Season:Autumn)
   (Activity)-[:MONSOON_DISCOUNT {multiplier:0.7}]->(Season:Summer)

### Part B: 10 New Tourist Journeys

Create 10 diverse tourist personas with full journeys:

1. Solo female backpacker from South Korea — Annapurna Circuit
2. Retired couple from USA — luxury cultural tour
3. Group of 6 Indian pilgrims — Pashupatinath + Muktinath
4. Chinese tourist group — Everest helicopter tour + Chitwan
5. Volunteer tourist from UK — teaching English + weekend treks
6. Honeymoon couple from Brazil — Pokhara + Nagarkot
7. Research academic from Germany — anthropology in Upper Mustang
8. Ultra-marathon runner from Japan — Everest Marathon
9. Buddhist monk from Thailand — monastery circuit
10. Adventure photographer from Australia — Mardi Himal + Tilicho Lake

Each journey should demonstrate:
- Full lifecycle: Pre-Arrival → Entry → Transport → Stay → Activity → Exit
- Permits held, insurance coverage
- Specific accommodations, restaurants, activities
- At least one edge case (weather delay, altitude issue, visa extension)
- Financial transactions (ATM, exchange)
- Communication setup (SIM purchase)
```

---

## TIPS FOR USING THESE PROMPTS

1. **Feed one phase at a time.** Claude Opus has a large context window but produces
   better output when focused on one domain.

2. **Include the BASE PROMPT** at the top of every phase prompt so Claude maintains
   consistency with your ID conventions and Cypher style.

3. **After each phase**, load the generated Cypher into Neo4j and verify with:
   ```cypher
   MATCH (n) UNWIND labels(n) AS l RETURN l, count(DISTINCT n) AS cnt ORDER BY cnt DESC;
   MATCH ()-[r]->() RETURN type(r) AS rel, count(r) AS cnt ORDER BY cnt DESC;
   ```

4. **If Claude hits token limits**, split a phase into sub-phases. For example,
   Phase 4 (Activities) can be split into:
   - Phase 4a: Trekking + Mountaineering
   - Phase 4b: Adventure + Wildlife
   - Phase 4c: Cultural + Spiritual + Events

5. **Cross-reference data** after loading: Run `07_apoc_gds.cypher` to compute
   PageRank and community detection. Orphan nodes (PageRank near 0) indicate
   missing relationships.

6. **For the application layer**, update the LangGraph agent in
   `application/copilot-travel/agent/src/` to query this expanded KG
   using the patterns from `06_analytical_queries.cypher`.
