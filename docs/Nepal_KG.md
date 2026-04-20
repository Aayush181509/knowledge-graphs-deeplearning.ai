# 🇳🇵 Nepal Tourism Ecosystem — Knowledge Graph Design

A complete, hierarchical, and relational ontology blueprint covering the **end-to-end tourist lifecycle** in Nepal. Designed to power a tourism super-app, an AI travel assistant, a national tourism dashboard, or a recommendation/booking engine.

---

## 0. Design Philosophy

The graph is organized along **three orthogonal axes** so any node can be queried from multiple perspectives:

1. **Lifecycle Axis** — *When* in the tourist journey does this entity matter?
2. **Geographic Axis** — *Where* is it located (Country → Province → District → City → Area → POI)?
3. **Domain Axis** — *What* category does it belong to (Accommodation, Activity, Safety, etc.)?

Every node carries identity, geo-anchoring, and lifecycle tags, enabling queries like *"all rescue-capable helicopter operators serving the Khumbu region during monsoon season."*

---

## 1. Tourist Lifecycle Stages (12 Stages)

| # | Stage | Core Concern | Example Entities |
|---|-------|--------------|------------------|
| 1 | Pre-Arrival | Planning & booking | TravelAgency, VisaPortal, InsuranceProvider |
| 2 | Entry & Immigration | Border crossing | Airport, LandBorder, VisaOnArrivalCounter |
| 3 | Transportation & Mobility | Movement | Flight, Bus, Helicopter, RentalVehicle |
| 4 | Accommodation | Lodging | Hotel, Lodge, Homestay, Resort |
| 5 | Food & Dining | Meals | Restaurant, Cafe, TeaHouse, StreetFood |
| 6 | Activities & Experiences | Things to do | Trek, Safari, Rafting, Festival |
| 7 | Safety & Emergency | Risk handling | Hospital, RescueService, TouristPolice |
| 8 | Financial & Insurance | Money & coverage | ATM, MoneyExchange, InsurancePolicy |
| 9 | Communication & Connectivity | Staying connected | SIMProvider, WiFiHotspot, SatellitePhone |
| 10 | Local Services | Day-to-day support | Laundry, Pharmacy, Porter, Translator |
| 11 | Cultural & Spiritual | Heritage immersion | Temple, Monastery, Festival, Ritual |
| 12 | Exit / Departure | Leaving Nepal | DepartureTerminal, CustomsCounter, RefundCounter |

---

## 2. Location Hierarchy (Geographic Backbone)

```
Country: Nepal
└── Province (7)
    ├── Bagmati
    │   ├── District: Kathmandu
    │   │   ├── City: Kathmandu Metropolitan
    │   │   │   ├── Area: Thamel
    │   │   │   │   ├── POI: Hotel Yak & Yeti
    │   │   │   │   ├── POI: OR2K Restaurant
    │   │   │   │   └── POI: Kathmandu Guest House
    │   │   │   ├── Area: Boudhanath
    │   │   │   │   └── POI: Boudhanath Stupa
    │   │   │   └── Area: Pashupatinath
    │   │   │       └── POI: Pashupatinath Temple
    │   │   └── City: Bhaktapur
    │   │       └── Area: Durbar Square
    │   │           └── POI: 55-Window Palace
    │   └── District: Sindhupalchok
    │       └── Area: Langtang Region
    │           └── POI: Kyanjin Gompa
    ├── Gandaki
    │   ├── District: Kaski
    │   │   └── City: Pokhara
    │   │       ├── Area: Lakeside (Baidam)
    │   │       │   └── POI: Phewa Lake
    │   │       └── Area: Sarangkot
    │   │           └── POI: Paragliding Take-off Point
    │   └── District: Solukhumbu (note: actually in Province 1)
    ├── Lumbini
    │   └── District: Rupandehi
    │       └── City: Lumbini
    │           └── POI: Maya Devi Temple (Buddha's birthplace)
    ├── Koshi (Province 1)
    │   └── District: Solukhumbu
    │       └── Area: Khumbu (Everest Region)
    │           ├── POI: Namche Bazaar
    │           ├── POI: Tengboche Monastery
    │           └── POI: Everest Base Camp
    ├── Madhesh
    │   └── District: Bara
    ├── Karnali
    │   └── District: Mugu
    │       └── POI: Rara Lake
    └── Sudurpashchim
        └── District: Bajhang
            └── POI: Khaptad National Park
```

**Why this matters:** Every Service, Activity, Accommodation, Hospital, ATM — *every* node — must `:LOCATED_IN` at least one Location node so queries can drill from country level down to a single trailhead.

---

## 3. Core Entity Ontology (Hierarchical Tree)

