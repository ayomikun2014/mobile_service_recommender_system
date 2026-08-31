# ArtisanLink

**Mobile-Based Service Recommender System for Artisans and Clients**

ArtisanLink is a cross-platform mobile application that connects clients with verified artisans (plumbers, electricians, tailors, carpenters, and related trades) in Nigerian urban centres such as Lagos, Abuja, and Port Harcourt. The system uses **content-based filtering** to rank artisans by category fit, proximity, ratings, price, availability, and personal preferences.

| Item | Detail |
|------|--------|
| **App Name** | ArtisanLink |
| **Package** | `mobile_service_recommender_system` |
| **Version** | 1.0.0 |
| **Platform** | Android, iOS (Flutter) |
| **Backend** | **Supabase** (Auth, PostgreSQL DB, Storage, Edge Functions) |
| **Notifications** | **Firebase Cloud Messaging (FCM)** (Device Tokens & Push Notifications) |

---

## Backend Architecture

- **Supabase Auth**: Manages user registration, login, email verification, password reset, and role metadata (`client`, `artisan`, `admin`).
- **Supabase Database (PostgreSQL)**: Handles relational data storage for `profiles`, `artisans`, `categories`, `bookings`, `chat_threads`, `messages`, `notifications`, `favorites`, `reviews`, `complaints`, and `announcements`.
- **Supabase Storage**: Hosts profile images, business logos/portfolios, chat images, and job attachments.
- **Firebase Cloud Messaging (FCM)**: Obtains native FCM device tokens and receives push notifications on Android and iOS devices.
- **Supabase Edge Function**: Triggers FCM push notifications automatically upon database events (e.g. status changes on `bookings` table).

---

## Prerequisites

- **Flutter SDK**: ^3.12.2 or compatible Dart SDK.
- **Supabase Account**: Create a project at [supabase.com](https://supabase.com).
- **Firebase Console Project**: Create a project at [console.firebase.google.com](https://console.firebase.google.com) for FCM.
- **Node.js / Deno CLI**: Optional for deploying Supabase Edge Functions.

---

## Step-by-Step Setup Guide

### 1. Install Dependencies
Run `flutter pub get` in the root directory:
```bash
flutter pub get
```

---

### 2. Supabase Project Setup & Connection

1. Create a new project in your [Supabase Dashboard](https://supabase.com/dashboard).
2. Go to **Project Settings** -> **API**.
3. Copy your **Project URL** and **anon / public Key**.
4. Open [`lib/constants/supabase_config.dart`](file:///c:/Users/Admin/OneDrive/Documents/flutter%20project%20file/hibernate%20project/mobile_service_recommender_system/mobile_service_recommender_system/lib/constants/supabase_config.dart) and paste your credentials:

```dart
class SupabaseConfig {
  SupabaseConfig._();

  static const String supabaseUrl = 'https://YOUR_SUPABASE_PROJECT_REF.supabase.co';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
  ...
}
```

*Alternatively, you can pass environment variables at launch:*
```bash
flutter run --dart-define=SUPABASE_URL=https://xyz.supabase.co --dart-define=SUPABASE_ANON_KEY=eyJ...
```

---

### 3. Execute Database SQL Schema in Supabase

1. Open your Supabase Dashboard and navigate to the **SQL Editor**.
2. Click **New Query**.
3. Open the file [`supabase/schema.sql`](file:///c:/Users/Admin/OneDrive/Documents/flutter%20project%20file/hibernate%20project/mobile_service_recommender_system/mobile_service_recommender_system/supabase/schema.sql) in this repository, copy all contents, paste into the SQL Editor, and click **Run**.

#### Database Tables Created:
- `public.profiles`: Extends `auth.users` with `full_name`, `phone`, `role`, `fcm_token`.
- `public.artisans`: Artisan business profiles, ratings, services, and location coordinates.
- `public.categories`: Skill categories (Plumbing, Electrical, Carpentry, etc.).
- `public.bookings`: Service booking records and lifecycle states.
- `public.chat_threads` & `public.messages`: Real-time chat system between client & artisan.
- `public.notifications`, `public.favorites`, `public.reviews`, `public.complaints`, `public.announcements`.

*Note: The script also sets up an automatic trigger `on_auth_user_created` that creates a `profiles` entry whenever a new user registers through Supabase Auth.*

---

### 4. Set Up Supabase Storage Buckets

The SQL script creates 4 public storage buckets automatically. Verify them in **Supabase Dashboard** -> **Storage**:
- `profiles`: User avatar pictures.
- `business`: Artisan business logos and portfolio images.
- `chats`: Images sent via in-app chat.
- `bookings`: Photos attached to job requests/reviews.

---

### 5. Firebase Cloud Messaging (FCM) Setup

1. Go to [Firebase Console](https://console.firebase.google.com) and create a project (or use an existing project).
2. Add your **Android App** (package name: `com.example.mobile_service_recommender_system` or your custom app ID).
3. Download `google-services.json` and place it in `android/app/google-services.json`.
4. Add your **iOS App** and place `GoogleService-Info.plist` in `ios/Runner/GoogleService-Info.plist`.
5. Under **Project Settings** -> **Service Accounts**, click **Generate new private key**. Save this JSON key for Supabase Edge Functions.

---

### 6. Supabase Edge Function & FCM Push Notification Trigger

To send push notifications automatically when booking statuses change:

1. Install Supabase CLI:
   ```bash
   npm i -g supabase
   ```
2. Link your project & deploy the Edge Function:
   ```bash
   supabase login
   supabase link --project-ref YOUR_PROJECT_REF
   supabase functions deploy push-notification
   ```
3. Set your FCM Server Key / Service Account secret in Supabase Secrets:
   ```bash
   supabase secrets set FCM_SERVER_KEY="YOUR_FCM_SERVER_KEY"
   ```
4. Create a Database Webhook in Supabase Dashboard:
   - Go to **Database** -> **Webhooks** -> **Create a new webhook**.
   - **Name**: `on_booking_update`
   - **Table**: `bookings`
   - **Events**: `UPDATE`
   - **Type**: `Edge Function`
   - **Function**: `push-notification`

---

### 7. Authentication Flow & Role Verification

1. **Sign Up**: Users sign up in the app as either a `Client` or `Artisan`.
2. **Profile Generation**: Supabase Auth creates an entry in `auth.users`, and the PostgreSQL trigger inserts a corresponding record into `public.profiles`.
3. **FCM Token Sync**: On app launch, `NotificationService` retrieves the device FCM token via `FirebaseMessaging.instance.getToken()` and updates `fcm_token` in the user's Supabase `profiles` record.
4. **Auth Gate**: `AuthGate` reads the user's role from Supabase and routes them to their role-specific dashboard:
   - `client` -> Client Home Tab
   - `artisan` -> Artisan Dashboard Tab
   - `admin` -> Admin Overview Tab

---

## Demo Mode

If Supabase credentials are not provided in `supabase_config.dart`, the application automatically enables **Demo Mode**. The app runs using sample in-memory data for testing UI features without requiring live backend connections.

---

## Running the Application

```bash
# Run on connected device / emulator
flutter run

# Build release APK for Android
flutter build apk --release
```

---

## Academic Context

Developed as an academic final-year Computer Science project for mobile service recommendation in the informal artisan economy.
