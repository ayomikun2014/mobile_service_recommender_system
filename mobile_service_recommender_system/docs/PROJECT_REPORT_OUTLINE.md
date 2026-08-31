# Bound Project Report Outline — ArtisanLink

**Title:** Development of a Mobile-Based Service Recommender System for Artisans and Clients  

**App name:** ArtisanLink  

Use this outline for the typed, bound submission required by your department (HND/B.Sc Computer Science). Adjust numbering to match institutional guidelines.

---

## Preliminary Pages

| Order | Section |
|-------|---------|
| i | Cover page (title, student name, matric number, department, institution, date) |
| ii | Certification / declaration |
| iii | Abstract (150–300 words: problem, method, Flutter/Firebase, content-based recommender, results) |
| iv | Dedication (optional) |
| v | Acknowledgements |
| vi | Table of contents |
| vii | List of figures |
| viii | List of tables |
| ix | List of abbreviations (FCM, API, GPS, OSM, MVVM, etc.) |

---

## Chapter 1: Introduction

1.1 Background of the study  
1.2 Problem statement (expand from `docs/01_problem_statement.md`)  
1.3 Objectives of the study (general and specific from `docs/02_objectives.md`)  
1.4 Significance of the study  
1.5 Scope of the study (`docs/03_scope.md`)  
1.6 Limitations of the study  
1.7 Definition of terms (Artisan, Client, Content-based filtering, Firebase, etc.)  

---

## Chapter 2: Literature Review

2.1 Overview of recommender systems  
2.2 Content-based vs collaborative filtering (justify choice for cold start)  
2.3 Mobile marketplaces and gig economy platforms  
2.4 Related work (local/international apps, academic papers)  
2.5 Mobile development with Flutter and cross-platform frameworks  
2.6 Backend-as-a-service (Firebase) in student and SME projects  
2.7 Geolocation and LBS in service discovery (Nigerian urban context)  
2.8 Summary of literature and research gap  

---

## Chapter 3: System Analysis and Design

3.1 Analysis of existing system (`docs/05_system_analysis.md`)  
3.2 Weaknesses of existing approach  
3.3 Proposed system overview  
3.4 Comparison table (existing vs proposed)  
3.5 Feasibility study (technical, economic, operational)  
3.6 Requirements specification (`docs/04_requirement_specification.md`)  
3.7 Use case analysis (`docs/diagrams/use_case.md`)  
3.8 Activity diagrams (`docs/diagrams/activity_diagram.md`)  
3.9 Data flow diagrams (`docs/diagrams/dfd.md`)  
3.10 System architecture (`docs/06_system_architecture.md`)  
3.11 Database design (`docs/08_database_schema.md`, `docs/diagrams/er_diagram.md`)  
3.12 Class diagram (`docs/diagrams/class_diagram.md`)  
3.13 Sequence diagrams (`docs/diagrams/sequence_diagram.md`)  
3.14 User interface design (wireframes, navigation, screenshots from `README.md`)  
3.15 Security and privacy considerations  

---

## Chapter 4: Recommendation Engine Design

4.1 Problem formulation (ranking artisans for a client context)  
4.2 Feature selection (category, distance, rating, price, availability, popularity, preference)  
4.3 Weight assignment and normalisation (`docs/07_recommendation_engine.md`)  
4.4 Scoring algorithm and pseudocode  
4.5 Worked numerical example (Lagos scenario)  
4.6 Home feed sections (nearby, top rated, etc.)  
4.7 Evaluation plan (precision@k, sensitivity analysis, user feedback)  
4.8 Limitations and future hybrid models  

---

## Chapter 5: Implementation

5.1 Development environment (Flutter, Dart, IDE, devices)  
5.2 Project structure and packages (`pubspec.yaml`)  
5.3 Firebase integration (`docs/09_firebase_architecture.md`)  
5.4 Authentication and role-based routing  
5.5 Client module implementation  
5.6 Artisan module implementation  
5.7 Admin module implementation  
5.8 Booking and chat services  
5.9 Maps and location (OpenStreetMap / flutter_map)  
5.10 Demo mode implementation  
5.11 Service layer API summary (`docs/13_api_documentation.md`)  
5.12 Key code listings (RecommendationEngine, BookingService excerpts)  
5.13 Challenges encountered and solutions  

---

## Chapter 6: Testing and Evaluation

6.1 Testing strategy (`docs/11_testing_documentation.md`)  
6.2 Unit test cases (recommendation, geo, validators)  
6.3 Integration and system test scripts  
6.4 Test results tables  
6.5 Performance observation (ranking time, network latency)  
6.6 Usability feedback (if collected)  
6.7 Comparison with objectives (SO1–SO12)  

---

## Chapter 7: Deployment and Maintenance

7.1 Deployment guide summary (`docs/10_deployment_guide.md`)  
7.2 Android/iOS build steps  
7.3 Firestore rules and environment separation  
7.4 Maintenance plan (updates, backups, monitoring)  
7.5 User manual summary (`docs/12_user_manual.md`)  

---

## Chapter 8: Conclusion and Recommendations

8.1 Summary of findings  
8.2 Achievement of objectives  
8.3 Contributions (technical and social)  
8.4 Recommendations for future work (collaborative filtering, web admin, payments, NDPR compliance)  
8.5 Conclusion  

---

## References

- IEEE or APA format as required by institution  
- Include Flutter, Firebase, and recommender systems textbooks/papers  

---

## Appendices

| Appendix | Content |
|----------|---------|
| A | Full requirement tables |
| B | Firestore collection field listings |
| C | Source code repository link or CD/USB note |
| D | User manual (full `12_user_manual.md`) |
| E | Test case sheets |
| F | Screenshots (onboarding, home, map, booking, admin) |
| G | Supervisor approval / project approval letter (if required) |

---

## Suggested Figure List for Report

1. Context DFD  
2. Level 1 DFD  
3. Use case diagram  
4. System architecture block diagram  
5. ER diagram  
6. Class diagram  
7. Sequence diagram — recommendation  
8. Sequence diagram — booking  
9. Activity diagram — booking  
10. Booking state machine flowchart  
11. Client home screen screenshot  
12. Map screen screenshot  

---

## Word Count Guidance

| Institution level | Typical range |
|-------------------|---------------|
| HND | 8,000–12,000 words |
| B.Sc | 12,000–18,000 words |

Expand literature review and evaluation for B.Sc; keep implementation chapter aligned with actual codebase scope.

---

*Document version: 1.0 — ArtisanLink final-year project documentation.*
