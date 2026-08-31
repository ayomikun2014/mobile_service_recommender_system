# Activity Diagrams — ArtisanLink

## 1. Client Booking Activity

```mermaid
flowchart TD
  Start([Start]) --> Login{Logged in?}
  Login -->|No| Auth[Login / Register]
  Auth --> Login
  Login -->|Yes| Browse[Browse or Search Artisan]
  Browse --> Detail[View Artisan Detail]
  Detail --> Decide{Book?}
  Decide -->|No| Browse
  Decide -->|Yes| Form[Fill Booking Form]
  Form --> Validate{Valid input?}
  Validate -->|No| Form
  Validate -->|Yes| Submit[BookingService.create]
  Submit --> Pending[Status: Pending]
  Pending --> Wait[Wait for Artisan]
  Wait --> Outcome{Artisan response}
  Outcome -->|Accepted| Active[Accepted / In Progress]
  Outcome -->|Rejected| Rejected[Rejected - choose another]
  Rejected --> Browse
  Active --> Done{Job completed?}
  Done -->|Yes| Review[Submit Review]
  Review --> End([End])
  Done -->|Cancelled| End
```

## 2. Recommendation Generation Activity

```mermaid
flowchart TD
  Start([Client opens Home]) --> Loc[Get GPS via LocationService]
  Loc --> Load[Load artisans + ClientModel]
  Load --> Demo{Demo mode?}
  Demo -->|Yes| DemoData[DemoData.artisans]
  Demo -->|No| FS[Firestore query approved artisans]
  DemoData --> Filter
  FS --> Filter[Filter by radius & status]
  Filter --> Score[RecommendationEngine.recommendForClient]
  Score --> Sort[Sort by score DESC]
  Sort --> UI[Render Recommended section]
  UI --> End([End])
```

## 3. Artisan Approval Activity (Admin)

```mermaid
flowchart TD
  Start([Artisan registers]) --> Profile[Complete business profile]
  Profile --> Flag[isApproved = false]
  Flag --> Admin[Admin opens pending list]
  Admin --> Review{Profile OK?}
  Review -->|No| Reject[Suspend / request changes]
  Review -->|Yes| Approve[Set isApproved true]
  Approve --> Visible[Artisan appears in recommendations]
  Visible --> End([End])
  Reject --> End
```

---

*Document version: 1.0 — ArtisanLink diagrams.*
