# Nepal Tourism KG — Next Steps: Expansion Plan

## Current State Summary

| Layer | Status | Coverage |
|-------|--------|----------|
| Schema (constraints, indexes) | ✅ Complete | 40+ node types, point/fulltext indexes |
| Geography | 🟡 Skeleton | 7 provinces, 20 districts, 12 cities, 16 areas, 35 POIs |
| Accommodation | 🟡 Skeleton | 7 hotels, 3 resorts, 6 lodges, 3 homestays = 19 total |
| Restaurants | 🟡 Skeleton | 10 restaurants |
| Activities | 🟡 Skeleton | 29 activities |
| Permits | ✅ Near-complete | 13 permits (covers all major types) |
| Insurance | 🟡 Skeleton | 6 providers |
| Transport | 🟡 Skeleton | 10 airlines, 6 heli operators, 7 ground transport |
| Safety/Emergency | 🟡 Skeleton | 7 hospitals, 5 rescue, 3 police, 8 embassies |
| Finance | 🟡 Skeleton | 3 ATMs, 2 exchanges, 3 wallets |
| Comms | 🔴 Minimal | 3 SIM providers |
| Travel Agencies | 🟡 Skeleton | 5 agencies |
| Guides/Porters | 🔴 Minimal | 4 guides, 3 porters |
| Festivals | 🟡 Skeleton | 9 festivals |
| Sample Journeys | ✅ Complete | 5 diverse tourist personas |

**Total: ~75 location nodes, ~400 relationships**
**Target: ~2,000+ nodes, ~8,000+ relationships**

---

## Expansion Phases (in order of dependency)

### Phase 1: Geographic Backbone Completion
**Priority: CRITICAL — everything anchors to geography**

Expand from 20 → 77 districts, add all major cities, trekking villages, border towns.

| What | Current | Target |
|------|---------|--------|
| Districts | 20 | 77 (all of Nepal) |
| Cities/Towns | 12 | 80+ (all municipalities + trekking hubs) |
| Areas/Neighborhoods | 16 | 60+ |
| POIs | 35 | 150+ (all national parks, heritage sites, peaks, passes, lakes) |
| Airports | 5 | 15+ (all STOL strips) |
| Land Borders | 0 | 6+ (Sunauli, Birgunj, Kakarbhitta, Rasuwagadhi, Kodari, Nepalgunj) |

### Phase 2: Accommodation Expansion
**Priority: HIGH — tourists need places to stay in every location**

| What | Current | Target |
|------|---------|--------|
| Hotels (city) | 7 | 50+ (cover every major city) |
| Resorts | 3 | 15+ |
| Lodges/Teahouses | 6 | 80+ (every trekking route stop) |
| Homestays | 3 | 25+ (community tourism model) |
| Hostels | 0 | 10+ |
| Camps | 0 | 10+ (base camps, safari camps) |

### Phase 3: Food & Dining Expansion
| What | Current | Target |
|------|---------|--------|
| Restaurants | 10 | 50+ |
| Cafes | 0 | 15+ |
| Street Food zones | 0 | 10+ |
| Tea Houses (dining only) | 0 | 20+ |

### Phase 4: Activities & Experiences Expansion
| What | Current | Target |
|------|---------|--------|
| Trekking routes | 8 | 25+ (include day hikes) |
| Mountaineering | 2 | 10+ (all 8000m + NMA peaks) |
| Rafting/Kayaking | 3 | 8+ (all river sections) |
| Wildlife/Safari | 3 | 8+ (all national parks) |
| Cultural | 3 | 15+ |
| Spiritual | 4 | 12+ |
| Adventure sports | 5 | 15+ (canyoning, rock climbing routes, ultralight) |
| Leisure | 2 | 10+ |
| Festivals | 9 | 25+ |
| Concerts/Events | 1 | 5+ |
| Marathons/Races | 1 | 5+ |
| Casino | 0 | 3+ |

### Phase 5: Service Providers (Multi-Service Model)
**Key: Each provider offers MULTIPLE services — model with [:OFFERS] edges**

| What | Current | Target |
|------|---------|--------|
| Travel Agencies | 5 | 30+ (with [:OFFERS] → multiple activities) |
| Trekking Agencies | 0 (merged) | 15+ |
| Adventure Operators | 0 (merged) | 10+ |
| Pilgrimage Operators | 0 (merged) | 5+ |
| Event Organizers | 0 | 10+ |
| Equipment Rental | 0 | 10+ |

### Phase 6: Vehicle & Transport Providers by Location
| What | Current | Target |
|------|---------|--------|
| Bus operators | 3 | 10+ (with route coverage) |
| Taxi/Ride-hail | 2 | 5+ |
| Motorbike rental | 1 | 5+ (by city) |
| Bicycle/EV rental | 1 | 5+ |
| Helicopter operators | 6 | 8+ |
| Cable cars | 0 (POIs only) | 3 (as transport nodes) |
| Boat services | 0 | 5+ |
| Domestic airlines | 4 | 6+ (all routes) |
| International airlines | 6 | 15+ |

