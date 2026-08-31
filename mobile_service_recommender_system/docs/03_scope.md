# Chapter 3 — Scope of the Project

## 3.1 In Scope

### 3.1.1 Functional Scope

- Mobile client for **Android** and **iOS** using a single **Flutter** codebase.
- Three roles: **client**, **artisan**, **administrator**.
- Authentication: email/password, password reset, Google Sign-In (where platform supports).
- Client features: home feed, search, filters, recommendations, favorites, bookings, chat, notifications, profile, reviews.
- Artisan features: dashboard, service list, job requests, active jobs, earnings view, availability, chat, profile.
- Admin features: dashboard, user management, category management, complaints, announcements, reports (as implemented in routing layer).
- **Content-based recommender** with configurable weights in `AppConstants`.
- **Demo mode** with Lagos-oriented sample artisans and categories.

### 3.1.2 Technical Scope

- **Firebase:** Authentication, Firestore, Storage, Cloud Messaging; optional Cloud Functions for server-side triggers (documented as extension point).
- **State management:** Riverpod (`AuthNotifier`, `ThemeModeNotifier`, future feature providers).
- **Navigation:** go_router with shell routes per role.
- **Maps:** OpenStreetMap tiles (`flutter_map`); device GPS via `geolocator`.
- **Local caching:** SharedPreferences (onboarding, theme), Hive box constant defined for app data.

### 3.1.3 Geographic and Domain Scope

- Primary use cases illustrated with **Nigerian** cities (Lagos mainland, Ikeja, Lekki, Abuja examples in demo data).
- Service categories: plumbing, electrical, carpentry, tailoring, cleaning, and related home services.

## 3.2 Out of Scope

| Item | Rationale |
|------|-----------|
| Collaborative filtering / neural recommenders | Sparse data at cold start; project mandate is content-based. |
| iOS/Android native modules beyond Flutter plugins | Time and maintainability. |
| Full payment settlement and escrow | Optional Paystack stub only; not core to recommender thesis. |
| Web admin portal separate from mobile | Admin UI is in-app only. |
| Multi-language localisation beyond English | Future enhancement. |
| Offline-first sync of entire Firestore | Demo mode covers defence without network; full offline sync is not implemented. |

## 3.3 Assumptions

- Users have smartphones with GPS and intermittent internet (typical urban Nigerian usage).
- Artisans provide accurate location and service descriptions; admin moderation reduces fraud.
- Firebase free/spark tier or institutional billing is available for testing.
- Supervisors evaluate **design, implementation quality, and recommendation logic**, not commercial scale.

## 3.4 Constraints

- **Time:** Single academic semester / final-year timeline.
- **Team size:** Typically one student (adjust if group project).
- **Hardware:** Developer machine + physical device or emulator.
- **Security:** Firestore security rules must be tightened before public launch (development rules may be permissive).

## 3.5 Deliverables

1. Source code repository (`mobile_service_recommender_system`).
2. Documentation set under `docs/`.
3. Bound project report (see `PROJECT_REPORT_OUTLINE.md`).
4. Demonstration APK/IPA or live demo in **demo mode** or Firebase test project.
5. Test evidence (manual test cases + unit tests where implemented).

## 3.6 Boundaries Diagram (Conceptual)

```
[ Client App ] ──► [ Firebase BaaS ] ◄── [ Artisan App ]
                         │
                         ├── Auth
                         ├── Firestore (data)
                         ├── Storage (media)
                         └── FCM (notifications)
[ Admin App ] ───────────┘

On-device: RecommendationEngine (ranking), GeoUtils (distance)
Out of box: External payment gateway (Paystack), OSM tile servers
```

---

*Document version: 1.0 — ArtisanLink final-year project documentation.*
