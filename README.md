# Match Scoreboard

[![Flutter CI](https://github.com/yunusemrekayadev/match-scoreboard/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/yunusemrekayadev/match-scoreboard/actions/workflows/ci.yml)

Match Scoreboard gives amateur football spectators a live view of the score and match phase. A referee assigned to the match can record goals, correct a score, and move through the halves. This is Project 07 of the Flutter portfolio.

## Screenshots

All screenshots use the bundled demo match. They show both the light and dark themes in English and Turkish.

### English

| Spectator | Referee desk | Settings |
| --- | --- | --- |
| <img src="docs/screenshots/spectator.png" alt="Spectator view with the live scoreboard in the light theme" width="240"> | <img src="docs/screenshots/referee-desk.png" alt="Referee desk with score and phase controls in the light theme" width="240"> | <img src="docs/screenshots/settings.png" alt="Settings with appearance and language in the light theme" width="240"> |
| <img src="docs/screenshots/spectator-dark.png" alt="Spectator view in the dark theme" width="240"> | <img src="docs/screenshots/referee-desk-dark.png" alt="Referee desk in the dark theme" width="240"> | <img src="docs/screenshots/settings-dark.png" alt="Settings in the dark theme" width="240"> |

### Türkçe

| İzleyici görünümü | Hakem masası | Ayarlar |
| --- | --- | --- |
| <img src="docs/screenshots/spectator-tr.png" alt="Turkish spectator view in the light theme" width="240"> | <img src="docs/screenshots/referee-desk-tr.png" alt="Turkish referee desk in the light theme" width="240"> | <img src="docs/screenshots/settings-tr.png" alt="Turkish settings in the light theme" width="240"> |
| <img src="docs/screenshots/spectator-tr-dark.png" alt="Turkish spectator view in the dark theme" width="240"> | <img src="docs/screenshots/referee-desk-tr-dark.png" alt="Turkish referee desk in the dark theme" width="240"> | <img src="docs/screenshots/settings-tr-dark.png" alt="Turkish settings in the dark theme" width="240"> |

## Features

- Watch the score, phase, and time of the latest confirmed change. Spectators can open the configured match without signing in.
- Assign a referee to one match with Firebase Auth and a server-managed database record.
- Add or remove one goal during play. Advance through kick-off, half-time, the second half, and full-time. Ending a match requires confirmation and locks the final score.
- Keep the last synchronized public score available from the native Realtime Database cache and indicate loss of connection. New edit submissions require a live connection.
- Switch between English and Turkish, with Light, Dark, and System appearance.
- Try both views with fictional teams in the included demo. The demo starts at 1–0 in the first half.

## Design and theming

The interface uses Material 3 with a floodlit-pitch look. Both themes are defined in `lib/core/theme.dart`.

| Token | Light | Dark | Used for |
| --- | --- | --- | --- |
| Primary | `#047857` emerald | `#34D399` mint | Main actions, progress, and focus states |
| Accent | `#D9F99D` volt | `#D9F99D` volt | Phase chip on the scoreboard, logo mark, and tonal buttons |
| Board gradient | `#047857` → `#022C22` | `#065F46` → `#011A14` | Scoreboard hero and settings banner |
| Surface | `#F6F8F5` | `#0B1411` | Page background |

- **`ScoreboardPalette` theme extension.** Holds the colors that `ColorScheme` does not cover. These are phase tones for live (red), half-time (amber), scheduled (sky), and full-time (slate), plus a warning tone and the scoreboard gradient. Widgets read it through `context.palette`, and it interpolates when the theme changes.
- **Scoreboard hero.** A gradient card with faint pitch markings, team crests built from initials, a `LIVE` badge during either half, and tabular score figures.
- **Shared widgets.** `lib/features/scoreboard/presentation/scoreboard_widgets.dart` holds `LogoMark`, `TeamCrest`, `PhaseChip`, `LiveBadge`, `StatusPill`, `SectionCard`, and `FeedbackBanner`.
- **Referee desk.** Groups the controls into cards for scores, match phase (with a five-step progress bar), and the referee session. On screens 840 dp or wider, the scoreboard and controls sit side by side.
- **Appearance.** Choose Light, Dark, or System in Settings. The choice is saved with `SharedPreferencesAsync`.

## Localization

Strings live in `lib/l10n/app_en.arb` and `lib/l10n/app_tr.arb`. Flutter generates `AppLocalizations` from them during `flutter pub get` (`generate: true`). To add a string, add the key to both ARB files and run `flutter gen-l10n`. The generated files are ignored by Git.

## Technology choices

| Technology | Reason |
| --- | --- |
| Flutter and Material 3 | Provide responsive score and control layouts, a themed light and dark palette, labeled score actions, and screen-reader announcements. |
| Riverpod | Inject the demo or Firebase repository and expose match, connection, and referee access as typed streams. |
| Firebase Realtime Database | Subscribe to a match path and apply referee updates as transactions. |
| Firebase Auth | Authenticate referees and store session credentials through the platform SDK. |
| go_router | Define separate spectator, referee, and settings routes. |
| SharedPreferencesAsync and Flutter localization | Preserve appearance preferences and generate typed English and Turkish strings. |

## Architecture

```mermaid
flowchart TD
    V["Spectator board and referee desk"] --> P["Riverpod streams and update state"]
    P --> C["ScoreboardRepository and match rules"]
    D["In-memory demo"] -. implements .-> C
    R["Realtime Database adapter"] -. implements .-> C
    R --> A["Firebase Auth"]
    R --> S["Realtime Database Security Rules"]
    S --> DB[("Match state and referee assignments")]
```

```text
.
├── .github/workflows/ci.yml
├── android/
├── backend/
│   ├── database.test.mjs
│   ├── fixtures.mjs
│   └── seed-emulator.mjs
├── docs/screenshots/
├── integration_test/match_flow_test.dart
├── ios/
├── lib/
│   ├── core/
│   ├── features/scoreboard/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── l10n/
│   ├── main.dart
│   └── scoreboard_app.dart
├── test/
├── tool/check_coverage.dart
├── database.rules.json
├── firebase.json
├── package-lock.json
├── pubspec.lock
└── pubspec.yaml
```

## Database schema

| Path | Type | Purpose |
| --- | --- | --- |
| `matches/{matchId}/home`, `matches/{matchId}/away` | String | Public display names provisioned by an administrator. |
| `matches/{matchId}/state/phase` | Enum string | `scheduled`, `firstHalf`, `halfTime`, `secondHalf`, or `finished`. |
| `matches/{matchId}/state/homeScore`, `awayScore` | Integer | Goals per side from 0 to 99. |
| `matches/{matchId}/state/revision` | Integer | Starts at 0 and increases by one for each committed action. |
| `matches/{matchId}/state/updatedAt` | Integer | Server timestamp in epoch milliseconds. |
| `officials/{matchId}/{uid}` | Boolean | An administrator grants access with `true`. Each referee can read their own assignment. |

A known match path is public. Collection enumeration, changes to team names, and referee assignment writes are denied to app clients. Every referee action uses the revision shown on screen. If a competing update wins, the client asks the referee to review the new score before resubmitting. Transactions wait for a server response before publishing local score changes. An in-flight transaction can remain pending during a connection loss. [Firebase transactions](https://firebase.google.com/docs/database/flutter/read-and-write#save_data_as_transactions) · [Realtime Database rules](https://firebase.google.com/docs/database/security/rules-conditions)

## Run the demo

Use Flutter **3.47.7** and Dart **3.13.5**. The Android application is verified on an API 36 emulator. Building for iOS requires macOS and Xcode.

```bash
git clone https://github.com/yunusemrekayadev/match-scoreboard.git
cd match-scoreboard
flutter pub get --enforce-lockfile
flutter run -d emulator-5554
```

Open **Referee desk**, choose **Open demo controls**, and record a goal. Return to **Spectator view** to see the updated match. Demo edits are held in memory for the session.

## Run with the Firebase Local Emulator Suite

Use Node.js **24** and Java **21** or later. From the repository root, start the services in one terminal.

```bash
npm ci
npm run emulators
```

Run the fixture setup and launch the app in a second terminal. The Android forwards keep the app connected to the loopback address advertised by the database emulator, including after a reconnect. The iOS simulator can reach the host loopback directly.

```bash
npm run seed:emulator
adb -s emulator-5554 reverse tcp:9099 tcp:9099
adb -s emulator-5554 reverse tcp:9000 tcp:9000
flutter run --dart-define=SCOREBOARD_BACKEND=emulator -d emulator-5554
```

Sign in with `referee@example.test` and `match-demo-only` in the referee desk. These credentials are only seeded in the local Auth emulator. The local script preserves an existing match state. Restart the emulators without persisted data for a fresh match. Both platforms use `127.0.0.1` by default. Supply `FIREBASE_EMULATOR_HOST` if your emulators advertise a different reachable address. [Connect to the Realtime Database emulator](https://firebase.google.com/docs/emulator-suite/connect_rtdb)

### Connect your own Firebase project

1. Register the Android and iOS apps as needed. Enable Email/Password in Firebase Auth and create a Realtime Database instance.
2. Install the Firebase CLI with `npm ci`, sign in with `npm exec -- firebase login`, and deploy the rules using `npm exec -- firebase deploy --only database --project YOUR_FIREBASE_PROJECT_ID`.
3. Use the Firebase Console or a trusted Admin SDK process to create test users, provision the match shape shown in the schema, and write `true` at the authorized referee path. Start a new match with phase `scheduled`, a 0–0 score, revision 0, and a server timestamp.
4. Set `SCOREBOARD_BACKEND=firebase`, `MATCH_ID`, `FIREBASE_PROJECT_ID`, `FIREBASE_API_KEY`, `FIREBASE_SENDER_ID`, `FIREBASE_DATABASE_URL`, and the platform's `FIREBASE_ANDROID_APP_ID` or `FIREBASE_IOS_APP_ID` in an ignored `.env` file. Pass it to Flutter as shown below. Use the database URL shown in the Firebase Console and keep administrative credentials on the server.

```bash
flutter run --dart-define-from-file=.env
```

## Tests and CI

```bash
flutter analyze
flutter test --coverage
dart run tool/check_coverage.dart
npm run test:rules
flutter test integration_test -d emulator-5554
```

Keep the Android port forwards active. The following command starts and seeds fresh Firebase emulators for the authenticated Android test.

```bash
npm exec -- firebase emulators:exec --only auth,database --project demo-match-scoreboard "npm run seed:emulator && flutter test --no-pub integration_test -d emulator-5554 --dart-define=SCOREBOARD_BACKEND=emulator"
```

The Actions workflow checks formatting and analysis, enforces **60% application line coverage**, runs the rules and Android integration suites, and builds a downloadable demo APK. Successful runs for `main`, `dev`, and `test` record a preview in the matching environment. Commits follow Conventional Commits.

## Engineering skills demonstrated

Public subscription design, per-match authorization, Firebase transactions under concurrent edits, offline spectator UX, and end-to-end tests around a live Flutter data stream.

## Roadmap

- Add a published fixture list and links to individual matches.
- Add a server-maintained goal timeline and referee audit history.

## License

[MIT](LICENSE)
