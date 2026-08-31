# Chapter 1 — Problem Statement

## 1.1 Background

In Nigeria and many other emerging economies, skilled artisans—plumbers, electricians, carpenters, tailors, and mechanics—operate largely within informal networks. Clients typically rely on word-of-mouth referrals, social media posts, or unstructured listings to find help. This approach is slow, unreliable, and offers little transparency on pricing, availability, or quality. Urban centres such as **Lagos**, **Ikeja**, and **Lekki** have high demand for home and small-business services, yet matching supply with demand remains inefficient.

Mobile penetration in Nigeria exceeds 80% of the adult population (NCC/industry estimates), making smartphones a practical channel for a **service marketplace** combined with **intelligent recommendation**. Existing general-purpose classified apps rarely model artisan-specific attributes (trade category, verification, job history, geo-proximity) or provide ranking tailored to each client’s preferences.

## 1.2 Problem Description

Clients face the following difficulties:

1. **Discovery** — Finding a trustworthy artisan near their location for a specific trade (e.g., AC repair in Surulere).
2. **Information asymmetry** — Unclear pricing, unverified credentials, and inconsistent reviews.
3. **Coordination** — Booking, rescheduling, and communication happen across multiple channels (calls, WhatsApp) without a single audit trail.
4. **Choice overload** — When many providers exist, users lack decision support to pick the best fit.

Artisans face complementary problems:

1. **Low visibility** — Skilled workers without large social networks struggle to reach clients.
2. **Administrative burden** — Managing enquiries, schedules, and payments manually reduces time on billable work.
3. **Trust building** — Without a structured profile, ratings, and platform moderation, reputation is hard to scale.

From a **Computer Science** perspective, the core research-engineering challenge is to implement a **recommender subsystem** that ranks artisans for each client using **content-based filtering**—exploiting feature similarity (category, distance, price band, ratings)—because collaborative filtering requires dense user–item interaction data that is unavailable at launch.

## 1.3 Proposed Solution (Summary)

**ArtisanLink** is a mobile application (Flutter) backed by **Firebase** that:

- Registers clients, artisans, and administrators with role-based interfaces.
- Stores profiles, services, bookings, reviews, and messages in **Cloud Firestore**.
- Computes ranked artisan lists using a weighted **content-based scoring function** (`RecommendationEngine`).
- Supports optional **demo mode** for defence demonstrations without live Firebase credentials.

## 1.4 Significance of the Study

- **Social:** Improves access to verified local services and may increase income for informal workers.
- **Technical:** Demonstrates integration of mobile UX, cloud persistence, geolocation, and recommender-system theory in a real-world domain.
- **Academic:** Provides a reproducible case study for HND/B.Sc projects in software engineering, mobile computing, and information retrieval.

## 1.5 Research Questions (Optional for Report)

1. How effectively can content-based features rank artisans for heterogeneous client preferences?
2. What non-functional requirements (latency, offline demo, security) must Firebase-backed mobile apps satisfy for Nigerian network conditions?
3. How does role-based modular architecture (MVVM + services) affect maintainability of a student-scale codebase?

---

*Document version: 1.0 — ArtisanLink final-year project documentation.*
