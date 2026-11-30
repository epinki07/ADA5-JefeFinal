# ADA 5 delivery checklist

Current delivery evidence through November 30, 2026. See the [dated verification log](phase-logs/14-delivery-verification.md) for the commands, results and open items.

## Hito 1 — due November 24

| Evidence | Status | Capture or action |
| --- | --- | --- |
| Repository link | Published | Public repository under the owner's account. [ADA5-JefeFinal](https://github.com/epinki07/ADA5-JefeFinal) |
| Credentials absent from Git | Verified | The Android Firebase download and generated local build configuration are ignored and do not appear in the public repository. |
| Three commits on three distinct days | Verified | The public history includes November 18, 23, and 24 in Mérida time. |
| Registration with institutional address and password rules | Android and live Firebase verified | Captured form validation with the Auth Emulator. Android created a temporary institutional-domain account against the live Firebase project, returned to login, and later authenticated it. |
| Generic login failure and Rive bear | Android and live Firebase verified | Captured Rive in the local demo. The live Android build showed the generic error for a wrong password, then signed in and displayed the matching Firebase UID. |
| Password recovery | Android and iPhone verified | The owner confirmed receipt through live Firebase on Android and confirmed the recovery flow on the signed iPhone build. |
| Ten products with category | Android and PostgreSQL API verified | Captured product categories on Android and saved the API response with ten products. Phase 03 recorded persistence across a backend restart. |
| Sign-out | Android local demo verified | Captured the return to login and verified that Back does not reopen the catalog. |
| Teams submission and review | Pending | Send the verified repository and evidence links on November 24. Record the November 25 in-person review after it happens. |

## Hito 2 — due December 1

| Evidence | Status | Capture or action |
| --- | --- | --- |
| Public Supabase `productos` bucket and product images | Verified | The bucket capture is in the final package. All ten public WebPs downloaded and matched the originals on November 30. |
| Image, category, price, stock cards and search/filter | Verified on Android | The mobile video shows the photos, the Bolillo search and the Panaderia filter. |
| Product GET, POST, PUT, DELETE and Retry | Android and PostgreSQL verified | Created, edited, and deleted a temporary product with API readbacks. Airplane mode triggered the friendly error; Retry recovered the catalog after reconnection. |
| Profile and Google Sign-In | Android profile recorded. Google confirmed on iPhone. | The owner signed in with Google on the physical iPhone. The video shows the demo account profile on Android. |
| Assistant, voice search and extra animation | Recorded on Android | The final video shows the native Spanish recognition of “Bolillo”, its matching product card, both catalog-backed answers and the Lottie loading animation. The microphone input was a recorded sample. |
| Sales and internal receipt | Android and PostgreSQL verified | Recorded `V-00001` for MXN 29.00, confirmed stock deductions, and reopened the receipt from the history. |
| Four later commits across three later days | Verified on public main | The five implementation commits through `cba7538` are dated November 25, 29 and 30. The full history covers six separate dates in Mérida. |
| Final video, repository, bucket, Teams, review | Evidence prepared | The Teams package contains a 2:12 Android video, bucket PNG and both repository links. Teams submission and the December 2 in-person review are open. |

## Local verification snapshot

- November 23: rebuilt the Android ARM64 demo APK and opened the Rive login screen on the API 36 emulator. The demo uses the local Firebase Auth Emulator.
- November 23: reran all 10 Flutter and 13 Spring Boot tests. Targeted Dart analysis passed for the demo entry point, shared app, screens, API client, and tests.
- November 23: loaded ten products across three categories into a fresh PostgreSQL database and verified `GET /products`. Reapplying the seed inserted zero rows.
- November 23: `flutter test` passed all ten tests after adding catalog create/edit/delete widget checks, including the assistant access-path test.
- November 23: targeted `dart analyze` for the changed catalog screen and widget test found no issues.
- November 23: `backend/./gradlew test` passed.
- Full `flutter analyze` passed without credentials. The Firebase Android setup script consumed the registered app file and generated ignored compile-time settings. The local version uses Firebase Auth Emulator.
- Local Android checks use `Flutter_Pixel_API_36`. Real-account verification requires the owner's Firebase project configuration.
- The owner registered the Android app and enabled Email/Password and Google in Firebase. The locally configured APK authenticated a temporary email/password test user and displayed its matching Firebase UID. The temporary account was removed.
- The repository is public. The verified Hito 1 history contains three distinct commit days, November 18, 23, and 24.

## Teams message draft — Hito 1

Replace bracketed fields only with verified evidence before sending:

> ADA 5 — Hito 1
>
> Repositorio: https://github.com/epinki07/ADA5-JefeFinal
>
> Evidencia móvil: [video or image folder URL]
>
> La demostración incluye registro, acceso con error genérico y animación, recuperación de contraseña, cierre de sesión y catálogo PostgreSQL con al menos diez productos y categoría.
>
> Integrante: Diego Ramírez Magaña.

The message is a draft. Its feature sentence must be shortened if any device criterion remains unverified at submission time.

The Hito 1 package contains the source, six Android captures, and the ten-product API response. The original recovery capture documents Firebase Auth Emulator. A later Android run verified delivery to the owner's mailbox from the live project.
