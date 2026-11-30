# November 30 delivery verification

Starting revision `ab82f89`. The official assignment asks for mobile footage, a Supabase bucket capture, separate links to the Flutter and Spring Boot sources, and four additional commits on three dates after November 24.

## Work log, Mérida local time

- 02:56. Compared the phase 13 log, working tree, previous Android recordings, checklist and handoff. The existing Hito 2 commits span November 25 and 29. Local Apple build and signing edits and November 25 deployment notes predate this pass.
- 02:57. Reran the backend tests and built the executable JAR with Java 21 and Gradle offline. Strict Flutter analysis reported 15 Material import deprecation notices. Xcode detected the paired iPhone 14 Pro. The owner confirmed successful Google sign-in on the phone. No Google recording was supplied.

- 02:59–03:02. Switched application and test imports to the official Material UI package used by the local SDK. The previous 16 Flutter tests passed and strict analysis reported zero findings. The Android ARM64 debug APK built and opened on API 36.
- 03:00–03:04. Created a temporary loopback-only PostgreSQL 18 cluster and started the JAR with the postgres profile. The seed inserted 3 categories and 10 products and inserted zero on a second run. All 10 public WebP files matched the repository originals. HTTP verified product creation, edit, deletion, a MXN 38.00 sale, idempotent replay, insufficient stock with HTTP 409, history and receipt after product deletion. The public Render health check returned 200 after 151.42 seconds. Anonymous product access returned 401 in 0.17 seconds.
- 03:03–03:13. Added a regression for two catalog visits using native speech callbacks. The initial test used an unavailable Dart method, then passed after decoding the channel arguments correctly. The fix rebinds listeners on each visit and strips sentence-ending punctuation from recognized words. All eight catalog tests passed. The Android emulator recorded a temporary product created at stock 6, updated to 8 and deleted. A keyboard dismissed by the recording script interrupted the first attempt to record reconnection. The original recordings and the verified network-error screenshots remain available.

## Checks in progress

Verify Flutter analysis and tests, rebuild the mobile demo, exercise the transaction against isolated PostgreSQL, check the public services, inspect and assemble the mobile footage, and reconcile the delivery documents and Git dates.
