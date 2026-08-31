# Chapter 11 — Testing Documentation

## 11.1 Testing Strategy

ArtisanLink testing follows a **pragmatic pyramid** suitable for a final-year mobile project:

| Level | Focus | Tools |
|-------|-------|-------|
| Unit | Models, validators, recommendation scoring, geo math | `flutter_test` |
| Widget | Key screens render; buttons navigate | `flutter_test` |
| Integration | Auth → home → booking flow | Manual + optional `integration_test` |
| System / UAT | Role scenarios with examiners | Manual test scripts |

---

## 11.2 Test Environment

| Environment | Firebase | Purpose |
|-------------|----------|---------|
| Demo | Off / failed init | Offline defence, unit demos |
| Dev | Test project | Developer daily testing |
| Staging | Clone of prod rules | Pre-submission validation |

**Devices:** At least one Android physical device (GPS, FCM); iOS if available.

---

## 11.3 Unit Test Scope

### 11.3.1 Recommendation Engine

| Case ID | Description | Expected |
|---------|-------------|----------|
| RE-01 | Approved artisan within radius receives score > 0 | Pass |
| RE-02 | Suspended artisan excluded | Not in results |
| RE-03 | Category match increases score vs non-match | Higher score |
| RE-04 | Closer artisan higher distance component | Monotonic proximity |
| RE-05 | Weights sum to 1.0 | Constant validation |
| RE-06 | Sort order descending by score | First score ≥ second |

*Implement in `test/recommendation_engine_test.dart` (recommended addition).*

### 11.3.2 GeoUtils

| Case ID | Description | Expected |
|---------|-------------|----------|
| GEO-01 | Distance Ikeja to same point | ~0 km |
| GEO-02 | `filterNearby` excludes far points | Count matches |

### 11.3.3 Validators

| Case ID | Input | Expected |
|---------|-------|----------|
| VAL-01 | Empty email | Error |
| VAL-02 | Weak password | Error |
| VAL-03 | Valid Nigerian phone format | Pass (per rules) |

### 11.3.4 Models

| Case ID | Description | Expected |
|---------|-------------|----------|
| MOD-01 | `BookingModel.fromMap` round-trip | Equal fields |
| MOD-02 | Review rating clamp 1–5 | Out-of-range clamped |

---

## 11.4 Widget Tests

| Case ID | Screen | Steps | Expected |
|---------|--------|-------|----------|
| WT-01 | Splash | Pump widget | Logo/title visible |
| WT-02 | Login | Enter demo email, tap login | Navigates (when wired) |
| WT-03 | Client home | Pump with providers | “Recommended for you” section |

*Update default `widget_test.dart` from counter smoke test to ArtisanLink entry when `main.dart` integration completes.*

---

## 11.5 Integration Test Scenarios (Manual)

### 11.5.1 Client — Recommendation Path

1. Log in as client (demo: `client@demo.artisanlink`).
2. Grant location permission.
3. Open home → verify **Recommended for you** list non-empty.
4. Open filter → select **Plumbing** → list re-ranks.
5. Tap artisan → detail shows services and rating.

### 11.5.2 Client — Booking Path

1. From artisan detail → **Book now**.
2. Fill service, date, address (use Lagos landmark).
3. Submit → booking status **pending**.
4. Log in as artisan → accept booking.
5. Client sees **accepted**.

### 11.5.3 Chat

1. Client opens chat from artisan profile.
2. Send message → artisan receives in chat list.
3. Reply → thread updates `lastMessage`.

### 11.5.4 Admin

1. Log in with email containing `admin`.
2. Open pending artisans → approve.
3. Client search now includes newly approved artisan.

---

## 11.6 Non-Functional Testing

| NFR | Test method | Pass criteria |
|-----|-------------|---------------|
| Performance | Stopwatch 500 artisans rank | < 500 ms |
| Usability | 3-user informal survey | SUS optional |
| Security | Attempt admin route as client | Blocked redirect |
| Network | Airplane mode in demo | App usable |

---

## 11.7 Defect Logging Template

| Field | Value |
|-------|-------|
| ID | BUG-001 |
| Severity | Major / Minor |
| Steps to reproduce | … |
| Expected | … |
| Actual | … |
| Screenshot | … |
| Status | Open / Fixed |

---

## 11.8 Test Summary Table (Report Template)

| Module | Planned | Executed | Pass | Fail |
|--------|---------|----------|------|------|
| Auth | 8 | | | |
| Recommendation | 6 | | | |
| Booking | 10 | | | |
| Chat | 5 | | | |
| Admin | 5 | | | |

---

## 11.9 Continuous Integration (Optional)

GitHub Actions example stages:

1. `flutter analyze`
2. `flutter test`
3. `flutter build apk` (on tag)

---

*Document version: 1.0 — ArtisanLink final-year project documentation.*
