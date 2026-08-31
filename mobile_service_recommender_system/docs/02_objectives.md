# Chapter 2 — Objectives

## 2.1 General Objective

To design, implement, and evaluate **ArtisanLink**, a mobile-based service recommender system that connects **clients** with **artisans** through intelligent ranking, secure authentication, and end-to-end booking and communication workflows hosted on **Firebase**.

## 2.2 Specific Objectives

| ID | Specific objective | Success indicator |
|----|-------------------|-------------------|
| SO1 | Analyse existing artisan–client matching practices and define functional requirements for a mobile marketplace. | Requirements specification document (`04_requirement_specification.md`) approved by supervisor. |
| SO2 | Design a layered system architecture using **Flutter**, **Riverpod**, and **MVVM/clean-style** separation (UI, providers, services, models). | Architecture document and diagrams (`06_system_architecture.md`, `docs/diagrams/`). |
| SO3 | Implement user registration and authentication with **Firebase Auth** (email/password, Google Sign-In) and role-based navigation (client, artisan, admin). | Users can register, log in, and reach role-specific home screens. |
| SO4 | Persist application data in **Cloud Firestore** with models for users, artisans, clients, bookings, reviews, chats, and notifications. | Schema documented in `08_database_schema.md`; CRUD via service layer. |
| SO5 | Develop a **content-based recommendation engine** that ranks artisans using weighted features (category, distance, rating, price, availability, popularity, preference). | Engine unit-tested; ranked lists on client home/search. |
| SO6 | Integrate **geolocation** and map visualisation (**OpenStreetMap** via flutter_map) for nearby artisan discovery. | Map screen shows artisans within configurable radius (e.g., 50 km cap). |
| SO7 | Support booking lifecycle management (create, accept/reject, progress, complete, cancel) and post-job **reviews**. | Booking state transitions enforced in `BookingService`. |
| SO8 | Enable real-time **chat** and **push notifications** (FCM + local notifications). | Messages stream; token stored on user profile. |
| SO9 | Provide **administration** functions: artisan approval, complaints, categories, announcements. | Admin routes accessible to admin role only. |
| SO10 | Implement **demo mode** for offline or pre-Firebase demonstrations using in-memory sample data. | App runs without Firebase configuration. |
| SO11 | Document deployment, testing, and user procedures for academic submission. | Complete `docs/` set and bound report outline. |
| SO12 | (Optional) Integrate **Paystack** payment verification for service fees. | `PaymentService` stub with live flag for production. |

## 2.3 Scope Alignment

Objectives SO5–SO7 directly address the project title emphasis on **recommendation**; SO3–SO4 and SO8–SO9 address a **complete** marketplace prototype suitable for final-year evaluation rather than a recommendation-only prototype.

## 2.4 Out of Scope (Explicit Non-Objectives)

- Large-scale machine-learning training pipelines (deep learning, matrix factorisation).
- Nationwide logistics or spare-parts e-commerce.
- Full legal compliance audit (NDPR); privacy is addressed at design level only.

---

*Document version: 1.0 — ArtisanLink final-year project documentation.*