```
Entity (root)
│
├── Person
│   ├── Tourist
│   │   ├── Backpacker
│   │   ├── LuxuryTraveler
│   │   ├── Pilgrim (Buddhist, Hindu, Other)
│   │   ├── AdventureTourist (Trekker, Climber, Rafter)
│   │   ├── DigitalNomad
│   │   ├── BusinessTraveler
│   │   ├── VolunteerTourist
│   │   ├── ResearcherTourist
│   │   └── FamilyTraveler
│   ├── LocalStaff
│   │   ├── Guide (Trekking, Cultural, Mountaineering)
│   │   ├── Porter
│   │   ├── Driver
│   │   ├── Sherpa
│   │   ├── Cook
│   │   └── Translator
│   └── Authority
│       ├── ImmigrationOfficer
│       ├── TouristPoliceOfficer
│       └── PermitOfficer
│
├── ServiceProvider
│   ├── HospitalityProvider
│   │   ├── Hotel (Star-rated 1–5)
│   │   ├── BoutiqueHotel
│   │   ├── Resort
│   │   ├── Homestay
│   │   ├── TeaHouse / Lodge
│   │   ├── Hostel
│   │   └── CampingOperator
│   ├── F&BProvider
│   │   ├── Restaurant
│   │   ├── Cafe
│   │   ├── StreetFoodVendor
│   │   ├── Bar / Lounge
│   │   └── Bakery
│   ├── TravelAgency
│   │   ├── InboundTourOperator
│   │   ├── TrekkingAgency
│   │   ├── AdventureOperator
│   │   └── PilgrimageOperator
│   ├── TransportProvider
│   │   ├── Airline (International / Domestic)
│   │   ├── HelicopterOperator
│   │   ├── BusOperator (Tourist / Local)
│   │   ├── TaxiCompany / RideHail
│   │   ├── VehicleRental (Car, Motorbike, Bicycle, EV)
│   │   └── PrivateChauffeur
│   ├── EventOrganizer
│   │   ├── FestivalOrganizer
│   │   ├── ConcertPromoter
│   │   ├── MarathonOrganizer
│   │   └── ConferenceOrganizer
│   └── EquipmentRental
│       ├── TrekkingGearShop
│       ├── ClimbingGearShop
│       └── PhotographyGearShop
│
├── Activity
│   ├── Adventure
│   │   ├── Trekking
│   │   │   ├── EBC Trek
│   │   │   ├── Annapurna Circuit
│   │   │   ├── Manaslu Circuit
│   │   │   ├── Langtang Valley
│   │   │   ├── Upper Mustang
│   │   │   └── Kanchenjunga BC
│   │   ├── Mountaineering (Expeditions ≥6,000 m)
│   │   ├── Peak Climbing (NMA peaks)
│   │   ├── Rafting (Trishuli, Bhote Koshi, Sun Koshi, Karnali)
│   │   ├── Kayaking
│   │   ├── Bungee Jumping (The Last Resort, Pokhara)
│   │   ├── Paragliding (Sarangkot)
│   │   ├── Zip-lining
│   │   ├── Rock Climbing (Nagarjun, Hattiban)
│   │   ├── Canyoning
│   │   ├── MountainBiking
│   │   ├── ParaHawking
│   │   ├── UltralightFlight
│   │   └── HotAirBalloon
│   ├── Wildlife
│   │   ├── JungleSafari (Chitwan, Bardia)
│   │   ├── ElephantBath
│   │   ├── BirdWatching (Koshi Tappu)
│   │   └── RhinoTracking
│   ├── Cultural
│   │   ├── HeritageTour (Durbar Squares)
│   │   ├── CookingClass
│   │   ├── DanceShow (Cultural Dinner)
│   │   ├── ArtisanWorkshop (Thangka, Pottery)
│   │   └── HomeStayImmersion
│   ├── Spiritual
│   │   ├── TempleVisit
│   │   ├── MonasteryStay
│   │   ├── MeditationRetreat (Vipassana)
│   │   ├── YogaCourse
│   │   ├── Ayurveda / Healing
│   │   └── PilgrimageCircuit (Muktinath, Pashupatinath, Lumbini)
│   ├── Leisure
│   │   ├── Boating (Phewa, Begnas, Rara)
│   │   ├── LakesideStroll
│   │   ├── SpaWellness
│   │   └── Shopping
│   └── Events
│       ├── Festival (Dashain, Tihar, Holi, Indra Jatra, Losar)
│       ├── Concert
│       ├── Marathon (Everest Marathon, Mustang Trail Race)
│       └── FoodFestival
│
├── Transportation
│   ├── Flight
│   │   ├── InternationalFlight
│   │   └── DomesticFlight (Lukla, Pokhara, Jomsom, Bhairahawa)
│   ├── Helicopter (Charter / SharedTour / Rescue)
│   ├── Bus
│   │   ├── TouristBus
│   │   ├── DeluxeCoach
│   │   └── LocalBus
│   ├── PrivateVehicle (4WD essential for remote roads)
│   ├── MotorbikeRental (Royal Enfield popular)
│   ├── Bicycle / EBike
│   ├── Cable Car (Manakamana, Chandragiri)
│   ├── Boat (Phewa, Karnali ferry)
│   └── PedestrianTrail (most trekking)
│
├── Accommodation
│   ├── Hotel
│   ├── Resort
│   ├── BoutiqueProperty
│   ├── Homestay (Community-run, e.g., Sirubari, Ghale Gaun)
│   ├── Lodge / TeaHouse (Trekking routes)
│   ├── Hostel
│   ├── Camp / TentedCamp
│   └── MonasteryGuesthouse
│
├── Food&Dining
│   ├── Cuisine
│   │   ├── Nepali (Dal Bhat, Momo, Sel Roti, Newari, Thakali)
│   │   ├── Tibetan (Thukpa, Tingmo)
│   │   ├── Indian
│   │   ├── Continental
│   │   ├── Asian (Korean, Japanese, Chinese)
│   │   └── Cafe (Coffee, Bakery)
│   ├── DietaryOption
│   │   ├── Vegetarian
│   │   ├── Vegan
│   │   ├── Halal
│   │   ├── Kosher
│   │   ├── GlutenFree
│   │   └── Jain
│   └── Venue
│       ├── FineDining
│       ├── CasualDining
│       ├── StreetFood
│       └── TeaHouseMeal
│
├── Safety & Emergency
│   ├── Hospital
│   │   ├── InternationalHospital (CIWEC, Norvic, Grande)
│   │   ├── DistrictHospital
│   │   └── RemoteHealthPost (HRA Aid Posts: Pheriche, Manang)
│   ├── Clinic
│   ├── Pharmacy
│   ├── RescueService
│   │   ├── HelicopterRescue (Simrik, Air Dynasty, Kailash)
│   │   ├── MountainRescue (HRA volunteers)
│   │   ├── RiverRescue
│   │   └── SARTeam
│   ├── PoliceStation
│   ├── TouristPoliceUnit (Bhrikutimandap, Pokhara)
│   ├── Embassy / Consulate
│   └── EmergencyHotline (100, 102, 1144)
│
├── Financial & Legal
│   ├── ATM (most accept Visa/Mastercard; rural rare)
│   ├── BankBranch
│   ├── MoneyExchangeCounter
│   ├── DigitalWallet (eSewa, Khalti, IME Pay)
│   ├── InsuranceProvider
│   │   ├── TravelInsurance
│   │   ├── TrekkingInsurance (must cover ≥6,000 m for climbers)
│   │   └── HelicopterEvacInsurance (mandatory for high-altitude treks)
│   └── Permit
│       ├── TIMS Card (Trekkers' Information Management System)
│       ├── ConservationAreaPermit (ACAP, MCAP)
│       ├── NationalParkPermit (Sagarmatha, Chitwan, Langtang)
│       ├── RestrictedAreaPermit (Upper Mustang, Manaslu, Dolpo)
│       ├── ClimbingPermit (NMA / DoT)
│       ├── FilmingPermit
│       └── DronePermit (CAAN)
│
├── Communication
│   ├── SIMProvider (Ncell, Nepal Telecom)
│   ├── eSIM
│   ├── WiFiHotspot
│   ├── InternetCafe
│   ├── SatellitePhoneRental (high altitude)
│   └── EmergencyBeacon (PLB / Garmin inReach)
│
├── LocalService
│   ├── Laundry
│   ├── Pharmacy
│   ├── ChildcareService
│   ├── PetCare
│   ├── PostalService
│   ├── PorterHire
│   ├── GuideHire
│   ├── TranslationService
│   ├── PhotographyService
│   └── SpaWellnessService
│
└── Cultural&Spiritual
    ├── HeritageSite (UNESCO list: 7 in Kathmandu Valley + Lumbini + Sagarmatha + Chitwan)
    ├── Temple (Hindu)
    ├── Stupa / Monastery (Buddhist)
    ├── Mosque
    ├── Church
    ├── Festival
    ├── Ritual
    └── ArtForm (Thangka, Paubha, Pauwa, Wood-carving)
```

