# Data Flow Diagrams — ArtisanLink

## Context Diagram (Level 0)

```mermaid
flowchart LR
  Client([Client])
  Artisan([Artisan])
  Admin([Administrator])
  OSM([OpenStreetMap Tile Server])
  FCM([Firebase Cloud Messaging])
  Pay([Paystack API optional])

  P0[0 ArtisanLink Mobile App]

  Client <-->|bookings, chat, search| P0
  Artisan <-->|jobs, profile| P0
  Admin <-->|moderation| P0
  P0 <-->|Auth, Firestore, Storage| Firebase[(Firebase Platform)]
  P0 -->|map tiles| OSM
  Firebase --> FCM
  FCM --> P0
  P0 -.->|verify payment| Pay
```

## Level 1 DFD — Main Processes

```mermaid
flowchart TB
  Client([Client])
  Artisan([Artisan])
  Admin([Admin])

  subgraph P1 [1.0 Authenticate User]
    D1[(D1 users)]
  end

  subgraph P2 [2.0 Manage Profiles]
    D2[(D2 artisans)]
    D3[(D3 clients)]
  end

  subgraph P3 [3.0 Recommend Artisans]
    D2
    D3
  end

  subgraph P4 [4.0 Process Bookings]
    D4[(D4 bookings)]
  end

  subgraph P5 [5.0 Messaging]
    D5[(D5 chats / messages)]
  end

  subgraph P6 [6.0 Administer Platform]
    D6[(D6 complaints / announcements)]
  end

  Client --> P1
  Artisan --> P1
  Admin --> P1
  P1 --> D1

  Client --> P2
  Artisan --> P2
  P2 --> D2
  P2 --> D3

  Client --> P3
  D2 --> P3
  D3 --> P3
  P3 --> Client

  Client --> P4
  Artisan --> P4
  P4 --> D4

  Client --> P5
  Artisan --> P5
  P5 --> D5

  Admin --> P6
  P6 --> D2
  P6 --> D6
```

## Data Store Summary

| Store | Contents |
|-------|----------|
| D1 users | Auth-linked profiles, roles, FCM tokens |
| D2 artisans | Business data, geo, ratings |
| D3 clients | Preferences, favorites, search history |
| D4 bookings | Job lifecycle records |
| D5 chats | Threads and messages |
| D6 admin | Complaints, announcements, stats |

---

*Document version: 1.0 — ArtisanLink diagrams.*
