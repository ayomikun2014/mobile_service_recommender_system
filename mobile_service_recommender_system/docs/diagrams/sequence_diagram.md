# Sequence Diagrams — ArtisanLink

## 1. Recommendation Flow

```mermaid
sequenceDiagram
  actor Client
  participant UI as ClientHomeScreen
  participant Loc as LocationService
  participant Prov as Riverpod Provider
  participant Eng as RecommendationEngine
  participant FS as Firestore / DemoData

  Client->>UI: Open Home
  UI->>Loc: getCurrentPosition()
  Loc-->>UI: lat, lng
  UI->>Prov: request artisans + client profile
  Prov->>FS: fetch artisans (approved)
  FS-->>Prov: List Artisans
  Prov->>Eng: recommendForClient(artisans, client, lat, lng)
  Eng->>Eng: filter radius, compute weighted score
  Eng-->>Prov: List RankedArtisan
  Prov-->>UI: ranked list
  UI-->>Client: Show Recommended for you
```

## 2. Booking Flow

```mermaid
sequenceDiagram
  actor Client
  actor Artisan
  participant UI as CreateBookingScreen
  participant BS as BookingService
  participant FS as Firestore
  participant NS as NotificationService
  participant ArtUI as ArtisanRequestsScreen

  Client->>UI: Submit booking form
  UI->>BS: create(BookingModel)
  BS->>FS: set bookings/{id}
  FS-->>BS: OK
  BS-->>UI: pending booking
  UI-->>Client: Confirmation
  BS->>NS: trigger notify artisan (optional)
  Artisan->>ArtUI: Open job requests
  ArtUI->>BS: streamByRole(artisanId)
  BS->>FS: listen query
  FS-->>ArtUI: pending list
  Artisan->>ArtUI: Tap Accept
  ArtUI->>BS: accept(bookingId)
  BS->>FS: update status accepted
  FS-->>BS: OK
  BS-->>ArtUI: updated model
  ArtUI-->>Artisan: Job accepted
  Note over Client,FS: Client stream updates to accepted
```

## 3. Chat Message Flow

```mermaid
sequenceDiagram
  actor User as Client or Artisan
  participant UI as ChatThreadScreen
  participant CS as ChatService
  participant FS as Firestore

  User->>UI: Open chat
  UI->>CS: getOrCreateChat(uidA, uidB)
  CS->>FS: get/set chats/{id}
  FS-->>CS: ChatThread
  UI->>CS: streamMessages(chatId)
  CS->>FS: snapshots messages
  User->>UI: Type message Send
  UI->>CS: sendText(chatId, senderId, text)
  CS->>FS: add message + update lastMessage
  FS-->>UI: stream emits new list
  UI-->>User: Display message
```

---

*Document version: 1.0 — ArtisanLink diagrams.*
