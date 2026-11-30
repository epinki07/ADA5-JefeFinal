# November 30 delivery verification

Starting revision `ab82f89`. The official assignment asks for mobile footage, a Supabase bucket capture, separate links to the Flutter and Spring Boot sources, and four additional commits on three dates after November 24.

## Work log, Mérida local time

- 02:56. Compared the phase 13 log, working tree, previous Android recordings, checklist and handoff. The existing Hito 2 commits span November 25 and 29. Local Apple build and signing edits and November 25 deployment notes predate this pass.
- 02:57. Reran the backend tests and built the executable JAR with Java 21 and Gradle offline. Strict Flutter analysis reported 15 Material import deprecation notices. Xcode detected the paired iPhone 14 Pro. The owner confirmed successful Google sign-in on the phone. No Google recording was supplied.

- 02:59–03:02. Switched application and test imports to the official Material UI package used by the local SDK. The previous 16 Flutter tests passed and strict analysis reported zero findings. The Android ARM64 debug APK built and opened on API 36.
- 03:00–03:04. Created a temporary loopback-only PostgreSQL 18 cluster and started the JAR with the postgres profile. The seed inserted 3 categories and 10 products and inserted zero on a second run. All 10 public WebP files matched the repository originals. HTTP verified product creation, edit, deletion, a MXN 38.00 sale, idempotent replay, insufficient stock with HTTP 409, history and receipt after product deletion. The public Render health check returned 200 after 151.42 seconds. Anonymous product access returned 401 in 0.17 seconds.
- 03:03–03:13. Added a regression for two catalog visits using native speech callbacks. The initial test used an unavailable Dart method, then passed after decoding the channel arguments correctly. The fix rebinds listeners on each visit and strips sentence-ending punctuation from recognized words. All eight catalog tests passed. The Android emulator recorded a temporary product created at stock 6, updated to 8 and deleted. A keyboard dismissed by the recording script interrupted the first attempt to record reconnection. The original recordings and the verified network-error screenshots remain available.

- 03:14–03:21. Rebuilt the final Android ARM64 debug APK and launched it on Android API 36. Repeated the network test against the new APK, verified the offline banner, tapped Reintentar and checked the refreshed catalog. Archived the APK and assembled the mobile video from the verified Android sessions. FFmpeg decoded every frame. The first cut ran 122.75 seconds at 768 × 1832. The final cut below adds the voice demonstration.
- Published implementation commit `cba7538`. The five Hito 2 commits through this revision are on November 25, 29 and 30 in Mérida. GitHub Actions passed the API tests, container build and PostgreSQL health/access checks. It also passed Flutter analysis and tests, built for iOS Simulator, installed and launched the app and uploaded a screenshot. [CI run](https://github.com/epinki07/ADA5-JefeFinal/actions/runs/46388694788)
- 09:52–09:57. Verified the iOS signature, installed the new Profile build with the 180-second timeout and launched it on the physical iPhone. A temporary Firebase reader accessed the live Render catalog (200, ten products with HTTPS photo URLs), received 403 from sales history and was deleted. The Android microphone accepted an audio sample of “Bolillo” through the authenticated emulator API. The recognizer returned no match and logged a missing Spanish language pack. Requested the Spanish offline model through Android’s download dialog.

- 09:57–10:09. Android reported a QUIC transport error when fetching the offline language pack. Retried the official download over a loopback TCP connection restricted to Google’s download servers. Android confirmed the 49.31 MB Spanish model was downloaded. Restored the emulator’s network settings. The windowless emulator gave no speech result even after the language model loaded. Relaunched the API 36 emulator with WAV input and output, played the synthesized Spanish word “Bolillo” through the virtual microphone, and checked the actual Android accessibility tree. The search field contained `bolillo` and the only card showed Bolillo, Panaderia, MXN 7.00 and stock 65. No keyboard input was used for the search.
- Added the successful screen recording to the final video and synchronized the spoken sample with the microphone segment. The Android video uses a fictitious Firebase account. The owner confirmed the separate iPhone Google flow. The three source clips for CRUD/retry and the WAV/voice recording are in `../Entrega_Hito2/Verificacion_final/`.

## Reproduce the checks

| Check | Command or evidence | Result |
| --- | --- | --- |
| Static analysis | `cd app && flutter analyze --no-pub` | Zero findings |
| Flutter suite | `cd app && flutter test --no-pub --reporter expanded` | 17 passed |
| Spring Boot and executable JAR | `cd backend && ./gradlew --offline test bootJar --rerun-tasks` | 20 passed, zero skipped |
| Android demo | `cd app && flutter build apk --debug --no-pub --target-platform android-arm64 --target lib/main_demo.dart` | APK installed on API 36 |
| iPhone Profile | Use the build command in [HANDOFF](../HANDOFF.md), then verify with `codesign --verify --deep --strict` | Installed and launched on iPhone 14 Pro |
| Rubric dates | `TZ=America/Merida git log origin/main --format="%h %ad %s" --date=format-local:%F` | Six dates overall |
| Speech | On an Android phone with Spanish recognition available, open the catalog, tap the microphone and say “Bolillo”. The emulator pass used an audio fixture through its WAV input. | Search text and one matching product verified on API 36 |
| Credentials | Checked tracked paths for both Firebase platform configurations, the iOS local settings and the backend development properties | Local configuration files absent from tracked source |

## Test environment cleanup

The temporary Firebase reader was deleted. The Android emulator, local Auth Emulator, Spring Boot process, temporary PostgreSQL cluster and download relay were stopped after verification. The original ADA5 development database was kept separate from the test cluster. The existing workstation-specific signing and CocoaPods files were left with the owner.

## Delivery evidence

The final H.264/AAC file is 132.458 seconds at 768 × 1832. FFmpeg decoded the complete file. Its audio track contains the Spanish sample in the voice chapter. The three ZIP members passed a CRC check and byte-for-byte comparison with the original files. The final ZIP SHA-256 is `90dc1ece759e8b1a3c3f9ba9a689e6ac2a763746c7e399ba4ed568253c1db347`. The existing Hito 1 Teams ZIP also passed its integrity check.

The sibling `Entrega_Hito2/` folder holds the Android video and Teams ZIP. The ZIP includes the video, the public bucket PNG and submission text with separate source links. The demo APK connects to local Spring Boot and Firebase Emulator. The phone used for Google verification uses the hosted API. The December 2 review and the Teams receipt are separate events.
