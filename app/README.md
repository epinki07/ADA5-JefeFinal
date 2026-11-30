# ADA 5 Flutter app

This app provides Firebase email/password registration, login, recovery, Google sign-in, a product catalog with search and CRUD, and sales with internal receipts and history. It also has profile settings, voice search, and an optional shopping assistant. The Spring Boot API lives in `../backend/`.

## Android with a Firebase project

1. In Firebase Project Settings, register the Android application ID `com.example.login_rive_animation`. From `android/`, run `./gradlew signingReport` and add the debug SHA-1 and SHA-256 fingerprints in Firebase. Use the signing fingerprints for the build that will run on the test device.
2. Enable the Email/Password and Google providers in Firebase Authentication. Download the updated Android `google-services.json` after enabling Google.
3. From this directory, run `python3 tool/configure_firebase_android.py /path/to/google-services.json`. The script writes the ignored `firebase.android.local.json` and reads the web OAuth client ID used by Android Google Sign-In.
4. Start Spring Boot and PostgreSQL with the root README instructions. Run `flutter pub get` and `flutter run --dart-define-from-file=firebase.android.local.json` on an Android device with Google Play services. The Android emulator uses `http://10.0.2.2:8090`. For a USB-connected phone, run `adb reverse tcp:8090 tcp:8090` and pass `--dart-define=API_BASE_URL=http://127.0.0.1:8090` for a debug build.

Verify registration with an institutional test mailbox, request a reset and check the inbox, then sign in with Google and open the profile. Keep downloaded and generated Firebase configuration files local.

The optional assistant calls `POST /assistant` through the backend. Choose Gemini with a server-side `GEMINI_API_KEY` or the local Gemma API (`ASSISTANT_PROVIDER=local`) from the integration README. The catalog remains usable without this key.

## Android demonstration with local Firebase

Use an Android Studio emulator, PostgreSQL, Java, Flutter, and Node.js. Start the backend with the PostgreSQL profile on port 8090 and apply `backend/sql/seed-postgres.sql` as described above. Then run these commands in separate terminals:

```sh
# Repository root
npx --yes firebase-tools@15.37.0 emulators:start --only auth --project demo-ada5
```

```sh
# app/
flutter pub get
flutter run --target lib/main_demo.dart
```

The demo uses Firebase Authentication's local emulator on port 9099. Register a fictitious account with the institutional domain and enter the same credentials at login. The emulator prints recovery links in its local console. Use the standard `lib/main.dart` entry point and a configured Firebase project to verify delivery to a real inbox and Google sign-in.

From the product list, tap **Ventas**, then **Nueva venta**. Choose quantities and a payment method. Register the sale to see its receipt, then return to the history and reopen it. The catalog refreshes stock when you return to it.

## iOS

The local demo also runs with `flutter run --target lib/main_demo.dart` on an iOS simulator with Xcode. Use the same PostgreSQL, API, and Firebase Auth Emulator processes on the Mac. The simulator connects to the Mac on `127.0.0.1:8090` for the API and `localhost:9099` for authentication. See the [deployment guide](../docs/DEPLOYMENT.md#android-and-ios-builds) for production Firebase, signing, and TestFlight.

For the Hito 2 demonstration on a physical iPhone, select a development
team for **Runner** in Xcode and use the iOS Firebase settings prepared by
`tool/configure_firebase_ios.py`. Trust the Mac on the iPhone and enable
Developer Mode. Connect both devices to the same local network and start
the demo API on the Mac's local-network address. Apply
`backend/sql/catalog-images-supabase.sql` to PostgreSQL before opening the catalog.
Set `ADA5_MAC_IP` to the Mac's local IP and `ADA5_IPHONE_ID` to the device ID
shown by `xcrun devicectl list devices`.

```sh
flutter run -d "$ADA5_IPHONE_ID" \
  --dart-define-from-file=firebase.ios.local.json \
  "--dart-define=API_BASE_URL=http://$ADA5_MAC_IP:8090"
```

Allow local network access on the iPhone when prompted. Use the **Continuar
con Google** button, then verify the catalog and profile on the device.

Use a Profile build to open ADA5 from its icon during the demonstration:

```sh
flutter build ios --profile \
  --dart-define-from-file=firebase.ios.local.json \
  "--dart-define=API_BASE_URL=http://$ADA5_MAC_IP:8090"
xcrun devicectl device install app --device "$ADA5_IPHONE_ID" build/ios/Profile-iphoneos/Runner.app
```

Flutter can also place the signed app in `build/ios/iphoneos/Runner.app`.
If iOS requests verification, open **Settings → General → VPN & Device
Management** on the iPhone and verify your development profile.

## Checks

Run `flutter test` and `flutter analyze` from this directory. The real Firebase configuration is supplied at build time.

## Delivery

Use `../docs/RUBRIC_TRACE.md` for requirement status and `../docs/DELIVERY_CHECKLIST.md` for the evidence and submission package. Do not include Firebase options, service keys, database passwords, or test-account passwords in the repository or video.
