# ArtisanLink (`mobile_service_recommender_system`)

A mobile service recommender system connecting users with local artisans using personalized matching, built with Flutter, Riverpod, and Supabase.

## Features

- **Personalized Recommendations:** Recommends local service providers based on user preferences, location, and ratings.
- **Discovery & Booking:** Browse service categories, view artisan profiles, and manage service requests.
- **Navigation & State:** Declarative routing with `go_router` and state management with `flutter_riverpod`.

## Tech Stack

- **Frontend:** Flutter, Dart, `flutter_riverpod`, `go_router`
- **Backend & Storage:** Supabase (PostgreSQL, Auth, Storage)
- **Push Notifications:** Firebase Cloud Messaging

## Setup

1. Navigate to the Flutter project directory and install dependencies:
   ```bash
   cd mobile_service_recommender_system
   flutter pub get
   ```

2. Configure environment variables:
   ```bash
   cp ../.env.example .env
   ```
   Fill in your `SUPABASE_URL` and `SUPABASE_ANON_KEY` in `.env`.

3. For Android push notifications, copy the Firebase config template and add your own `google-services.json`:
   ```bash
   cp android/app/google-services.json.example android/app/google-services.json
   ```

4. Run the app:
   ```bash
   flutter run --dart-define-from-file=.env
   ```