---

## 4. Attributes (Properties per Node)

### 4.1 Universal Properties (every node)
- `id` (UUID)
- `name`
- `name_local` (Nepali / Newari / Tibetan)
- `type` (entity class)
- `created_at`, `updated_at`
- `data_source`, `verified_by`

### 4.2 Tourist
| Property | Example |
|----------|---------|
| nationality | "Australian" |
| age_band | "26-35" |
| visa_type | "Tourist 30-day" |
| traveler_type | "AdventureTourist" |
| budget_tier | "Mid-range" |
| insurance_id | "INS-2026-AX-339" |
| emergency_contact | "+61-..." |
| dietary_pref | ["Vegetarian"] |
| altitude_acclimatized | true/false |
| arrival_date, departure_date | ISO dates |

### 4.3 Accommodation
| Property | Example |
|----------|---------|
| star_rating | 4 |
| price_range_usd | 60–120 |
| room_count | 42 |
| amenities | ["wifi","hot_shower","heating","oxygen_cylinder"] |
| altitude_m | 3,440 |
| seasonality | ["spring","autumn"] |
| accepts_card | true |
| has_helipad | true |
| accessibility | ["ramp","wheelchair_room"] |

### 4.4 Activity
| Property | Example |
|----------|---------|
| difficulty | "Strenuous" (Easy / Moderate / Strenuous / Extreme) |
| duration_days | 14 |
| max_altitude_m | 5,545 |
| risk_level | "High" |
| best_season | ["Mar-May","Sep-Nov"] |
| permits_required | ["TIMS","Sagarmatha NP"] |
| insurance_required | true |
| min_group_size | 1 |
| guide_mandatory | true (since Apr 2023 for trekking) |
| price_usd | 1,400 |

