# Wanderly - CSE431 labs 1–6 and 8

## Lab 6 and Lab 8 walkthrough

- On Start, tap **Toggle theme**. After signing in, open **My Profile** from the destinations toolbar. The **Dark mode** switch shares the same ThemeController through Provider.
- From Profile, open **Sensor Lab**. Set the phone face up on a level surface and tap **Calibrate Sensors**. The app averages 50 samples and saves the offsets locally. Return to the directory to use the updated calibration.
- Shake the phone while viewing destinations to get a suggestion. **Shake again** dismisses the dialog so you can shake for another suggestion. Saving an existing favorite keeps it saved. Hearts, suggestions and the Bucket List share FavoritesCubit and the original favorite_destinations preference key.
- Open **Cafes Near You** from the directory. For an emulator check, set latitude 30.04697 and longitude 31.23824, grant precise location, and refresh. Café Riche should be first with **Check In** enabled. Approximate location or a distance over 100 m disables check-in.

Cairo coordinates from [OpenStreetMap contributors](https://www.openstreetmap.org/copyright) via [El Fishawy](https://mapcarta.com/N6807931386), [Café Riche](https://mapcarta.com/N1262216203) and [Groppi Garden](https://mapcarta.com/ar/W1559977522).

## Run on this computer

Open PowerShell in:

```powershell
cd 'C:\Rowaida\Fall26\Mobile prog\labs\all_labs\wanderlyapp-main'
```

Terminal 1 - start local Firebase, and leave it running:

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\start-firebase.ps1
```

Wait for "All emulators ready". The dashboard is http://127.0.0.1:4000 . If Firebase is already running, use that process instead of starting another copy.

Terminal 2 - create the two demonstration accounts (safe to repeat), then start Android:

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\seed-demo.ps1
powershell -ExecutionPolicy Bypass -File .\tools\run-android.ps1
```

The run script starts Pixel_7_API_36 when necessary, waits for Android to boot, and runs `flutter run -d emulator-5554`. Keep the Firebase terminal open. The scripts configure Flutter, Java, Android SDK, Gradle and pub-cache paths for this machine without changing your system PATH.

Demo accounts:

| Traveler | Email | Password |
|---|---|---|
| Rowaida | rowaida@example.com | Wanderly123 |
| Nour | nour@example.com | Wanderly123 |

You can also create a new account from the sign-in screen. New accounts complete the profile form; returning accounts go directly to Welcome.

Flow: Start -> Sign in / Create account -> Create Your Profile (new travelers) -> Welcome -> Destinations. Use the person, groups and bookmark icons for My Profile, Travel Buddies and My Bucket List. Tap another traveler to open chat. Sign out from My Profile.

While `flutter run` is active: `r` hot reloads, `R` restarts, and `q` stops. Stop Firebase with Ctrl+C and wait for its export to finish. The next launch imports `emulator-data`, preserving your local accounts/profiles/messages. An abrupt process kill can lose changes since the last export. This is a local demo project; it makes no cloud deployment and needs no Firebase login or billing account. Initial destination/flag downloads require internet. Favorites, SQLite destinations and Firestore's queued writes survive temporary loss of connectivity; uncached flags use the outline fallback.

## Run individual earlier sheets

From a PowerShell session in the project:

```powershell
. .\tools\setup-env.ps1
dart run .\lab1\lab1.dart
flutter run -d emulator-5554 -t lib/lab1_counter.dart
flutter run -d emulator-5554 -t lib/lab2_main.dart
# Final accumulated Sheets 2-5 app:
flutter run -d emulator-5554 -t lib/main.dart
```

Stop the current Flutter run before starting another. `lab1/lab1.dart` contains every variables/collections/functions exercise and example call; Sheet 1 spells its map key two ways, so the code consistently uses the required `node_weights` key while retaining exactly four keys. `lib/lab1_counter.dart` is the environment-setup counter exercise. `lib/lab2_main.dart` preserves the five hardcoded destination maps and direct Start -> Directory navigation from Sheet 2; the final app deliberately replaces those with the later form/auth flow and live countries data.

## Where each solution lives

| Sheet | Tasks | Files |
|---|---|---|
| 1 | SDK/environment and counter; Dart variables, enum, runes, constants, multiline string, Set/Map, loops, functions | `environment-check.txt`, `lib/lab1_counter.dart`, `lab1/lab1.dart` |
| 2 | Start, theme toggle, sample destinations and push/back navigation | `lib/lab2_main.dart`; final theme and Start in `lib/main.dart`, `lib/screens/start_screen.dart` |
| 3 | Four controllers/dispose, reusable validators, validated navigation, Welcome, Destination.fromJson, Dio fetch, safe flag loading | `lib/screens/sign_up_screen.dart`, `welcome_screen.dart`, `lib/utils/validators.dart`, `lib/models/destination.dart`, `lib/destinations_view_model.dart`, `lib/widgets/flag_image.dart` |
| 4 | Favorite Set, SharedPreferencesWithCache via FavoritesCubit, Bucket List, SQLite cache/map conversion, MVVM | `lib/destinations_view_model.dart`, `lib/db_helper.dart`, `lib/screens/bucket_list_screen.dart`, `destinations_screen.dart` |
| 5 | Firebase initialization, email/password authentication, profile write/live read, lifecycle presence/onDisconnect, buddies, security rules | `lib/firebase_options.dart`, `lib/services/auth_navigation.dart`, `presence_service.dart`, `lib/screens/auth_screen.dart`, `profile_screen.dart`, `buddies_screen.dart`, `lib/widgets/presence_status.dart`, `lib/data/last_seen.dart`, `firestore.rules`, `database.rules.json` |
| 5 bonus | Sorted chat id, latest 50 messages, aligned bubbles, validated sends, offline queue, private rules, live peer status | `lib/data/chat_id.dart`, `lib/screens/chat_screen.dart`, `firestore.rules` |

The Sheet 5 text also mentions an older `UserIdentity.isSignedUp()` helper: FirebaseAuth.currentUser is used instead, so presence follows the actual authenticated account required by Task 2.

## Sheet 5 written answers

Presence belongs in Realtime Database because `.info/connected` and server-side `onDisconnect()` detect lost connections, while Firestore stores and streams queryable traveler profile documents. The Firestore rule `request.auth.uid == userId` stops traveler A from changing B's profile; without that ownership check, a signed-in traveler could overwrite another traveler's profile by submitting B's document id and matching userId.

For bonus chat, the `participant()` rule requires the authenticated uid to be one of the two ids in `chatId`, so a third traveler cannot read or create messages even if they know the conversation path.

## Verify

With the Firebase emulators running:

```powershell
. .\tools\setup-env.ps1
flutter analyze
flutter test
powershell -ExecutionPolicy Bypass -File .\tools\test-rules.ps1
flutter test integration_test/app_flow_test.dart -d emulator-5554
```

The integration test creates its own temporary traveler and needs the seeded Nour profile. It exercises account creation, validation, read-only email, profile save, live countries, SQLite, favorites, Bucket List, presence, profile stream, chat validation, queued offline sends, reconnect and sign-out. Rule tests run against the actual local emulators and check 25 allowed/denied operations, including cross-user edits and third-party chat access. Expected permission-denied warnings in that test are successful rejection checks.

For the two-device presence demo, run on a second Android emulator with `-d emulator-5556`, sign in as the other demo account, and open Travel Buddies on both. Press Home, return, sign out, and toggle airplane mode to observe status changes; unexpected disconnects may take time for the server to detect.

## Use a real Firebase project later

Local services were explicitly selected for this task. For cloud use: create a project, enable Email/Password Authentication, create Firestore and Realtime Database, run `flutterfire configure --project=YOUR_PROJECT_ID` (replaces `lib/firebase_options.dart`), then run with `--dart-define=USE_FIREBASE_EMULATORS=false`. Deploy the supplied rules with `firebase deploy --only firestore:rules,database --project YOUR_PROJECT_ID`. Local accounts and demo data do not migrate automatically.

The project's Firebase configuration deliberately uses `demo-wanderly`, which cannot accidentally connect to real Firebase services. Debug Android builds allow local HTTP traffic for emulator connections.

## Tool paths and portability

`tools/setup-env.ps1` targets this computer's installed SDKs under `C:\Users\Eng.Rowaida\Documents\Codex\tools`. On another computer edit that file to point to its Flutter, Java and Android SDK, and put a Firebase runtime at `$tools\firebase-runtime` using:

```powershell
npm install --prefix "$tools\firebase-runtime" firebase-tools @firebase/rules-unit-testing firebase
```

Android Emulator reaches the host through `10.0.2.2`; use `--dart-define=FIREBASE_HOST=YOUR_PC_LAN_IP` only after intentionally configuring Firebase to listen on that network for physical-device testing. SQLite requires Android/iOS; use the Android target for these labs.

References: [Firebase local setup](https://firebase.google.com/docs/emulator-suite/install_and_configure), [Auth emulator connections](https://firebase.google.com/docs/emulator-suite/connect_auth), [Firestore emulator connections](https://firebase.google.com/docs/emulator-suite/connect_firestore).
