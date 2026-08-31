# Chapter 12 — User Manual

## 12.1 Introduction

This manual describes how **clients**, **artisans**, and **administrators** use **ArtisanLink** on Android or iOS. Screens follow routes defined in `AppRoutes`; labels match `AppStrings`.

---

## 12.2 Installation

1. Install the APK provided by your institution **or** download from the app store (if published).
2. Open **ArtisanLink**.
3. Allow **location** when prompted (needed for nearby artisans and recommendations).
4. Allow **notifications** to receive booking updates (optional but recommended).

---

## 12.3 First Launch

### 12.3.1 Splash and Onboarding

- **Splash screen** displays the ArtisanLink brand briefly.
- **Onboarding** (three pages):
  1. Find skilled artisans near you.
  2. Book services with confidence.
  3. Grow your craft business (artisan value proposition).
- Tap **Get started** or **Skip** to reach login.

### 12.3.2 Creating an Account

1. Tap **Create account**.
2. Enter full name, email, phone, password.
3. Choose **Sign up as client** or **Sign up as artisan**.
4. Verify email if using live Firebase (check inbox).
5. Artisans: complete business profile; account may await **admin approval** before appearing in search.

### 12.3.3 Logging In

1. Enter email and password.
2. Or tap **Continue with Google** (if enabled).
3. **Forgot password?** → enter email → follow reset link.

**Demo mode (no Firebase):** Use any password. Email containing `artisan` logs in as artisan; `admin` as admin; otherwise client.

---

## 12.4 Client Guide

### 12.4.1 Home

Bottom navigation: **Home**, **Search**, **Bookings**, **Chat**, **Profile**.

On **Home**:

- **Categories** — tap Plumbing, Electrical, etc.
- **Recommended for you** — personalised ranked artisans.
- **Nearby artisans**, **Top rated** — scroll horizontal lists.
- Tap **See all** for full lists.

### 12.4.2 Search and Filters

1. Open **Search** tab.
2. Type trade or business name (e.g., “AC repair Ikeja”).
3. Open **Filters** — set category, price range, distance.
4. Tap an artisan card to open **Artisan detail**.

### 12.4.3 Artisan Profile

View photos, services, prices, ratings, and map location. Actions:

- **Favorite** (heart icon).
- **Chat** — start conversation.
- **Book now** — create booking.

### 12.4.4 Creating a Booking

1. Select service from artisan list.
2. Choose date and time.
3. Enter job address (or use current location).
4. Add description and optional photos.
5. Submit — status **Pending** until artisan responds.

### 12.4.5 My Bookings

- **Bookings** tab lists active and past jobs.
- Tap a booking for detail: status timeline, cancel option (if allowed), **Leave review** when **Completed**.

### 12.4.6 Map

From home or menu → **Map**: see artisan pins around Lagos (or your GPS area). Tap pin for summary and navigation to profile.

### 12.4.7 Chat

- **Chat** tab shows threads.
- Open thread → type message → send.
- Artisans reply in real time when online.

### 12.4.8 Profile and Settings

- Edit name, phone, photo.
- Set **preferred categories** and **price range** (improves recommendations).
- **Settings**: theme (light/dark), notifications, terms, logout.

---

## 12.5 Artisan Guide

### 12.5.1 Dashboard

After login, artisan shell shows:

- **Dashboard** — summary of requests and earnings.
- Toggle **Go online** / **Go offline** for availability.

### 12.5.2 Job Requests

- **Job requests** — pending bookings.
- **Accept** or **Reject** (optional reason).

### 12.5.3 Active Jobs

- **Jobs** — accepted and in-progress work.
- Mark **Start job** → **Complete** when finished.

### 12.5.4 My Services

- **My services** — add/edit services, prices, categories.
- Upload portfolio images to build trust.

### 12.5.5 Earnings

- **Earnings** — summary of completed paid jobs (when payment module enabled).

### 12.5.6 Chat and Profile

Same as client: respond to clients via **Chat**; update business location (important for distance ranking in Lagos traffic contexts).

---

## 12.6 Administrator Guide

1. Log in with admin account.
2. **Dashboard** — user counts, pending approvals.
3. **Manage users** — activate/deactivate accounts.
4. **Manage artisans** — approve new registrations, verify, suspend offenders.
5. **Categories** — add or disable service categories.
6. **Complaints** — review and mark resolved.
7. **Announcements** — publish platform notices (e.g., public holiday availability).

---

## 12.7 Understanding Recommendations

ArtisanLink ranks artisans using:

- Your **preferred categories** and recent **searches**
- **Distance** from your GPS
- **Ratings** and **number of bookings**
- **Price fit** with your budget settings
- Artisan **availability**

Short labels such as “Very close to you” explain why someone appears at the top.

---

## 12.8 Troubleshooting

| Problem | Solution |
|---------|----------|
| No artisans listed | Enable location; widen filter distance; check internet |
| “Something went wrong” | Retry; log out and in |
| No notifications | Enable notification permission in phone settings |
| Firebase demo mode | Expected without backend; use demo logins |
| Artisan not visible | Wait for admin approval |

---

## 12.9 Support

For academic deployment, contact your project supervisor or institutional IT help desk. For production, provide support email in app settings.

---

*Document version: 1.0 — ArtisanLink final-year project documentation.*