### 4.5 Transportation
| Property | Example |
|----------|---------|
| mode | "DomesticFlight" |
| operator | "Tara Air" |
| origin → destination | "KTM → LUA" |
| duration_min | 35 |
| weight_limit_kg | 15 |
| weather_dependent | true |
| seat_capacity | 19 |
| baggage_policy | "..." |

### 4.6 Hospital / RescueService
| Property | Example |
|----------|---------|
| services | ["AltitudeSickness","Trauma","ICU"] |
| 24x7 | true |
| insurance_accepted | ["IMG","WorldNomads","SafetyWing"] |
| helipad | true |
| languages | ["EN","NP","ZH"] |
| rescue_radius_km | 200 |
| chopper_count | 4 |

### 4.7 Permit
| Property | Example |
|----------|---------|
| issuing_authority | "Department of Immigration" |
| valid_for_region | "Upper Mustang" |
| cost_usd | 500 (first 10 days) + 50/day |
| validity_days | 10 |
| min_group_size | 2 |
| guide_required | true |

---

## 5. Relationships (Edges)

Edges are **directional** and **typed**. Below is the master triple list grouped by purpose.

### 5.1 Tourist-centric
```
(Tourist) -[:HOLDS]-> (Visa)
(Tourist) -[:HOLDS]-> (InsurancePolicy)
(Tourist) -[:HOLDS]-> (Permit)
(Tourist) -[:BOOKS]-> (Accommodation)
(Tourist) -[:BOOKS]-> (Flight)
(Tourist) -[:BOOKS]-> (TourPackage)
(Tourist) -[:HIRES]-> (Guide)
(Tourist) -[:HIRES]-> (Porter)
(Tourist) -[:PARTICIPATES_IN]-> (Activity)
(Tourist) -[:VISITS]-> (POI)
(Tourist) -[:STAYS_AT]-> (Accommodation)
(Tourist) -[:DINES_AT]-> (Restaurant)
(Tourist) -[:USES]-> (Transportation)
(Tourist) -[:CONTACTS]-> (EmergencyService)
(Tourist) -[:RATES]-> (ServiceProvider)
(Tourist) -[:DEPARTS_VIA]-> (DepartureTerminal)
```

### 5.2 Geographic
```
(Province) -[:PART_OF]-> (Country)
(District) -[:PART_OF]-> (Province)
(City)     -[:PART_OF]-> (District)
(Area)     -[:PART_OF]-> (City)
(POI)      -[:PART_OF]-> (Area)
(Anything) -[:LOCATED_IN]-> (Location)
(Trail)    -[:CONNECTS]-> (POI)
```

### 5.3 Service-centric
```
(ServiceProvider) -[:OFFERS]-> (Service)
(ServiceProvider) -[:OPERATES_IN]-> (Location)
(ServiceProvider) -[:LICENSED_BY]-> (Authority)
(Hotel)           -[:HAS_AMENITY]-> (Amenity)
(Restaurant)      -[:SERVES]-> (Cuisine)
(Restaurant)      -[:SUPPORTS]-> (DietaryOption)
(TravelAgency)    -[:PACKAGES]-> (Activity)
(TravelAgency)    -[:EMPLOYS]-> (Guide)
```

### 5.4 Activity-centric
```
(Activity) -[:LOCATED_IN]-> (Location)
(Activity) -[:REQUIRES]-> (Permit)
(Activity) -[:REQUIRES]-> (Equipment)
(Activity) -[:REQUIRES]-> (Guide)
(Activity) -[:RECOMMENDS]-> (Insurance)
(Activity) -[:HAS_RISK]-> (RiskFactor)
(Activity) -[:BEST_DURING]-> (Season)
(Activity) -[:STARTS_AT]-> (POI)
(Activity) -[:ENDS_AT]-> (POI)
```

### 5.5 Safety & Emergency
```
(RescueService) -[:SUPPORTS]-> (Activity)
(RescueService) -[:COVERS_AREA]-> (Location)
(Hospital)      -[:TREATS]-> (Condition)
(Hospital)      -[:ACCEPTS]-> (InsuranceProvider)
(Insurance)     -[:COVERS]-> (Activity)
(Insurance)     -[:COVERS]-> (Hospital)
(Insurance)     -[:COVERS]-> (RescueService)
(Embassy)       -[:REPRESENTS]-> (Country)
(Tourist)       -[:REGISTERED_WITH]-> (Embassy)
```

### 5.6 Permit & Legal
```
(Permit)         -[:REQUIRED_FOR]-> (Activity)
(Permit)         -[:VALID_IN]-> (Location)
(Permit)         -[:ISSUED_BY]-> (Authority)
(Visa)           -[:ISSUED_BY]-> (Immigration)
(Visa)           -[:VALID_FOR_DAYS]-> (Number)
```

