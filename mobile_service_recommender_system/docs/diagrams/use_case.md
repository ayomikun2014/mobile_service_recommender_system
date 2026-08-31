# Use Case Diagram — ArtisanLink

```mermaid
flowchart TB
  subgraph actors [Actors]
    C((Client))
    A((Artisan))
    AD((Administrator))
    SYS((Firebase / FCM))
  end

  subgraph system [ArtisanLink Mobile System]
    UC1([Register / Login])
    UC2([Browse Categories])
    UC3([View Recommendations])
    UC4([Search & Filter Artisans])
    UC5([View Map Nearby])
    UC6([Create Booking])
    UC7([Manage Booking Lifecycle])
    UC8([Chat])
    UC9([Submit Review])
    UC10([Manage Services & Availability])
    UC11([View Earnings])
    UC12([Moderate Users & Artisans])
    UC13([Manage Categories])
    UC14([Handle Complaints])
    UC15([Publish Announcements])
    UC16([Receive Push Notifications])
  end

  C --> UC1
  C --> UC2
  C --> UC3
  C --> UC4
  C --> UC5
  C --> UC6
  C --> UC7
  C --> UC8
  C --> UC9
  C --> UC16

  A --> UC1
  A --> UC7
  A --> UC8
  A --> UC10
  A --> UC11
  A --> UC16

  AD --> UC1
  AD --> UC12
  AD --> UC13
  AD --> UC14
  AD --> UC15

  UC1 -.-> SYS
  UC6 -.-> SYS
  UC8 -.-> SYS
  UC16 -.-> SYS
```

## Use Case Descriptions (Summary)

| ID | Name | Primary actor | Description |
|----|------|---------------|-------------|
| UC1 | Register / Login | All | Authenticate with email or Google; assign role. |
| UC3 | View Recommendations | Client | Display ranked artisans via content-based engine. |
| UC6 | Create Booking | Client | Request service at time and location. |
| UC7 | Manage Booking | Client, Artisan | Accept, progress, complete, cancel. |
| UC12 | Moderate Users | Admin | Approve artisans, suspend accounts. |

---

*Document version: 1.0 — ArtisanLink diagrams.*
