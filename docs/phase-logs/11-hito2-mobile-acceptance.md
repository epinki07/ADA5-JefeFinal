# Phase 11 — Hito 2 mobile acceptance

Starting commit `ffa4953`. Verify the required Android flows against Spring Boot and PostgreSQL. Prepare the final photo assignment for the public Supabase bucket and finish the real Google authentication check when the owner account is available.

The product form currently derives its category options from the visible catalog when any products exist. It should still offer backend categories without active products. Update the form entry point in `app/lib/screens/products_screen.dart` and exercise that case in `app/test/products_screen_test.dart`.

## Verified on November 24

- The form loads backend categories even when products from other categories are present. Its widget test creates a product in a category that initially has no active products.
- Supabase Free project ADA5 hosts ten WebP assets in the public `productos` bucket. The dashboard capture is in `ADA5/Entrega_Hito2/evidencia/`.
- PostgreSQL assigned ten public URLs through `backend/sql/catalog-images-supabase.sql`. Spring Boot returned the exact same URLs and each anonymous HTTP response matched its original WebP bytes. A missing object returned an error.
- The local API returned 200, 201, 200 and 200 for GET, POST, PUT and DELETE. PostgreSQL readback confirmed that the changed stock and public image URL persisted and that delete marked the temporary product inactive.
- Flutter analysis, all 13 Flutter tests, 19 Spring Boot tests and `git diff --check` passed. The updated Android ARM64 APK built successfully. The existing corrected iOS Simulator CI run completed successfully.

The owner connected a physical iPhone and started the Xcode download. Google Sign-In and the final device video are pending. The assignment counts commits on days after November 24 in Mérida time.

## Physical iPhone on November 25

- Xcode signed the Profile build and installed it on an iPhone 14 Pro. Launch from the device succeeded after the owner verified the development profile. The owner confirmed live Firebase password recovery.
- The LAN endpoint returned ten products with public Supabase photo URLs. Each image returned HTTP 200 as WebP. The Mac and iPhone were on separate networks, so the iPhone needed a public API. The previous Android and PostgreSQL run covers local product writes.
- The installed build has the Google iOS client ID and corresponding OAuth URL scheme. The owner reported that Google sign-in kept loading on the device. End-to-end Google sign-in and the final mobile video remain pending.
- All 13 Flutter tests and 19 Spring Boot tests passed locally. Flutter 3.50.1 reports 14 informational deprecation notices for the shared Material import. Analysis with nonfatal informational notices exited successfully.
- Google sign-in now shows its own progress, releases the login screen when the native chooser stalls, and logs the stage and failure code in Profile builds. The updated Profile build compiled, installed, and launched on the iPhone. A completed Google sign-in requires the owner's interactive account selection.
- The owner confirmed that the iPhone's software keyboard reappeared in ADA5 after closing Device Hub on the Mac.
- The existing Android captures and advance video, public bucket capture, and final recording outline are in `ADA5/Entrega_Hito2/`.

## Hosted catalog on November 25

- The `ada5-api` Render Free Docker deployment from commit `ffa4953` reached Live after mounting the Supabase CA and creating the `ada5` database schema. The pooler connection uses certificate and hostname verification. [Public health check](https://ada5-api.onrender.com/healthz)
- HTTPS returned HTTP 200 with `{"status":"up"}` from `/healthz` and HTTP 401 for anonymous `GET /products`. The catalog seed and Supabase photo scripts ran in a single transaction. PostgreSQL returned ten active products with ten photo URLs, and all ten URLs returned HTTP 200 with `image/webp`.
- The current signed Profile build uses the HTTPS API, real Firebase tokens, and a 90-second request timeout. It was installed and launched on the iPhone 14 Pro after the device reconnected. The latest local runs passed 15 Flutter tests and 20 Spring Boot tests.
- Still to verify on the physical iPhone over mobile data or another Wi-Fi network are opening the authenticated catalog with its photos, completing Google sign-in, recording an operator sale, and reopening its receipt. The final mobile video and the remaining qualifying commit dates are tracked in the [handoff](../HANDOFF.md#resume-here).

## November 30 follow-up

The owner confirmed successful Google sign-in on the iPhone 14 Pro. The signed, updated Profile build installed and launched on November 30. The Android footage and current verification results are indexed in [phase 14](14-delivery-verification.md).