### 5.7 Transportation
```
(Flight)        -[:DEPARTS_FROM]-> (Airport)
(Flight)        -[:ARRIVES_AT]-> (Airport)
(Bus)           -[:RUNS_BETWEEN]-> (City, City)
(Helicopter)    -[:CHARTERED_BY]-> (Tourist | RescueService)
(Vehicle)       -[:RENTED_FROM]-> (RentalProvider)
(Transportation)-[:AFFECTED_BY]-> (Weather)
```

### 5.8 Cultural / Spiritual
```
(Festival)      -[:CELEBRATED_AT]-> (Location)
(Festival)      -[:OCCURS_DURING]-> (DateRange)
(Temple)        -[:DEDICATED_TO]-> (Deity)
(Monastery)     -[:BELONGS_TO]-> (Tradition)  // e.g., Nyingma, Kagyu
(Ritual)        -[:PERFORMED_AT]-> (Temple)
```

### 5.9 Connectivity & Local Services
```
(SIMProvider) -[:HAS_COVERAGE_IN]-> (Location)
(WiFiHotspot) -[:LOCATED_IN]-> (POI)
(LocalService)-[:OFFERED_AT]-> (Location)
```

### 5.10 Lifecycle Tagging
```
(AnyEntity) -[:RELEVANT_TO_STAGE]-> (LifecycleStage)
```

---

## 6. Stage-by-Stage Knowledge Graph Map

### Stage 1 — Pre-Arrival
**Nodes touched:** Tourist, Country (origin), VisaPortal, Embassy, InsuranceProvider, TravelAgency, FlightBooking, WeatherForecast, GuidebookSource

**Sample triples:**
- (Tourist:Sarah)-[:APPLIES_FOR]->(Visa:Tourist30Day)
- (Tourist:Sarah)-[:PURCHASES]->(InsurancePolicy:WorldNomads-Explorer)
- (Tourist:Sarah)-[:BOOKS]->(Flight:QR652 DOH→KTM)
- (TravelAgency:HimalayanGlacier)-[:PACKAGES]->(Activity:EBC-Trek)

### Stage 2 — Entry & Immigration
**Nodes:** Airport (Tribhuvan TIA, Gautam Buddha GBIA, Pokhara PIA), LandBorder (Sunauli, Birgunj, Kodari, Rasuwagadhi), VOA Counter, CustomsCounter, AirportTaxi

**Triples:**
- (Tourist)-[:ARRIVES_AT]->(Airport:TIA-KTM)
- (Tourist)-[:OBTAINS]->(VOA:30Day-USD50)
- (Tourist)-[:CLEARS]->(Customs)

### Stage 3 — Transportation & Mobility
- (Tourist)-[:USES]->(AirportTaxi)→(Hotel:Thamel)
- (Tourist)-[:BOOKS]->(DomesticFlight:Tara Air KTM-LUA)
- (Bus:GreenLine)-[:RUNS_BETWEEN]->(Kathmandu, Pokhara)

### Stage 4 — Accommodation
- (Tourist)-[:STAYS_AT]->(Hotel:Yak&Yeti) for 2 nights
- (Tourist)-[:STAYS_AT]->(TeaHouse:Namche-Panorama-Lodge) en route to EBC

### Stage 5 — Food & Dining
- (Tourist)-[:DINES_AT]->(Restaurant:OR2K)-[:SUPPORTS]->(Vegetarian)
- (Tourist)-[:TRIES]->(LocalDish:DalBhat)

### Stage 6 — Activities & Experiences
- (Tourist)-[:PARTICIPATES_IN]->(Activity:EBC-Trek)
- (Activity:EBC-Trek)-[:REQUIRES]->(Permit:Sagarmatha-NP)
- (Activity:EBC-Trek)-[:REQUIRES]->(Permit:KhumbuPasangLhamuRural-Entry)

### Stage 7 — Safety & Emergency
- (Tourist)-[:DEVELOPS]->(Condition:AcuteMountainSickness@4500m)
- (RescueService:SimrikAir)-[:EVACUATES]->(Tourist)→(Hospital:CIWEC)
- (InsurancePolicy)-[:COVERS]->(RescueService:SimrikAir)

### Stage 8 — Financial & Insurance
- (Tourist)-[:WITHDRAWS_FROM]->(ATM:NabilBank-Thamel)
- (Tourist)-[:EXCHANGES_AT]->(MoneyExchange:HimalayanFX)
- (DigitalWallet:eSewa)-[:USABLE_BY]->(Tourist with local SIM)

### Stage 9 — Communication & Connectivity
- (Tourist)-[:PURCHASES]->(SIM:Ncell-Tourist-Pack-15GB)
- (SIMProvider:NTC)-[:HAS_COVERAGE_IN]->(Khumbu — partial above 4500m)
- (Tourist)-[:RENTS]->(SatellitePhone) for restricted-area trek

### Stage 10 — Local Services
- (Tourist)-[:USES]->(LaundryService:LakesidePokhara)
- (Tourist)-[:HIRES]->(Porter) for 12 days

### Stage 11 — Cultural & Spiritual
- (Tourist)-[:VISITS]->(HeritageSite:Pashupatinath)
- (Tourist)-[:ATTENDS]->(Festival:IndraJatra)-[:OCCURS_DURING]->(Sept 2026)
- (Tourist)-[:JOINS]->(MeditationRetreat:Kopan-Monastery-10day)

