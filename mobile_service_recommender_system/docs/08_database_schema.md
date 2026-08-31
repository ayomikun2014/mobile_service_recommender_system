# Chapter 8 — Database Schema (Cloud Firestore)

## 8.1 Overview

ArtisanLink uses **Google Cloud Firestore** (NoSQL document database) as the primary persistence layer. Collection names are centralised in `FirestoreConstants` and `FirestoreCollections`. Documents use **snake-case field names** in maps produced by model `toMap()` methods.

**Identity key:** Firebase Auth `uid` aligns with document IDs for `users`, and foreign keys in related documents.

---

## 8.2 Entity–Relationship Description (Logical)

| Entity | Description | Relationships |
|--------|-------------|---------------|
| **User** | Authentication identity and core profile | 1:1 with Client or Artisan profile (by role) |
| **Client** | Preference data for recommendation | N:1 User; M:N Artisans via favorites |
| **Artisan** | Business profile and services | N:1 User; 1:N Bookings, Reviews |
| **Category** | Trade taxonomy | 1:N Artisans/Services (by category id) |
| **Booking** | Service request instance | N:1 Client, N:1 Artisan |
| **Review** | Post-job feedback | N:1 Booking, N:1 Artisan |
| **Chat** | Conversation metadata | N:2 Users (client–artisan pair) |
| **Message** | Chat payload | N:1 Chat |
| **Notification** | In-app alerts | N:1 User |
| **Favorite** | Saved artisan | N:1 Client, N:1 Artisan |
| **Payment** | Transaction record | N:1 Booking (optional) |
| **Complaint** | Dispute / report | N:1 Users |
| **Announcement** | Admin broadcast | — |
| **AdminStats** | Aggregated metrics | — |

See `docs/diagrams/er_diagram.md` for Mermaid ER notation.

---

## 8.3 Collections and Fields

### 8.3.1 `users`

| Field | Type | Description |
|-------|------|-------------|
| `uid` | string | Document ID = Auth uid |
| `email` | string | Login email |
| `fullName` | string | Display name |
| `phone` | string | E.164 or local format |
| `photoUrl` | string | Profile image URL |
| `role` | string | `client` \| `artisan` \| `admin` |
| `address` | string | Text address |
| `latitude` | number | WGS84 |
| `longitude` | number | WGS84 |
| `isActive` | boolean | Account enabled |
| `isEmailVerified` | boolean | Auth verification |
| `createdAt` | timestamp | Registration |
| `updatedAt` | timestamp | Last profile change |
| `fcmToken` | string | Latest FCM device token |

### 8.3.2 `clients`

Document ID = `userId`.

| Field | Type | Description |
|-------|------|-------------|
| `userId` | string | FK → users |
| `preferredCategories` | array\<string\> | e.g. `Plumbing`, `Electrical` |
| `favoriteArtisanIds` | array\<string\> | Artisan user IDs |
| `searchHistory` | array\<string\> | Recent queries |
| `preferredPriceMin` | number | ₦ lower bound |
| `preferredPriceMax` | number | ₦ upper bound |
| `preferredMaxDistanceKm` | number | Search radius |

### 8.3.3 `artisans`

Document ID = artisan `userId`.

| Field | Type | Description |
|-------|------|-------------|
| `userId` | string | FK → users |
| `businessName` | string | Trade name |
| `description` | string | Bio |
| `logoUrl` | string | Brand image |
| `galleryImages` | array\<string\> | Portfolio URLs |
| `categories` | array\<string\> | Trade labels |
| `services` | array\<map\> | Embedded `ServiceItem` maps |
| `yearsOfExperience` | number | Integer |
| `certificates` | array\<string\> | Credential URLs or labels |
| `isAvailable` | boolean | Online for jobs |
| `isVerified` | boolean | Admin verification |
| `isApproved` | boolean | Listed publicly |
| `status` | string | e.g. pending, active, suspended |
| `averageRating` | number | 0–5 aggregate |
| `totalReviews` | number | Count |
| `totalBookings` | number | Count |
| `completedJobs` | number | Count |
| `basePrice` | number | Reference price (₦) |
| `latitude` | number | Business location |
| `longitude` | number | Business location |
| `address` | string | Street |
| `city` | string | e.g. Lagos |
| `lastActiveAt` | timestamp | Activity signal |
| `createdAt` | timestamp | Registration |

**Embedded `services[]` map:**

| Field | Type |
|-------|------|
| `id`, `name`, `categoryId`, `categoryName` | string |
| `price` | number |
| `description`, `unit` | string |

### 8.3.4 `categories`

