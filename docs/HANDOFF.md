# ADA5 handoff for November 30, 2026

ADA5 is a Flutter point-of-sale app with an authenticated Spring Boot API and PostgreSQL. The Render deployment succeeded, and the owner's iPhone 14 Pro has the Profile build configured for that deployment.

## Resume here

1. The sibling `Entrega_Hito2/` directory contains the Android video, the public bucket screenshot and the Spanish submission text. The app source is in `app/` and the Spring Boot source is in `backend/`. Submit both links with the MP4 and PNG in the Hito 2 assignment by December 1. Record the submission receipt and December 2 review separately.
2. The owner confirmed Google sign-in on the physical iPhone 14 Pro. The Android video uses an email demo account. The iPhone sale over the hosted operator account still needs a separate device observation. Android sales and PostgreSQL receipts have direct evidence.
3. During the classroom demo, use the Android microphone on the catalog screen and say “Bolillo”. The API 36 emulator successfully transcribed a Spanish audio sample through its virtual microphone and filtered to one card. See the [recording and verification log](phase-logs/14-delivery-verification.md).

## What is ready to show

- The public [repository](https://github.com/epinki07/ADA5-JefeFinal) contains the Flutter app, Java API, setup instructions, and grading evidence. [Demo v0.3](https://github.com/epinki07/ADA5-JefeFinal/releases/tag/demo-mobile-v0.3.0) contains the verified Android ARM64 APK and the November 23 Spring Boot JAR. [Demo v0.2](https://github.com/epinki07/ADA5-JefeFinal/releases/tag/demo-android-v0.2.0) contains the Android walkthrough video and evidence package.
- Android completed a MXN 29 sale in the updated local demo, reopened the saved receipt from history, and confirmed the stock deductions through the API. The demo uses the API on port `8090` and the local Firebase Authentication emulator. See the [Android demo instructions](../app/README.md#android-demonstration-with-local-firebase).
- The production API passed a test using live Firebase tokens and a temporary PostgreSQL database. An authenticated reader could see the catalog. An operator could record and retrieve a sale and repeat the same request without a second stock deduction. The temporary identities and database were removed.
- Strict Flutter analysis passed, as did all 17 Flutter and 20 Spring Boot tests. The Android ARM64 APK ran on API 36. GitHub Actions built the API container, checked PostgreSQL, ran Flutter analysis and tests, then built, installed and launched the iOS Simulator app on the published code. [CI results](https://github.com/epinki07/ADA5-JefeFinal/actions/runs/46388694788)
- The latest local improvements cover login, Google sign-in feedback, catalog and sales responsiveness, and product decoding and fetching. The API loads each product and its category in one query and exposes a database health check at `/healthz`. The local web demo uses Firebase's Authentication emulator and prints password reset links to the emulator. The iPhone uses real Firebase Authentication, which sent the recovery email the owner confirmed.

## iOS status

- Firebase now has an iOS registration for `com.epinki07.ada5`. The downloaded `GoogleService-Info.plist` was validated and converted into the ignored local Flutter and Xcode settings. It includes the Google OAuth client. A temporary account verified email/password registration and sign-in through the Firebase Auth API and was then removed.
- The corrected iOS Simulator CI build completed successfully after commit `da4d7fa` fixed the synthetic Firebase API key. [Corrected CI build](https://github.com/epinki07/ADA5-JefeFinal/actions/runs/45338197310)
- The physical iPhone accepted the signed Profile build and `devicectl` launched it on November 25. Profile opens from the Home Screen. The Debug build needs a launch from Flutter or Xcode. The owner confirmed that the software keyboard returned after closing Device Hub on the Mac. TestFlight distribution remains pending.
- Rebuild from `app/` with the owner's local signing configuration and the ignored `firebase.ios.local.json`.

  ```sh
  flutter build ios --profile --no-pub \
    --dart-define-from-file=firebase.ios.local.json \
    --dart-define=ADA5_PROTECTED_API=true \
    --dart-define=API_BASE_URL=https://ada5-api.onrender.com \
    --dart-define=ADA5_REQUEST_TIMEOUT_SECONDS=180
  ```

  The resulting app is `app/build/ios/iphoneos/Runner.app` from the repository root. [Build and signing instructions](DEPLOYMENT.md#android-and-ios-builds)

## Free hosting status

- The November 25 deployment of the `ada5-api` Render Free Docker service used commit `ffa4953`. On November 30 the public service responded to health and access checks. The public health check returned HTTP 200 with `{"status":"up"}`, and `GET /products` returned HTTP 401 without a Firebase session. On November 30 a temporary Firebase reader fetched ten hosted products with HTTPS images (200). Its sales-history request returned 403 and the account was removed. The operator sale on the hosted iPhone remains open. [Public health check](https://ada5-api.onrender.com/healthz)
- Supabase PostgreSQL uses the dedicated `ada5` schema and the session pooler with `sslmode=verify-full`. Render mounts the Supabase root certificate at `/etc/secrets/supabase-ca.crt`. The schema was created before the successful deploy and Spring Boot initialized its tables. The two catalog SQL scripts loaded three categories and ten active products. All ten stored photo URLs returned HTTP 200 as WebP from the public `productos` bucket.
- Render Free can sleep after inactivity. The deployed Spring Boot process logged about 105 seconds for its initial startup. The November 30 health request took 151.42 seconds. The newly signed Profile build uses a 180-second request timeout. It installed and launched on the physical iPhone. [Deployment instructions](DEPLOYMENT.md#free-demo-on-render-and-supabase)

## Rubric and submission

Hito 1 has commits dated November 18, 23 and 24 in Mérida. Five Hito 2 commits through `cba7538` are published across November 25, 29 and 30. The Android Hito 2 video lasts 2:12. The ZIP, MP4, bucket capture, Spanish instructions and updated demo APK are in `../Entrega_Hito2/`. Teams submission and the in-person reviews need their own evidence. See the [delivery checklist](DELIVERY_CHECKLIST.md) and [rubric trace](RUBRIC_TRACE.md).