### Stage 12 — Exit / Departure
- (Tourist)-[:DEPARTS_FROM]->(Airport:TIA)
- (Tourist)-[:CLAIMS]->(VATRefund) at Customs
- (Tourist)-[:LEAVES]->(Country:Nepal)

---

## 7. Real-World Nepal-Specific Example Instances

### Example A — The Adventure Trekker
```
Tourist: Sarah Chen | Australian | Backpacker | 32 yo
  HOLDS → Visa(Tourist-30-day, USD 50)
  HOLDS → Insurance(WorldNomads, covers helicopter evac to 6,000m)
  HOLDS → Permit(TIMS Green-card)
  HOLDS → Permit(Sagarmatha National Park, NPR 3,000)
  BOOKS → Flight(Qatar QR652, SYD→DOH→KTM)
  USES  → DomesticFlight(Tara Air YT-101, KTM→Lukla)
  HIRES → Guide(Pemba Sherpa, NMA-licensed)
  HIRES → Porter(Tenzing, 25 kg limit)
  PARTICIPATES_IN → Activity(EBC Trek, 14 days, Strenuous, max 5,545m)
  STAYS_AT → TeaHouse(Phakding, Namche, Tengboche, Dingboche, Lobuche, Gorak Shep)
  DINES_AT → TeaHouse-meals (Dal Bhat, Sherpa Stew, Garlic Soup for altitude)
  CONTACTS → HRA Aid Post(Pheriche) for AMS check
  USES  → SIMProvider(Ncell, partial coverage above Namche)
  DEPARTS_FROM → Airport(TIA)
```

### Example B — The Pilgrim
```
Tourist: Mr. Tanaka | Japanese | Buddhist Pilgrim | 67 yo
  HOLDS → Visa(Tourist-15-day)
  BOOKS → TourPackage(Buddha Circuit: Lumbini → Tilaurakot → Kapilvastu)
  STAYS_AT → KoreanBuddhistTemple-Guesthouse, Lumbini
  VISITS → Maya Devi Temple, Ashoka Pillar, World Peace Pagoda
  DINES_AT → Vegetarian Monastery Kitchen
  PARTICIPATES_IN → MorningChanting Ritual
  USES  → PrivateVehicle (4WD with driver) Lumbini → Pokhara → Kathmandu
  VISITS → Boudhanath Stupa, Swayambhunath, Kopan Monastery
```

### Example C — The Family on Cultural Tour
```
Tourist Group: Smith Family of 4 | British | Family Travelers
  STAYS_AT → Dwarika's Hotel (5★ heritage hotel, Kathmandu)
  PARTICIPATES_IN → CookingClass(Newari cuisine)
  VISITS → Kathmandu Durbar Square, Patan Durbar Square, Bhaktapur
  PARTICIPATES_IN → JungleSafari(Chitwan NP, 2N3D, Tiger Tops Lodge)
  USES  → DomesticFlight(Buddha Air, KTM↔Bharatpur)
  DINES_AT → Krishnarpan Restaurant (Newari thali)
  HIRES → CulturalGuide(NATTA-licensed)
```

### Example D — The Digital Nomad
```
Tourist: Lukas | German | DigitalNomad | 29 yo
  HOLDS → Visa(Tourist-90-day, multi-entry)
  STAYS_AT → Coworking-Hostel(Pokhara Lakeside), 6 weeks
  USES  → SIMProvider(Ncell, 100GB pack)
  USES  → CoworkingSpace(Yala Coworking, Patan)
  PARTICIPATES_IN → Paragliding(Sarangkot)
  PARTICIPATES_IN → Yoga(Purna Yoga Retreat)
```

### Example E — Emergency Scenario
```
Tourist: Maria | Spanish | at Manang (3,540m), Annapurna Circuit
  DEVELOPS → Condition(HAPE — High Altitude Pulmonary Edema)
  CONTACTS → HRA-AidPost(Manang) → diagnoses HAPE
  TRIGGERS → Insurance(IMG Patriot) approval
  EVACUATED_BY → Helicopter(Simrik Air) Manang → Kathmandu (45 min)
  ADMITTED_TO → Hospital(CIWEC, Lazimpat)
  TREATED_FOR → HAPE
  Cost USD 8,000 → COVERED_BY → InsurancePolicy
  DEPARTS_FROM → TIA after recovery, with medical clearance letter
```

---

## 8. Edge Cases (must be modelled)

### 8.1 Remote Areas with Limited Connectivity
- **Nodes:** SatellitePhoneRental, EmergencyBeacon (PLB), TwoWayRadio
- **Tags:** `(Location {connectivity:'none'|'2G'|'4G'|'satellite-only'})`
- **Triples:** (Trek:UpperDolpo)-[:HAS_CONNECTIVITY]->("satellite-only")