| Field | Type | Description |
|-------|------|-------------|
| `id` | string | Slug |
| `name` | string | Display name |
| `icon` | string | Icon key |
| `description` | string | Help text |
| `sortOrder` | number | UI ordering |
| `isActive` | boolean | Visible |

### 8.3.5 `bookings`

| Field | Type | Description |
|-------|------|-------------|
| `id` | string | UUID |
| `clientId` | string | FK users |
| `artisanId` | string | FK users |
| `serviceId` | string | Service reference |
| `serviceName` | string | Denormalised |
| `categoryId` | string | Denormalised |
| `description` | string | Job details |
| `images` | array\<string\> | Attachment URLs |
| `scheduledDate` | timestamp | Appointment date |
| `scheduledTime` | string | e.g. `10:00` |
| `status` | string | pending … completed |
| `price` | number | Agreed amount |
| `address` | string | Job site |
| `latitude`, `longitude` | number | Job site GPS |
| `clientName`, `artisanName` | string | Denormalised |
| `createdAt`, `updatedAt` | timestamp | Audit |
| `cancellationReason` | string | Optional |
| `rejectionReason` | string | Optional |

### 8.3.6 `reviews`

| Field | Type | Description |
|-------|------|-------------|
| `id` | string | UUID |
| `bookingId` | string | FK |
| `clientId`, `artisanId` | string | FK |
| `rating` | number | 1–5 |
| `comment` | string | Text |
| `photos` | array\<string\> | URLs |
| `clientName` | string | Denormalised |
| `createdAt` | timestamp | — |

**Index suggestion:** composite `(artisanId, createdAt desc)`.

### 8.3.7 `chats`

Document ID: sorted `{userIdA}_{userIdB}`.

| Field | Type | Description |
|-------|------|-------------|
| `participants` | array\<string\> | Two uids |
| `lastMessage` | string | Preview |
| `lastMessageAt` | timestamp | Sort key |
| `unreadCounts` | map | uid → count |

**Subcollection `messages`** (recommended pattern):

| Field | Type |
|-------|------|
| `senderId` | string |
| `text` | string |
| `imageUrl` | string |
| `createdAt` | timestamp |
| `isRead` | boolean |

*(Implementation may use top-level `messages` with `chatId`—align rules accordingly.)*

### 8.3.8 `notifications`

| Field | Type | Description |
|-------|------|-------------|
| `id` | string | UUID |
| `userId` | string | Recipient |
| `title`, `body` | string | Content |
| `type` | string | booking, chat, system |
| `referenceId` | string | bookingId etc. |
| `isRead` | boolean | — |
| `createdAt` | timestamp | — |

### 8.3.9 `favorites`

| Field | Type | Description |
|-------|------|-------------|
| `clientId` | string | — |
| `artisanId` | string | — |
| `createdAt` | timestamp | — |

### 8.3.10 `payments`

| Field | Type | Description |
|-------|------|-------------|
| `id` | string | — |
| `bookingId` | string | — |
| `amount` | number | ₦ |
| `reference` | string | Paystack ref |
| `status` | string | pending, success, failed |
| `createdAt` | timestamp | — |

### 8.3.11 `complaints`

| Field | Type | Description |
|-------|------|-------------|
| `id` | string | — |
| `reporterId` | string | — |
| `targetId` | string | User/artisan |
| `bookingId` | string | Optional |
| `reason` | string | — |
| `status` | string | open, resolved |
| `createdAt` | timestamp | — |

### 8.3.12 `announcements`

| Field | Type | Description |
|-------|------|-------------|
| `title`, `body` | string | — |
| `createdAt` | timestamp | — |
| `isActive` | boolean | — |

### 8.3.13 `admin_stats`

Single doc or periodic snapshots for dashboard counters (user count, pending artisans, open complaints).

---

## 8.4 Local Storage (Non-Firestore)

| Store | Key / Box | Purpose |
|-------|-----------|---------|
| SharedPreferences | `onboarding_done`, `theme_mode`, `recent_searches` | UX state |
| Hive | `artisanlink_app` | Optional offline cache (extension) |

---

## 8.5 Demo Mode Data

`DemoData` provides in-memory equivalents for artisans, categories, bookings, and users with Lagos-area coordinates—no Firestore documents required.

---

## 8.6 Indexing and Query Patterns

| Query | Suggested index |
|-------|-----------------|
| Approved artisans by city | `isApproved` + `city` |
| Bookings by client | `clientId` + `createdAt` |
| Bookings by artisan | `artisanId` + `status` |
| Reviews by artisan | `artisanId` + `createdAt` |

---

*Document version: 1.0 — ArtisanLink final-year project documentation.*
