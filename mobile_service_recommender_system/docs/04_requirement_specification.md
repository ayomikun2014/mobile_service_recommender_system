# Chapter 4 — Requirement Specification

## 4.1 Introduction

This document specifies functional and non-functional requirements for **ArtisanLink**. Requirements are traced to modules in `lib/services/`, `lib/screens/`, and `lib/models/`.

**Convention:** `FR` = functional requirement, `NFR` = non-functional requirement.

---

## 4.2 Stakeholders

| Stakeholder | Interest |
|-------------|----------|
| Client (end user) | Find and book artisans quickly with trustworthy rankings |
| Artisan (provider) | Receive relevant job requests; manage reputation |
| Platform admin | Moderate users, resolve disputes, publish announcements |
| Developer / student | Maintainable architecture and demonstrable recommender |
| Supervisor / examiner | Clear mapping from theory to implementation |

---

## 4.3 Functional Requirements

### 4.3.1 Authentication & Authorisation

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-A1 | The system shall allow users to register with email, password, full name, phone, and role (client or artisan). | Must |
| FR-A2 | The system shall authenticate users via Firebase Auth (email/password). | Must |
| FR-A3 | The system shall support Google Sign-In where the platform permits. | Should |
| FR-A4 | The system shall send email verification after registration (Firebase). | Should |
| FR-A5 | The system shall allow password reset via email link. | Must |
| FR-A6 | The system shall route authenticated users to client, artisan, or admin shells based on `UserModel.role`. | Must |
| FR-A7 | The system shall support demo authentication without Firebase when `FirebaseService.isDemoMode` is true. | Must |

### 4.3.2 Client — Discovery & Recommendation

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-C1 | The system shall display service categories (plumbing, electrical, etc.). | Must |
| FR-C2 | The system shall search artisans by keyword and category. | Must |
| FR-C3 | The system shall rank artisans using `RecommendationEngine.recommendForClient` with weighted content features. | Must |
| FR-C4 | The system shall show auxiliary lists: nearby, top rated, most booked, recently active, new artisans. | Should |
| FR-C5 | The system shall display human-readable recommendation reasons (e.g., “Very close to you”). | Should |
| FR-C6 | The system shall filter artisans beyond maximum distance (default 50 km, client preference override). | Must |
| FR-C7 | The system shall exclude unapproved or suspended artisans from recommendations. | Must |
| FR-C8 | The system shall show artisan detail: services, gallery, ratings, location. | Must |
| FR-C9 | The system shall allow adding/removing favorites (persisted in client profile / favorites collection). | Should |

### 4.3.3 Client — Booking & Reviews

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-B1 | The system shall create bookings with service, schedule, location, description, and optional images. | Must |
| FR-B2 | Booking status shall follow: pending, accepted, inProgress, completed, cancelled, rejected. | Must |
| FR-B3 | Clients shall view booking history and booking detail. | Must |
| FR-B4 | Clients shall submit reviews (1–5 stars, comment, optional photos) after completed bookings. | Must |
| FR-B5 | Reviews shall update artisan aggregate rating (via service or Cloud Function). | Should |

### 4.3.4 Artisan — Operations

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-R1 | Artisans shall maintain business profile, services, pricing, and gallery. | Must |
| FR-R2 | Artisans shall toggle availability (online/offline). | Must |
| FR-R3 | Artisans shall accept, reject, start, complete, or cancel bookings per policy. | Must |
| FR-R4 | Artisans shall view earnings summary linked to completed jobs/payments. | Should |
| FR-R5 | New artisan accounts shall require admin approval (`isApproved`) before public listing. | Must |

### 4.3.5 Communication & Notifications

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-M1 | The system shall provide one-to-one chat threads between client and artisan. | Must |
| FR-M2 | Messages shall be stored in Firestore (`chats` / subcollection or `messages`). | Must |
| FR-M3 | The system shall register FCM tokens on the user document. | Should |
| FR-M4 | The system shall display in-app notification list and local notifications for foreground events. | Should |

### 4.3.6 Administration

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-D1 | Admins shall view dashboard statistics. | Should |
| FR-D2 | Admins shall approve, verify, or suspend artisans. | Must |
| FR-D3 | Admins shall manage categories and announcements. | Should |
| FR-D4 | Admins shall view and resolve complaints. | Should |

### 4.3.7 Maps & Location

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-L1 | The system shall request location permission and read GPS coordinates. | Must |
| FR-L2 | The system shall reverse-geocode coordinates to address where needed. | Should |
| FR-L3 | The map screen shall plot artisan markers using OpenStreetMap tiles. | Must |

### 4.3.8 Media & Storage

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-S1 | Users shall upload profile and business images to Firebase Storage (or stub URL in demo). | Should |
| FR-S2 | Booking attachments shall upload to Storage paths under `bookings/`. | Could |

### 4.3.9 Payments (Optional Module)

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-P1 | The system may initiate Paystack payment references and verify transactions. | Could |
| FR-P2 | In demo mode, payment verification shall succeed without network. | Could |

---

## 4.4 Non-Functional Requirements

### 4.4.1 Performance

| ID | Requirement |
|----|-------------|
| NFR-P1 | Recommendation ranking for ≤500 artisans shall complete on-device in under 500 ms on mid-range Android. |
| NFR-P2 | Firestore queries shall use pagination (`pageSize` = 20) for long lists. |
| NFR-P3 | UI shall show shimmer/loading states during network operations. |

### 4.4.2 Usability

| ID | Requirement |
|----|-------------|
| NFR-U1 | Onboarding shall explain find-book-grow value proposition in ≤3 screens. |
| NFR-U2 | Primary actions shall be reachable within two taps from role home. |
| NFR-U3 | Error messages shall be plain English (`AppStrings.errorGeneric`, network errors). |

### 4.4.3 Reliability & Availability

| ID | Requirement |
|----|-------------|
| NFR-R1 | App shall not crash when Firebase is missing; demo mode shall activate. |
| NFR-R2 | Failed uploads shall surface retry affordances. |

### 4.4.4 Security

| ID | Requirement |
|----|-------------|
| NFR-S1 | Passwords shall meet minimum length validation (`Validators`). |
| NFR-S2 | Firestore security rules shall restrict writes by authenticated uid and role (production). |
| NFR-S3 | Admin routes shall be inaccessible to non-admin roles. |
| NFR-S4 | Paystack secret keys shall not be embedded in client release builds. |

### 4.4.5 Maintainability

| ID | Requirement |
|----|-------------|
| NFR-M1 | Business logic shall reside in `services/` and `recommendation_engine.dart`, not in widgets. |
| NFR-M2 | Collection and field names shall be centralised in `FirestoreConstants` / `FirestoreCollections`. |

### 4.4.6 Compatibility

| ID | Requirement |
|----|-------------|
| NFR-C1 | Support Android API 21+ and current iOS versions supported by Flutter 3.x. |
| NFR-C2 | Support portrait orientation for primary workflows. |

### 4.4.7 Legal & Ethical (Design-Level)

| ID | Requirement |
|----|-------------|
| NFR-L1 | Display terms/privacy links in settings (placeholders acceptable for academic demo). |
| NFR-L2 | Collect only data necessary for matching and bookings (profile, location, messages). |

---

## 4.5 Use Case Summary

Detailed use case diagram: `docs/diagrams/use_case.md`.

Primary use cases: Register, Login, View Recommendations, Search Artisans, Create Booking, Manage Booking, Chat, Submit Review, Manage Services (artisan), Moderate Users (admin).

---

*Document version: 1.0 — ArtisanLink final-year project documentation.*
