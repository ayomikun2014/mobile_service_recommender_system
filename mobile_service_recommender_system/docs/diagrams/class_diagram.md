# Class Diagram — ArtisanLink (Core Domain)

```mermaid
classDiagram
  class UserModel {
    +String uid
    +String email
    +String fullName
    +String role
    +double latitude
    +double longitude
    +String fcmToken
    +bool isClient
    +bool isArtisan
    +bool isAdmin
  }

  class ClientModel {
    +String userId
    +List~String~ preferredCategories
    +List~String~ favoriteArtisanIds
    +List~String~ searchHistory
    +double preferredPriceMin
    +double preferredPriceMax
    +double preferredMaxDistanceKm
  }

  class ArtisanModel {
    +String userId
    +String businessName
    +List~String~ categories
    +List~ServiceItem~ services
    +bool isAvailable
    +bool isApproved
    +double averageRating
    +int totalBookings
    +double basePrice
    +double latitude
    +double longitude
  }

  class ServiceItem {
    +String id
    +String name
    +String categoryId
    +double price
  }

  class BookingModel {
    +String id
    +String clientId
    +String artisanId
    +String status
    +DateTime scheduledDate
    +double price
  }

  class ReviewModel {
    +String bookingId
    +String artisanId
    +int rating
    +String comment
  }

  class RankedArtisan {
    +ArtisanModel artisan
    +double score
    +double distanceKm
    +String reason
  }

  class RecommendationEngine {
    +recommendForClient() List~RankedArtisan~
    +nearbyArtisans() List~RankedArtisan~
    +topRated() List~RankedArtisan~
  }

  class AuthService {
    +register() UserModel
    +login() UserModel
    +logout()
  }

  class BookingService {
    +create() BookingModel
    +accept() BookingModel
    +streamByRole() Stream
  }

  class ChatService {
    +getOrCreateChat() ChatThread
    +sendText() MessageModel
    +streamMessages() Stream
  }

  class LocationService {
    +getCurrentPosition() Position
    +reverseGeocode() String
  }

  UserModel "1" --> "0..1" ClientModel : profile
  UserModel "1" --> "0..1" ArtisanModel : profile
  ArtisanModel "1" *-- "many" ServiceItem
  ClientModel ..> RecommendationEngine : preferences
  ArtisanModel ..> RecommendationEngine : features
  RecommendationEngine ..> RankedArtisan : produces
  BookingService ..> BookingModel : persists
  AuthService ..> UserModel : returns
```

## Layer Stereotypes

| Stereotype | Classes |
|------------|---------|
| Model | UserModel, ClientModel, ArtisanModel, BookingModel, ReviewModel, RankedArtisan |
| Service | AuthService, BookingService, ChatService, RecommendationEngine, LocationService |
| External | Firebase Auth, Firestore (not shown) |

---

*Document version: 1.0 — ArtisanLink diagrams.*