### 8.2 Emergency Evacuation Scenarios
- **Decision graph:**
  ```
  (Condition) -[:SEVERITY]-> (Mild|Moderate|Severe|Critical)
  (Severity:Critical) -[:TRIGGERS]-> (HelicopterEvac)
  (HelicopterEvac) -[:REQUIRES]-> (WeatherWindow)
  (WeatherWindow) -[:DEPENDS_ON]-> (Visibility, WindSpeed, CloudCeiling)
  ```
- **Dual-flag insurance check** before chopper dispatch is mandatory.

### 8.3 Weather Disruptions
- (Flight:Lukla) -[:CANCELLED_DUE_TO]-> (Weather:LowVisibility) → cascading impact on entire trek schedule.
- Model `Weather` as a time-series node attached to each Location.
- Add `(Itinerary)-[:HAS_CONTINGENCY]->(BackupPlan)`.

### 8.4 High-Altitude Risks
- Risk taxonomy: AMS / HAPE / HACE / Hypothermia / Frostbite / Snow-blindness / Crevasse-fall
- (Activity)-[:HAS_RISK]->(Risk) with mitigation links to (HRA-AidPost), (Diamox-Pharmacy), (Oxygen-Cylinder Provider).

### 8.5 Seasonal Closures
- (Pass:ThorongLa)-[:CLOSED_DURING]->(Dec-Feb due to snow)
- (Trail:UpperMustang)-[:RESTRICTED_BY]->(Permit:USD500/10days)
- (Park:Sagarmatha)-[:HIGH_SEASON]->(Mar-May, Sep-Nov)
- (Festival:Dashain)-[:CAUSES]->(Bus/Flight congestion in Sep-Oct)

### 8.6 Earthquake / Disaster
- (Region:Gorkha)-[:HISTORICAL_EVENT]->(Earthquake:2015)
- (Building)-[:RETROFITTED:true|false]
- (DisasterAlert)-[:BROADCASTS_TO]->(Tourist via SIM/Embassy registration)

### 8.7 Cultural Sensitivities
- (POI:Pashupatinath InnerTemple)-[:RESTRICTED_TO]->(Hindus only)
- (Sherpa-Village)-[:CULTURAL_RULE]->("circumambulate stupas clockwise")

### 8.8 Border / Visa Edge Cases
- (Tourist:Indian)-[:EXEMPT_FROM]->(Visa) — but needs ID
- (Tourist:Chinese)-[:GETS]->(GratisVisa)
- (Restricted nationalities)-[:MUST_APPLY]->(EmbassyVisa) — no VOA

---

## 9. Implementation Suggestions (Neo4j-style)

### 9.1 Graph DB Choice
- **Neo4j** (mature Cypher ecosystem, spatial plugin for geo queries)
- **TigerGraph** (better for >1B edges, multi-hop analytics)
- **ArangoDB** (multi-model: graph + document)
- **Amazon Neptune** (managed, supports both Gremlin & SPARQL)

### 9.2 Node Labels & Constraints (Cypher)

```cypher
// Constraints
CREATE CONSTRAINT tourist_id IF NOT EXISTS FOR (t:Tourist) REQUIRE t.id IS UNIQUE;
CREATE CONSTRAINT location_id IF NOT EXISTS FOR (l:Location) REQUIRE l.id IS UNIQUE;
CREATE CONSTRAINT permit_id IF NOT EXISTS FOR (p:Permit) REQUIRE p.id IS UNIQUE;

// Indexes for fast lookup
CREATE INDEX FOR (a:Activity) ON (a.name);
CREATE INDEX FOR (h:Hotel) ON (h.city);
CREATE INDEX FOR (l:Location) ON (l.geohash);
```

### 9.3 Sample Insertion

```cypher
// Geographic spine
MERGE (np:Country {name:'Nepal', iso:'NP'})
MERGE (bag:Province {name:'Bagmati'})-[:PART_OF]->(np)
MERGE (ktm:District {name:'Kathmandu'})-[:PART_OF]->(bag)
MERGE (ktmCity:City {name:'Kathmandu Metropolitan'})-[:PART_OF]->(ktm)
MERGE (thamel:Area {name:'Thamel'})-[:PART_OF]->(ktmCity)
MERGE (yak:Hotel {
  name:'Hotel Yak & Yeti',
  star_rating:5,
  price_usd_low:120,
  price_usd_high:300,
  has_wifi:true
})-[:LOCATED_IN]->(thamel);

// Activity & permit chain
MERGE (ebc:Activity {
  name:'EBC Trek',
  difficulty:'Strenuous',
  max_altitude_m:5545,
  duration_days:14,
  best_season:['Mar-May','Sep-Nov']
})
MERGE (snp:Permit {name:'Sagarmatha NP Entry', cost_npr:3000})
MERGE (ebc)-[:REQUIRES]->(snp)
MERGE (khumbu:Permit {name:'Khumbu Pasang Lhamu RM Entry', cost_npr:2000})
MERGE (ebc)-[:REQUIRES]->(khumbu);
```

### 9.4 Sample Queries

**Q1 — All trekking activities a tourist's insurance covers:**
```cypher
MATCH (t:Tourist {id:$tid})-[:HOLDS]->(i:InsurancePolicy)
      -[:COVERS]->(a:Activity)
WHERE a.max_altitude_m <= i.altitude_limit_m
RETURN a.name, a.difficulty, a.duration_days
ORDER BY a.difficulty;
```

