# Chapter 6 — System Architecture

## 6.1 Architectural Style

ArtisanLink adopts a **layered architecture** aligned with **MVVM** and **clean architecture** principles common in Flutter production apps:

| Layer | Responsibility | Key locations |
|-------|----------------|---------------|
| **Presentation** | Widgets, screens, navigation | `lib/screens/`, `lib/widgets/`, `lib/routes/` |
| **ViewModel / State** | UI state, async orchestration | `lib/providers/` (Riverpod `StateNotifier`) |
| **Domain** | Models, validation, pure logic | `lib/models/`, `lib/utils/validators.dart`, `RecommendationEngine` |
| **Data** | Firebase, local storage, demo stubs | `lib/services/`, `lib/database/` |

Dependency rule: **Presentation → Providers → Services → Firebase/SDK**, with domain models passed upward.

---

## 6.2 High-Level Component Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                    Presentation Layer                        │
│  Splash │ Onboarding │ Auth │ ClientShell │ ArtisanShell │
│  AdminShell │ Map │ Chat │ Booking │ Review │ Settings       │
└───────────────────────────┬─────────────────────────────────┘
                            │ Riverpod watch/read
┌───────────────────────────▼─────────────────────────────────┐
│              Application State (Providers)                   │
│  AuthNotifier │ ThemeModeNotifier │ (feature providers)      │
└───────────────────────────┬─────────────────────────────────┘
                            │
┌───────────────────────────▼─────────────────────────────────┐
│                    Service Layer (API)                       │
│ AuthService │ BookingService │ ChatService │ StorageService  │
│ LocationService │ NotificationService │ PaymentService       │
│ FirebaseService │ LocalStorageService │ RecommendationEngine │
└───────────────────────────┬─────────────────────────────────┘
                            │
        ┌───────────────────┼───────────────────┐
        ▼                   ▼                   ▼
   Firebase Auth      Cloud Firestore     Firebase Storage
        │                   │                   │
        └───────────────────┴───────────────────┘
                            │
                     Firebase Cloud Messaging
                            │
              External: OSM tiles, Paystack API (optional)
```

---

## 6.3 Client Application Structure

### 6.3.1 Navigation

- **go_router** centralises paths in `AppRoutes`.
- **StatefulShellRoute** provides bottom navigation for client, artisan, and admin roles without losing stack state.
- Deep links: artisan detail `/client/artisan/:id`, booking `/booking/:id`, chat `/chat/:threadId`.

### 6.3.2 State Management (Riverpod)

- `AuthNotifier` exposes authentication state to `AuthGate` for redirect logic.
- `ThemeModeNotifier` persists light/dark/system theme via `LocalStorageService`.
- Feature screens may introduce `FutureProvider` / `StreamProvider` wrappers around services (pattern for extension).

### 6.3.3 Theming

- `AppTheme`, `AppColors`, `AppTextStyles`, `google_fonts` for consistent branding.

---

## 6.4 Recommendation Subsystem Architecture

The recommender is **embedded in the mobile app** (not a separate microservice) for:

- Low latency on repeated ranking during scroll/search.
- Offline demo ranking over `DemoData.artisans`.

```
ClientModel + GPS + optional filters
        │
        ▼
List<ArtisanModel> (approved, in radius)
        │
        ▼
RecommendationEngine.recommendForClient()
        │  per artisan: feature scores × weights
        ▼
List<RankedArtisan> sorted by score DESC
        │
        ▼
UI: ArtisanCard, sections (Recommended, Nearby, Top rated)
```

Supplementary list methods (`nearbyArtisans`, `topRated`, `mostBooked`, `recentlyActive`, `newArtisans`) support curated home sections without full weighted score.

---

## 6.5 Firebase Integration Architecture

| Concern | Component |
|---------|-----------|
| Identity | `AuthService` ↔ Firebase Auth |
| Documents | Services ↔ Firestore collections (`FirestoreConstants`) |
| Files | `StorageService` ↔ Firebase Storage paths |
| Push | `NotificationService` ↔ FCM + `flutter_local_notifications` |
| Bootstrap | `FirebaseService.initialize()` sets demo vs live mode |

Optional **Cloud Functions** (extension): onReviewCreate → recompute `averageRating`; onBookingComplete → send FCM—documented in `09_firebase_architecture.md`.

---

## 6.6 Demo Mode Architecture

When Firebase is unavailable:

- `FirebaseService.isDemoMode == true`
- Services mirror Firestore APIs using in-memory lists/maps (`DemoData`, `_demoBookings`, `_demoMessages`).
- Enables viva/demo without exposing production credentials.

---

## 6.7 Security Architecture

- **Authentication boundary:** All Firestore writes require Firebase Auth uid (production rules).
- **Authorisation:** Role stored in `users/{uid}.role`; admin screens gated in router redirect.
- **Client-side ranking:** No sensitive logic hidden; security relies on data access rules, not obscurity.

---

## 6.8 Deployment View

| Node | Artifact |
|------|----------|
| User device | Flutter release APK/IPA |
| Google/Firebase cloud | Auth, Firestore, Storage, FCM |
| Map tiles | OpenStreetMap contributors (network) |
| Optional | Paystack REST API |

See `10_deployment_guide.md`.

---

## 6.9 Design Patterns Used

| Pattern | Usage |
|---------|--------|
| Singleton (de facto) | `FirebaseService`, `DemoData` static data |
| Repository-like services | `BookingService`, `ChatService` abstract Firestore |
| DTO / Model | `ArtisanModel`, `BookingModel` with `fromFirestore` / `toMap` |
| Strategy (weights) | Tunable constants in `AppConstants` for recommendation |
| Observer | Riverpod + Firestore `Stream` for bookings/messages |

---

## 6.10 Related Diagrams

- Use cases: `docs/diagrams/use_case.md`
- Sequence (booking, recommend): `docs/diagrams/sequence_diagram.md`
- Class diagram: `docs/diagrams/class_diagram.md`
- DFD: `docs/diagrams/dfd.md`

---

*Document version: 1.0 — ArtisanLink final-year project documentation.*
