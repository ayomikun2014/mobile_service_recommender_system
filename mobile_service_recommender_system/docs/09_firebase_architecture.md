# Chapter 9 — Firebase Architecture

## 9.1 Purpose

This chapter describes how **Firebase** products compose the ArtisanLink backend-as-a-service (BaaS) and how the Flutter client interacts with them through the service layer.

---

## 9.2 Firebase Products Used

| Product | Role in ArtisanLink |
|---------|---------------------|
| **Firebase Authentication** | Email/password, Google Sign-In, password reset, email verification |
| **Cloud Firestore** | Primary database for users, artisans, bookings, chat, reviews |
| **Firebase Storage** | Profile photos, business gallery, booking attachments |
| **Firebase Cloud Messaging (FCM)** | Push notifications for booking and chat events |
| **Firebase Core** | Initialisation, project configuration |
| **Cloud Functions** (optional) | Server triggers: rating aggregation, admin alerts |

---

## 9.3 Project Topology

```
┌──────────────────────────────────────────┐
│           Firebase Project                │
│  (e.g. artisanlink-dev)                   │
├──────────────────────────────────────────┤
│ Authentication │ Firestore │ Storage │ FCM │
└──────────────────────────────────────────┘
         ▲                    ▲
         │    HTTPS / SDK    │
┌────────┴────────────────────┴──────────┐
│     ArtisanLink Flutter App             │
│  FirebaseService │ AuthService │ …       │
└──────────────────────────────────────────┘
```

**Environments:** Use separate Firebase projects for `development` and `production` (recommended for final-year: at minimum one test project).

---

## 9.4 Initialization Flow

1. App startup calls `FirebaseService.initialize(options: DefaultFirebaseOptions.currentPlatform)` (when `flutterfire configure` is used).
2. On success: `isDemoMode = false`; services use live `FirebaseAuth.instance`, `FirebaseFirestore.instance`.
3. On failure or missing config: `isDemoMode = true`; services delegate to in-memory structures.

---

## 9.5 Authentication Architecture

| Flow | Firebase API | App component |
|------|--------------|---------------|
| Register | `createUserWithEmailAndPassword` | `AuthService.register` |
| Login | `signInWithEmailAndPassword` | `AuthService.login` |
| Google | `GoogleSignIn` + credential | `AuthService.googleSignIn` |
| Reset | `sendPasswordResetEmail` | `AuthService.resetPassword` |
| Logout | `signOut` | `AuthService.logout` |

After Auth, app loads or creates `users/{uid}` and role-specific `clients/{uid}` or `artisans/{uid}`.

---

## 9.6 Firestore Access Patterns

| Service | Collections | Access style |
|---------|-------------|--------------|
| `BookingService` | `bookings` | CRUD + `streamByRole` |
| `ChatService` | `chats`, messages | `getOrCreateChat`, message streams |
| (Future) Artisan repository | `artisans` | Query `isApproved == true` |
| Admin screens | multiple | Moderation updates |

**Denormalisation:** Booking stores `clientName` and `artisanName` to avoid extra reads in list views—acceptable for read-heavy mobile UX.

---

## 9.7 Storage Architecture

`StorageService` paths (examples):

| Path | Content |
|------|---------|
| `profiles/{userId}/{uuid}.jpg` | User avatar |
| `business/{artisanId}/{uuid}.jpg` | Gallery |
| `bookings/{bookingId}/{uuid}.jpg` | Job photos |

Upload returns download URL stored in Firestore document fields.

**Demo mode:** Returns placeholder URLs without uploading.

---

## 9.8 Messaging Architecture

### 9.8.1 FCM

1. `NotificationService.initialize()` requests permission (iOS/Android 13+).
2. Token retrieved via `FirebaseMessaging.instance.getToken()`.
3. Token saved to `users/{uid}.fcmToken` on login/profile update.

### 9.8.2 Local Notifications

`flutter_local_notifications` displays foreground messages on Android/iOS when app is open.

### 9.8.3 Triggers (Extension — Cloud Functions)

Example pseudo-flow:

```
onWrite bookings/{id} where status changed
  → send FCM to artisan or client token
```

Document in report as future production hardening.

---

## 9.9 Security Rules (Guidance)

Production rules must enforce:

- Authenticated read for public artisan profiles.
- Write `users/{uid}` only if `request.auth.uid == uid`.
- Write `bookings` only if auth uid is client or artisan on document.
- Admin role via custom claims **or** Firestore `users.role == admin` checked in rules (custom claims preferred for rules simplicity).

**Academic demo:** Test mode rules with expiry are acceptable only in private test projects—never for public launch.

---

## 9.10 Firebase vs On-Device Logic

| Logic | Location | Rationale |
|-------|----------|-----------|
| Recommendation scoring | **Device** (`RecommendationEngine`) | Latency, demo mode |
| Auth | Firebase Auth | Security |
| Data authority | Firestore | Multi-user sync |
| Payment verification | Server-side ideal; stub on device for demo | Secret key protection |

---

## 9.11 Monitoring and Analytics (Optional)

- Enable **Firebase Crashlytics** for crash reports.
- **Analytics** events: `search`, `booking_created`, `recommendation_impression`.

Not required for minimum academic deliverable but strengthens evaluation chapter.

---

## 9.12 Cost Considerations (Spark Plan)

- Firestore: charged by reads/writes; use pagination and caching.
- Storage: gallery images dominate; compress uploads in `ImageHelper`.
- FCM: free for standard messaging.

---

*Document version: 1.0 — ArtisanLink final-year project documentation.*