### Phase 7: Insurance & Legal Expansion
| What | Current | Target |
|------|---------|--------|
| Insurance providers | 6 | 12+ (add local Nepali insurers) |
| Insurance products | 0 (just providers) | 20+ (specific policies) |
| Visa types | 5 | 8+ (business, student, crew, diplomat) |
| Permits | 13 | 18+ (filming, research, special events) |

### Phase 8: Safety, Rescue & Emergency
| What | Current | Target |
|------|---------|--------|
| Hospitals | 7 | 20+ (every district hospital) |
| Health posts (trekking) | 2 | 8+ (all HRA + KMCTH outreach) |
| Rescue services | 5 | 10+ |
| Police/Tourist police | 3 | 8+ |
| Embassies | 8 | 15+ |
| Pharmacies | 0 | 10+ (major cities + trekking routes) |
| Emergency hotlines | 0 (text only) | Node type for 100, 102, 1144, etc. |

### Phase 9: Finance & Communication
| What | Current | Target |
|------|---------|--------|
| ATMs | 3 | 15+ (every tourist hub) |
| Money exchanges | 2 | 8+ |
| Digital wallets | 3 | 5+ |
| WiFi hotspots | 0 | 10+ (with coverage quality) |
| Internet cafes | 0 | 5+ |
| Satellite phone rentals | 0 | 3+ |

### Phase 10: Local Services Layer
| What | Current | Target |
|------|---------|--------|
| Laundry | 0 | 5+ |
| Pharmacy | 0 | 10+ |
| Photography services | 0 | 5+ |
| Translation services | 0 | 3+ |
| Postal/courier | 0 | 3+ |
| Spa/Wellness | 0 | 8+ |
| Shopping zones | 0 | 10+ |

---

## New Relationship Types Needed

| Relationship | Purpose |
|-------------|---------|
| `[:OFFERS]` | ServiceProvider → multiple Services |
| `[:ROUTE_BETWEEN]` | TransportProvider → (City, City) with duration |
| `[:CONNECTS_TO]` | Trail segments between POIs |
| `[:CLOSED_DURING]` | Location/Pass → Season |
| `[:RESTRICTED_TO]` | POI → condition (e.g., "Hindus only") |
| `[:BORDER_CROSSING]` | LandBorder → neighboring country |
| `[:NEAREST_HOSPITAL]` | Pre-computed edge for emergency queries |
| `[:WIFI_COVERAGE]` | Location → connectivity level |
| `[:ALTITUDE_PROFILE]` | Trek → list of altitude checkpoints |

---

## New Node Types Needed

| Node Type | Purpose |
|-----------|---------|
| `LandBorder` | India/China/Tibet entry points |
| `CableCar` | Transport node (not just POI) |
| `Pharmacy` | Trekking medicine availability |
| `WiFiHotspot` | Connectivity nodes |
| `EmergencyHotline` | 100, 102, 1144 |
| `Equipment` | Trekking/climbing gear categories |
| `CoworkingSpace` | Digital nomad infrastructure |
| `LaundryService` | Basic tourist need |
| `ShoppingZone` | Tourist shopping areas |
| `Casino` | Entertainment venues |
| `EventVenue` | Concert halls, marathon routes |
| `Deity` | For temple [:DEDICATED_TO] relationships |
| `NationalPark` | Separate from POI for richer attributes |
| `Peak` | 8000m+ and NMA peaks with climbing data |
| `Trail` | Trek route segments |
| `Pass` | Mountain passes with seasonal closure |
| `Lake` | Rara, Phewa, Gokyo, Gosaikunda etc. |

---

## Execution Strategy

### Option A: Phased Cypher Generation (Recommended)
Generate one cypher file per phase. Each file is self-contained and idempotent.

```
08_geography_complete.cypher     (Phase 1)
09_accommodation_expanded.cypher (Phase 2)
10_dining_expanded.cypher        (Phase 3)
11_activities_expanded.cypher    (Phase 4)
12_service_providers.cypher      (Phase 5)
13_transport_expanded.cypher     (Phase 6)
14_insurance_legal.cypher        (Phase 7)
15_safety_expanded.cypher        (Phase 8)
16_finance_comms.cypher          (Phase 9)
17_local_services.cypher         (Phase 10)
18_cross_domain_rels.cypher      (wire everything together)
19_expanded_journeys.cypher      (10+ new tourist personas)
```

### Option B: Domain-at-a-Time with Claude Opus
Feed Claude Opus one domain at a time with the existing schema as context, and have it generate comprehensive data. This is the approach the prompt below is designed for.

---

## Key Principles for Data Quality

1. **Real data preferred** — Use actual hotel names, real coordinates, real prices (approximate is fine)
2. **Every node geo-anchored** — Must have `[:LOCATED_IN]` to at least one Location node
3. **Multi-service modeling** — Each provider gets multiple `[:OFFERS]` edges, not separate provider nodes
4. **Seasonal awareness** — Every activity/route has `[:BEST_DURING]` and `[:CLOSED_DURING]` where applicable
5. **Insurance chain complete** — Every high-risk activity traces to rescue → hospital → insurance
6. **Idempotent Cypher** — All MERGE-based, safe to re-run
7. **ID convention** — Follow existing patterns: `H-`, `R-`, `ACT-`, `POI-`, etc.
