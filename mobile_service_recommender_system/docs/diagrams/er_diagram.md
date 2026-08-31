# Entity-Relationship Diagram — ArtisanLink (Firestore Logical Model)

```mermaid
erDiagram
  USERS ||--o| CLIENTS : "role client"
  USERS ||--o| ARTISANS : "role artisan"
  USERS {
    string uid PK
    string email
    string fullName
    string role
    timestamp createdAt
  }

  CLIENTS {
    string userId PK_FK
    array preferredCategories
    array favoriteArtisanIds
    array searchHistory
    number preferredPriceMin
    number preferredPriceMax
  }

  ARTISANS {
    string userId PK_FK
    string businessName
    array categories
    boolean isApproved
    number averageRating
    number latitude
    number longitude
  }

  CATEGORIES ||--o{ ARTISANS : "classified by"
  CATEGORIES {
    string id PK
    string name
    boolean isActive
  }

  CLIENTS ||--o{ BOOKINGS : places
  ARTISANS ||--o{ BOOKINGS : fulfils
  BOOKINGS {
    string id PK
    string clientId FK
    string artisanId FK
    string status
    timestamp scheduledDate
    number price
  }

  BOOKINGS ||--o| REVIEWS : "may have"
  REVIEWS {
    string id PK
    string bookingId FK
    string artisanId FK
    int rating
  }

  CLIENTS ||--o{ FAVORITES : saves
  ARTISANS ||--o{ FAVORITES : "saved in"
  FAVORITES {
    string id PK
    string clientId FK
    string artisanId FK
  }

  USERS ||--o{ CHATS : participates
  CHATS ||--o{ MESSAGES : contains
  CHATS {
    string id PK
    array participants
    timestamp lastMessageAt
  }

  MESSAGES {
    string id PK
    string chatId FK
    string senderId FK
    string text
    timestamp createdAt
  }

  USERS ||--o{ NOTIFICATIONS : receives
  NOTIFICATIONS {
    string id PK
    string userId FK
    string type
    boolean isRead
  }

  BOOKINGS ||--o| PAYMENTS : optional
  PAYMENTS {
    string id PK
    string bookingId FK
    string reference
    string status
  }

  USERS ||--o{ COMPLAINTS : files
  COMPLAINTS {
    string id PK
    string reporterId FK
    string status
  }
```

## Cardinality Notes

- One **User** document maps to at most one **Client** or **Artisan** extension document (by role).
- **Bookings** require valid client and artisan user IDs.
- **Reviews** are typically one per completed booking.
- **Chats** use a composite id from two participant uids; **Messages** nest under chat or reference `chatId`.

## Denormalisation

`bookings.clientName`, `bookings.artisanName`, and artisan `averageRating` duplicate data for read performance—consistent with NoSQL mobile patterns.

---

*Document version: 1.0 — ArtisanLink diagrams.*
