# Flowcharts — ArtisanLink

## 1. Application Startup

```mermaid
flowchart TD
  A([App Launch]) --> B[FirebaseService.initialize]
  B --> C{Init OK?}
  C -->|No| D[Demo Mode ON]
  C -->|Yes| E[Demo Mode OFF]
  D --> F[Splash Screen]
  E --> F
  F --> G{Onboarding done?}
  G -->|No| H[Onboarding]
  H --> I[Login]
  G -->|Yes| I
  I --> J{Authenticated?}
  J -->|No| I
  J -->|Yes| K{Role?}
  K -->|client| L[Client Shell]
  K -->|artisan| M[Artisan Shell]
  K -->|admin| N[Admin Shell]
```

## 2. Booking Status State Machine

```mermaid
stateDiagram-v2
  [*] --> pending: create()
  pending --> accepted: accept()
  pending --> rejected: reject()
  pending --> cancelled: cancel()
  accepted --> inProgress: startProgress()
  accepted --> cancelled: cancel()
  inProgress --> completed: complete()
  inProgress --> cancelled: cancel()
  completed --> [*]
  rejected --> [*]
  cancelled --> [*]
```

## 3. Recommendation Decision (Per Artisan)

```mermaid
flowchart TD
  A([For each artisan]) --> B{isApproved?}
  B -->|No| Skip([Skip])
  B -->|Yes| C{suspended?}
  C -->|Yes| Skip
  C -->|No| D[Compute distance]
  D --> E{distance <= max?}
  E -->|No| Skip
  E -->|Yes| F[Compute feature scores]
  F --> G[Weighted sum score]
  G --> H[Add to ranked list]
  H --> I([Next artisan])
  Skip --> I
```

## 4. Password Reset Flow

```mermaid
flowchart TD
  Start([Forgot Password]) --> Email[Enter email]
  Email --> Demo{Demo mode?}
  Demo -->|Yes| Msg[Show success message stub]
  Demo -->|No| Send[AuthService.resetPassword]
  Send --> Mail[User opens email link]
  Mail --> New[Set new password in Firebase UI]
  New --> End([Login with new password])
  Msg --> End
```

---

*Document version: 1.0 — ArtisanLink diagrams.*