**Q2 — Nearest hospital with helipad to current trek location:**
```cypher
MATCH (t:Tourist {id:$tid})-[:CURRENTLY_AT]->(loc:Location)
MATCH (h:Hospital {has_helipad:true})-[:LOCATED_IN]->(near:Location)
WITH h, near, point.distance(loc.coords, near.coords) AS dist_m
RETURN h.name, h.services, dist_m/1000 AS dist_km
ORDER BY dist_m
LIMIT 3;
```

**Q3 — Full itinerary feasibility check (permits + season):**
```cypher
MATCH (t:Tourist {id:$tid})-[:PLANS]->(a:Activity)
OPTIONAL MATCH (a)-[:REQUIRES]->(p:Permit)
OPTIONAL MATCH (t)-[:HOLDS]->(held:Permit)
WITH a, collect(DISTINCT p.name) AS required, collect(DISTINCT held.name) AS owned
RETURN a.name,
       [x IN required WHERE NOT x IN owned] AS missing_permits,
       a.best_season;
```

**Q4 — Recommend restaurants matching diet near hotel:**
```cypher
MATCH (t:Tourist {id:$tid})-[:STAYS_AT]->(h:Hotel)-[:LOCATED_IN]->(area:Area)
MATCH (r:Restaurant)-[:LOCATED_IN]->(area)
WHERE ALL(d IN t.dietary_pref WHERE (r)-[:SUPPORTS]->(:DietaryOption {name:d}))
RETURN r.name, r.cuisine, r.price_range, r.rating
ORDER BY r.rating DESC;
```

**Q5 — Emergency: dispatch the right rescue chopper:**
```cypher
MATCH (t:Tourist {id:$tid})-[:CURRENTLY_AT]->(loc:Location),
      (t)-[:HOLDS]->(ins:InsurancePolicy)
MATCH (rs:RescueService)-[:COVERS_AREA]->(loc),
      (ins)-[:COVERS]->(rs)
WHERE rs.weather_window_ok = true
RETURN rs.name, rs.eta_min, rs.contact
ORDER BY rs.eta_min;
```

### 9.5 Suggested Microservice Architecture

| Service | Responsibility | Backed by |
|---------|----------------|-----------|
| Identity & Visa | Tourist profile, KYC, visa state | Postgres + KG mirror |
| Booking Engine | Hotel/flight/activity reservations | Event-sourced, writes to KG |
| Recommendation | Itinerary, restaurant, activity | Vector DB + KG hybrid |
| Safety Hub | Real-time location, SOS, evac dispatch | KG + Geo streaming |
| Permits & Compliance | TIMS, NP permits, visa renewals | KG + integrations with Dept. of Immigration / NTB |
| Connectivity | Telecom plans, eSIM activation | API integrations |
| Analytics | Tourism flow, seasonality, forecasting | Graph algorithms (PageRank, community detection) on KG |

### 9.6 Data Sources to Populate the KG

- **Nepal Tourism Board (NTB)** — official POI, festivals, events
- **Department of Immigration** — visa types, fees, restricted areas
- **Department of Tourism / NMA** — climbing peaks, royalties
- **TAAN, NATTA, NMA** — accredited guides / agencies
- **CAAN** — airports, airlines, drone permits
- **HRA** — altitude medicine, aid post locations
- **OpenStreetMap + Survey of Nepal** — geographic backbone
- **CIWEC, Norvic, Grande** — partnerships for hospital data
- **Crowd-sourced reviews** — TripAdvisor, Google, Booking.com (with attribution)

---

## 10. Closing Notes & Extensibility

This blueprint is intentionally **dense in Nepal-specifics** (TIMS, ACAP, Lukla, HRA aid posts, NMA peaks, restricted-area permits, helicopter operators, monsoon/landslide risks) so that the schema is not a generic tourism graph but one that captures the texture of *Nepal*.

**Extensibility hooks:**
1. **Sustainability layer** — add `(Activity)-[:CARBON_FOOTPRINT]->(Value)`, `(Hotel)-[:CERTIFIED_BY]->(GreenLabel)`.
2. **Inclusive tourism** — accessibility attributes already on every Accommodation and POI; extend to step counts, surface type for wheelchair access.
3. **Real-time layer** — overlay live data: weather, flight delays, festival crowds, road closures via streaming ingestion (Kafka → KG mutation).
4. **Personalization layer** — embed Tourist preferences into a vector space, hybrid retrieval with the KG for natural-language queries ("a quiet, vegan-friendly homestay in Pokhara under USD 40 with yoga nearby").
5. **Local economy view** — invert the graph to see (Village)-[:BENEFITS_FROM]->(TouristActivity) for community impact dashboards.

This schema, when implemented, would let any tourism super-app for Nepal answer **any** question that begins with "I'm a tourist in Nepal who needs…" — from visa formalities and permits to a chopper evac at 5,000 m, from a vegan thali in Thamel to a Vipassana retreat at Kopan, all from a single connected graph.