# Chapter 5 — System Analysis

## 5.1 Introduction

System analysis compares **existing practices** for connecting clients and artisans with the **proposed ArtisanLink solution**, identifying gaps that motivate mobile, cloud, and recommender components.

---

## 5.2 Existing System (As-Is)

### 5.2.1 Description

The prevailing “system” is informal and fragmented:

| Channel | How it works | Limitations |
|---------|--------------|-------------|
| Word of mouth | Client asks neighbours for artisan contacts | Slow; coverage limited to personal network |
| Social media (WhatsApp, Facebook, Instagram) | Posts in groups; direct messaging | No structured booking; trust unverified |
| Street / market presence | Artisans wait at known locations | Inefficient; poor for urgent home visits |
| Generic classified apps | Listings without trade-specific metadata | Weak ranking; no preference-aware matching |
| Phone directories | Call centre style lists | Outdated; no ratings or geo search |

### 5.2.2 Data Flow (Informal)

```
Client need → Ask network → Contact artisan → Negotiate price
           → Artisan travels → Cash payment → Optional repeat via memory
```

No central datastore, no audit trail, no consistent review model.

### 5.2.3 Problems Identified

1. **No unified profile** — Skills, prices, and service areas are inconsistent.
2. **No proximity-aware search** — Clients in Lagos Island may unknowingly hire artisans far across mainland traffic.
3. **No intelligent ranking** — Users cannot compare artisans on multiple criteria simultaneously.
4. **Weak accountability** — Disputes lack structured complaints workflow.
5. **Digital divide for artisans** — Skilled workers without marketing skills remain invisible.

---

## 5.3 Proposed System (To-Be)

### 5.3.1 Description

ArtisanLink provides a **single mobile platform** with:

- Registered **identities** (Firebase Auth + Firestore profiles).
- **Structured catalogue** of categories and artisan services.
- **Content-based recommender** scoring each artisan for each client context.
- **Booking state machine** and **chat** for coordination.
- **Admin moderation** for quality control.

### 5.3.2 Data Flow (Proposed)

```
Client opens app → GPS location + client preferences loaded
                → Firestore fetch approved artisans
                → RecommendationEngine ranks list
                → Client selects artisan → Booking created
                → Artisan accepts → Job completed → Review updates rating
                → Preferences (favorites, search history) refine future scores
```

### 5.3.3 Comparison Matrix

| Criterion | Existing (Informal) | Proposed (ArtisanLink) |
|-----------|---------------------|-------------------------|
| Discovery time | Hours–days | Minutes (ranked list) |
| Location awareness | Manual description | GPS + map + distance score |
| Quality signal | Anecdotal | Ratings + reviews + admin verification |
| Booking record | None / chat logs | Firestore booking documents |
| Personalisation | None | Content-based weights + client prefs |
| Scalability | Low | Cloud-backed (Firebase) |
| Cost to artisan | High marketing effort | Profile once; platform visibility |

---

## 5.4 Feasibility Analysis

### 5.4.1 Technical Feasibility

- **Flutter** enables one codebase for Android/iOS.
- **Firebase** removes need for custom server administration during development.
- **Content-based filtering** runs on-device with O(n) scoring over artisan list—feasible for thousands of records with pagination.

### 5.4.2 Economic Feasibility

- Development uses free-tier Firebase and open-source map tiles suitable for academic projects.
- Optional Paystack fees apply only if payments go live.

### 5.4.3 Operational Feasibility

- Artisans familiar with smartphones can manage availability toggles and job requests.
- Demo mode allows training and defence without live backend costs.

---

## 5.5 Requirements Traceability (Analysis → Design)

| Analysis gap | Design response |
|--------------|-----------------|
| Poor discovery | `RecommendationEngine`, search, categories |
| Trust | Reviews, admin approval, verification flags |
| Coordination | `BookingService`, `ChatService`, notifications |
| Distance | `LocationService`, `GeoUtils`, map screen |
| Cold-start data | Content-based features (no collaborative matrix) |

---

## 5.6 Context Diagram (Reference)

See `docs/diagrams/dfd.md` — Context level: **Client**, **Artisan**, **Admin** interact with **ArtisanLink Mobile App**, which exchanges data with **Firebase** and **External Services** (OSM tiles, FCM, optional Paystack).

---

*Document version: 1.0 — ArtisanLink final-year project documentation.*
