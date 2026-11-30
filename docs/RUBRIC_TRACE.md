# ADA5 rubric trace

Statuses: **Present**, **Partial**, **Missing**, **Decision needed**. These describe source inspection, not a runtime acceptance test.

## Milestone 1 — 20 points, due November 24, 2026

| Requirement | Status | Evidence / next action |
| --- | --- | --- |
| Generic login error; retain bear animation, loading, and navigation | Present | Android API 36 displayed the Rive login and generic error in the local demo. The live Firebase build signed in with email and password and opened the catalog. |
| Registration with institutional email and password rules | Present | Android displayed form validation in the emulator demo and registered an institutional-domain test account against live Firebase. The app returned to login after creating the account. |
| Password recovery | Present | Live Firebase recovery was confirmed on Android and on the signed physical iPhone build. |
| Sign-out | Present | Android returned to login and Back did not reopen the catalog after signing out of the local Firebase session. |
| Previous semester theme and at least 10 products | Present | The July 14 seed at `market-backend-2026-3-b@c3218e0` already contains groceries in the same three categories. The mobile catalog and the ten-item PostgreSQL response preserve all four original products. |
| Show product category | Present | Android displayed category names returned by Spring Boot and PostgreSQL. |
| Keep credentials out of GitHub | Present | The downloaded Android and iOS Firebase files and generated build options are ignored. Public demo releases use the emulator configuration. |
| Mobile evidence and three commits on three different days | Present | The Hito 1 advance includes six Android captures. Git history covers November 18, 23, and 24 in Mérida time. |

## Milestone 2 — 30 points, due December 1, 2026

| Requirement | Status | Evidence / next action |
| --- | --- | --- |
| `imageUrl` in entity, domain, mapper, database, and Flutter | Present | PostgreSQL provided ten image paths, Spring Boot served the WebP files, and Android rendered photos on the catalog cards. Supabase hosting is tracked separately. |
| Public Supabase product-image bucket | Present | The public `productos` bucket contains ten WebP files. Anonymous downloads matched the originals and Spring Boot returned the public URLs from PostgreSQL. |
| Redesigned catalog with image, category, price, and stock | Present | Android displayed photos, names, categories, prices, and stock from the PostgreSQL catalog. |
| Search by name and/or category filter | Present | Android verified the Bolillo search and Panaderia selection. Both removed products outside the filter. |
| Product GET, POST, PUT, DELETE from Flutter | Present | Android created a temporary product, edited stock from 6 to 8, and deleted it. API readbacks checked PostgreSQL state after each mobile action. |
| Friendly network error with Retry | Present | Android showed the friendly error in airplane mode and restored the catalog after reconnecting and tapping Retry. |
| Settings screen with user profile and sign-out | Present | Android displayed the emulator account email, avatar, UID and creation date; sign-out was verified in the Hito 1 flow. |
| Google Sign-In on a mobile device | Present | The owner confirmed a successful Google login on the physical iPhone 14 Pro on November 30. The Android video demonstrates the email sign-in path. |
| Mobile video, bucket evidence, four more commits across three later days | Present | The Hito 2 folder contains the 2:12 Android video and the public bucket screenshot. Public history through `cba7538` contains five Hito 2 commits on November 25, 29 and 30 in Mérida. Teams and the December 2 review are tracked separately. |

## Optional extra credit — up to 11 points

| Requirement | Points | Status |
| --- | ---: | --- |
| Catalog-aware shopping assistant | 6 | Present: Android called Spring Boot backed by PostgreSQL and the local Gemma inference API. The two recorded questions returned Bolillo at MXN 7 and three in-stock products below MXN 500. |
| Voice search or visual scanner | 3 | Present. The final Android APK used the system Spanish recognizer to transcribe a recording of “Bolillo” through the emulator microphone. The catalog displayed only Bolillo at MXN 7 with 65 in stock. The video includes the sample and the result. |
| Additional Rive or Lottie animation | 2 | Present: the Android recording shows a LottieFiles loading animation before the assistant replies. The asset is bundled, attributed and covered by the composition test. Reduced motion shows a static icon. |

## Acceptance rule

Mark a requirement complete only after code review and a successful on-device demonstration. Screenshots, Git history, and Teams submissions are separate delivery artifacts.

Use [the delivery checklist](DELIVERY_CHECKLIST.md) to track evidence and submission links and the [handoff notes](HANDOFF.md) to resume iOS and hosting work.
