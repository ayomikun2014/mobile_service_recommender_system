# Chapter 7 — Recommendation Engine

## 7.1 Overview

The **ArtisanLink recommendation engine** implements **content-based filtering**: each artisan is scored against the **current client context** using explicit features derived from profiles, location, and client preference fields. The implementation lives in `lib/services/recommendation_engine.dart` with weights defined in `lib/constants/app_constants.dart`.

### 7.1.1 Why Content-Based (Not Collaborative)?

Collaborative filtering requires a dense matrix of user–artisan interactions. At platform launch:

- New clients have no history.
- Many artisans have few bookings.

Content-based methods match **attribute similarity** (trade, price band, distance) and still produce useful rankings—aligned with the project’s academic focus and Nigeria’s long-tail artisan supply.

---

## 7.2 Inputs and Outputs

### 7.2.1 Inputs

| Input | Source |
|-------|--------|
| `List<ArtisanModel> artisans` | Firestore query or `DemoData` |
| `ClientModel client` | Firestore `clients/{uid}` |
| `userLat`, `userLng` | `LocationService` / device GPS |
| `preferredCategory` (optional) | Search filter or UI category chip |
| `priceMin`, `priceMax` (optional) | Filter sheet; defaults from client prefs |

### 7.2.2 Output

`List<RankedArtisan>` sorted by **descending score**, each containing:

- `artisan` — full model
- `score` — composite [0, ~1]
- `distanceKm` — Haversine distance
- `reason` — short UI string (`_topReason`)

---

## 7.3 Pipeline

1. **Filter eligibility:** Skip artisans where `!isApproved` or `status == suspended`.
2. **Distance gate:** Compute Haversine distance; skip if `> maxNearbyDistanceKm` (50 km default) or client `preferredMaxDistanceKm`.
3. **Feature extraction:** Normalise category, distance, rating, price, availability, popularity, preference signals to [0, 1].
4. **Weighted sum:** Apply weights from `AppConstants`.
5. **Sort** and return.

---

## 7.4 Scoring Formula

For each artisan *a* and client *c*:

\[
\text{Score}(a,c) = \sum_{i} w_i \cdot f_i(a,c)
\]

Where \(\sum w_i = 1.0\).

### 7.4.1 Weights (Production Constants)

| Feature | Weight constant | Value |
|---------|-----------------|-------|
| Category match | `weightCategory` | **0.25** |
| Distance proximity | `weightDistance` | **0.20** |
| Rating | `weightRating` | **0.20** |
| Price fit | `weightPrice` | **0.10** |
| Availability | `weightAvailability` | **0.10** |
| Popularity (bookings) | `weightPopularity` | **0.10** |
| Personal preference | `weightPreference` | **0.05** |

*Adjust weights in one place (`app_constants.dart`) and document changes in your report’s evaluation chapter.*

---

## 7.5 Feature Functions

### 7.5.1 Category Score — \(f_{\text{cat}}\)

- If `preferredCategory` matches any artisan category (case-insensitive): **1.0**.
- Else if client `preferredCategories` empty: **0.5** (neutral).
- Else overlap ratio: `overlap / |preferredCategories|`, minimum **0.15** if no overlap.

*Example:* Client prefers `[Plumbing, Electrical]`; artisan categories `[Plumbing]` → score 0.5.

### 7.5.2 Distance Score — \(f_{\text{dist}}\)

Uses `GeoUtils.proximityScore(distanceKm, maxKm)` where `maxKm` is client `preferredMaxDistanceKm` or global cap.

Closer artisans approach **1.0**; at `maxKm` approach **0.0**.

### 7.5.3 Rating Score — \(f_{\text{rating}}\)

\[
f_{\text{rating}} = \clamp(\text{averageRating} / 5,\ 0,\ 1)
\]

*Example:* 4.5 stars → 0.9.

### 7.5.4 Price Score — \(f_{\text{price}}\)

Compare artisan `basePrice` to `[priceMin, priceMax]`:

- Inside band → **1.0**
- Below min → **0.6** (affordable but possibly quality concern—design choice)
- Above max → decay toward **0.5** based on overshoot

If no band specified → **0.7** neutral.

*Example:* Client max ₦15,000; artisan base ₦12,000 → 1.0.

### 7.5.5 Availability Score — \(f_{\text{avail}}\)

- `isAvailable == true` → **1.0**
- Else → **0.2** (still listed but deprioritised)

### 7.5.6 Popularity Score — \(f_{\text{pop}}\)

\[
f_{\text{pop}} = \clamp(\text{totalBookings} / 100,\ 0,\ 1)
\]

Caps influence so veterans do not dominate entirely (weights balance with distance and category).

### 7.5.7 Preference Score — \(f_{\text{pref}}\)

Combines:

- **+0.5** if artisan in `client.favoriteArtisanIds`
- Up to **+0.5** from search history keyword hits on business name or categories (scaled by `/5`)

Clamped to [0, 1].

---

## 7.6 Worked Example (Lagos)

**Client:** Lives near Ikeja (6.6018°N, 3.3515°E), prefers Plumbing, budget ₦5,000–₦20,000.

**Artisan A:** Plumber in Ikeja, 2 km away, 4.8★, ₦10,000 base, available, 40 bookings.

| Feature | Approx. \(f_i\) | × Weight | Partial |
|---------|------------------|----------|---------|
| Category | 1.0 | 0.25 | 0.25 |
| Distance | ~0.96 | 0.20 | 0.19 |
| Rating | 0.96 | 0.20 | 0.19 |
| Price | 1.0 | 0.10 | 0.10 |
| Availability | 1.0 | 0.10 | 0.10 |
| Popularity | 0.40 | 0.10 | 0.04 |
| Preference | 0.0 | 0.05 | 0.00 |
| **Total** | | | **~0.87** |

**Artisan B:** Electrician in Lekki, 25 km, 4.2★ → lower category and distance scores despite good rating.

---

## 7.7 Ranking Sections (Home Feed)

Beyond personalised `recommendForClient`, the engine exposes:

| Method | Purpose | Sort key |
|--------|---------|----------|
| `nearbyArtisans` | Map and “Near you” | Distance ascending |
| `topRated` | Social proof | Rating, then review count |
| `mostBooked` | Popularity | `totalBookings` |
| `recentlyActive` | Responsiveness | `lastActiveAt` |
| `newArtisans` | Cold-start exposure | `createdAt` |

These sections improve **diversity** so the home screen is not a single sorted list.

---

## 7.8 Explanation Strings (`reason`)

Heuristic priority:

1. Rating ≥ 4.5 → “Top rated nearby”
2. Distance ≤ 5 km → “Very close to you”
3. Available → “Available now”
4. Category match → “Matches {category}”
5. Default → “Recommended for you”

Supports transparency (NFR usability) without exposing full weight vector to users.

---

## 7.9 Tuning and Evaluation

Suggested academic evaluation:

1. **Sensitivity analysis:** Vary `weightDistance` ±0.05 and measure how often top-3 changes.
2. **User study (small):** 5–10 participants rank artisans manually vs system top-3; compute precision@3.
3. **Ablation:** Zero out `weightPreference` and report effect for returning users.

---

## 7.10 Future Enhancements

- Hybrid model adding collaborative filtering once interaction density exceeds threshold.
- Learning-to-rank from click-through on `ArtisanCard`.
- Server-side ranking via Cloud Function for consistent analytics.

---

*Document version: 1.0 — ArtisanLink final-year project documentation.*
