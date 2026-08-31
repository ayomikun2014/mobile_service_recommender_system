# Chapter 13 — Application Service Layer API Reference

## 13.1 Introduction

ArtisanLink does not expose a public REST API; the **service layer** in `lib/services/` acts as the internal application API consumed by Riverpod providers and screens. This document specifies contracts, parameters, and side effects for each service class.

**Demo mode:** When `FirebaseService.isDemoMode == true`, persistence uses in-memory data; method signatures are unchanged.

---

## 13.2 FirebaseService

| Method / property | Signature | Description |
|-------------------|-----------|-------------|
| `initialize` | `Future<bool> initialize({FirebaseOptions? options})` | Initialises Firebase; returns whether demo mode is active. |
| `isDemoMode` | `bool` | True if Firebase unavailable. |
| `isInitialized` | `bool` | True after first init attempt. |
| `forceDemoModeForTesting` | `void forceDemoModeForTesting()` | Test hook. |

---

## 13.3 AuthService

| Method | Parameters | Returns | Description |
|--------|------------|---------|-------------|
| `register` | email, password, displayName, role | `Future<UserModel>` | Creates Auth user + profile stub. |
| `login` | email, password | `Future<UserModel>` | Signs in; demo maps email pattern to role. |
| `logout` | — | `Future<void>` | Clears session. |
| `resetPassword` | email | `Future<void>` | Sends reset email (no-op demo). |
| `sendEmailVerification` | — | `Future<void>` | Triggers verification email. |
| `googleSignIn` | — | `Future<UserModel?>` | Google OAuth flow. |
| `deleteAccount` | — | `Future<void>` | Deletes Auth user. |
| `authStateChanges` | — | `Stream<User?>` | Firebase auth stream. |
| `demoUserStream` | — | `Stream<UserModel?>` | Demo session stream. |

---

## 13.4 RecommendationEngine

| Method | Parameters | Returns | Description |
|--------|------------|---------|-------------|
| `recommendForClient` | artisans, client, userLat, userLng, optional category/price filters | `List<RankedArtisan>` | Weighted content-based ranking. |
| `nearbyArtisans` | artisans, userLat, userLng, maxKm | `List<RankedArtisan>` | Distance-sorted within radius. |
| `topRated` | artisans, limit | `List<RankedArtisan>` | By rating and review count. |
| `mostBooked` | artisans, limit | `List<RankedArtisan>` | By total bookings. |
| `recentlyActive` | artisans, limit | `List<RankedArtisan>` | By lastActiveAt. |
| `newArtisans` | artisans, limit | `List<RankedArtisan>` | By createdAt. |

**RankedArtisan fields:** `artisan`, `score`, `distanceKm?`, `reason?`.

---

## 13.5 BookingService

| Method | Parameters | Returns | Description |
|--------|------------|---------|-------------|
| `create` | `BookingModel` | `Future<BookingModel>` | Inserts booking; status pending. |
| `accept` | bookingId | `Future<BookingModel>` | Status → accepted. |
| `reject` | bookingId | `Future<BookingModel>` | Status → rejected. |
| `cancel` | bookingId | `Future<BookingModel>` | Status → cancelled. |
| `startProgress` | bookingId | `Future<BookingModel>` | Status → inProgress. |
| `complete` | bookingId | `Future<BookingModel>` | Status → completed. |
| `reschedule` | bookingId, newTime | `Future<BookingModel>` | Updates schedule. |
| `getById` | id | `Future<BookingModel?>` | Single fetch. |
| `streamByRole` | userId, role | `Stream<List<BookingModel>>` | Client or artisan booking list. |

**Collection:** `FirestoreConstants.bookings`.

---

## 13.6 ChatService

| Method | Parameters | Returns | Description |
|--------|------------|---------|-------------|
| `getOrCreateChat` | userIdA, userIdB | `Future<ChatThread>` | Deterministic chat id from sorted uids. |
| `sendText` | chatId, senderId, text | `Future<MessageModel>` | Persists text message. |
| `sendImage` | chatId, senderId, imageUrl | `Future<MessageModel>` | Persists image message. |
| `markRead` | chatId, userId | `Future<void>` | Resets unread for user. |
| `setTyping` | chatId, userId, isTyping | `Future<void>` | Typing indicator (optional UI). |
| `streamMessages` | chatId | `Stream<List<MessageModel>>` | Real-time messages. |
| `streamThreadsForUser` | userId | `Stream<List<ChatThread>>` | Inbox. |

---

## 13.7 LocationService

| Method | Returns | Description |
|--------|---------|-------------|
| `requestPermission` | `Future<bool>` | OS location permission. |
| `isServiceEnabled` | `Future<bool>` | GPS enabled check. |
| `getCurrentPosition` | `Future<Position>` | Current fix. |
| `reverseGeocode` | `Future<String?>` | Lat/lng → address string. |
| `streamPosition` | `Stream<Position>` | Periodic updates (default 30s). |

---

## 13.8 StorageService

| Method | Returns | Description |
|--------|---------|-------------|
| `uploadProfileImage` | `Future<String>` | Download URL. |
| `uploadBusinessImage` | `Future<String>` | Artisan gallery. |
| `uploadChatImage` | `Future<String>` | Chat attachment. |
| `uploadBookingImage` | `Future<String>` | Job photo. |
| `deleteByUrl` | `Future<void>` | Remove object by URL. |

---

## 13.9 NotificationService

| Method | Description |
|--------|-------------|
| `initialize` | FCM + local notification channels. |
| `saveToken` | Gets FCM token and persists via callback. |
| `showLocalNotification` | Displays local notification. |
| `cachedToken` | Last token string. |

---

## 13.10 PaymentService

| Method | Description |
|--------|-------------|
| `generateReference` | Paystack-style reference string. |
| `initiatePayment` | Creates `PaymentModel` pending record. |
| `verifyPayment` | Verifies with Paystack when `useLivePaystack`; else demo success. |

**Note:** `useLivePaystack = false` by default; secret key must not ship in client.

---

## 13.11 LocalStorageService

| Method | Description |
|--------|-------------|
| `init` | Loads SharedPreferences. |
| `setOnboardingComplete` / getter | Onboarding flag. |
| `setThemeMode` / getter | Theme persistence. |
| `getRecentSearches` / `addRecentSearch` / `clearRecentSearches` | Search history. |

---

## 13.12 GeoUtils (Utility API)

| Method | Description |
|--------|-------------|
| `distanceKm` | Haversine distance between two points. |
| `proximityScore` | Normalised score for recommendation. |
| `filterNearby` | Filter list by radius. |
| `sortByDistance` | Sort by ascending km. |
| `isWithinRadius` | Boolean proximity check. |

---

## 13.13 Validators

| Method | Description |
|--------|-------------|
| Email, password, phone, required field validators | Used by auth and profile forms; return error string or null. |

---

## 13.14 Error Handling Convention

- Services throw `Exception` or `StateError` for unrecoverable cases (e.g., booking not found).
- UI catches and displays `AppStrings.errorGeneric` or specific message.
- Network/Firebase errors logged via `debugPrint` in demo fallback paths.

---

## 13.15 Future Repository Layer (Extension)

A dedicated `ArtisanRepository` / `ClientRepository` may wrap Firestore queries; current architecture accesses Firestore directly inside services. Document any refactor in version 1.1 of this file.

---

*Document version: 1.0 — ArtisanLink final-year project documentation.*
