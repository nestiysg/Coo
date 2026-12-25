# Coo

Coo guides parents step by step, from planning a baby to the first day of school,
and keeps every record in one place.

The guide is **Coo**, the mama bird. **Bo** is the papa bird and **Pip** is the child,
who grows from an egg into a schoolchild as the family moves through each stage.

<img src="docs/screenshots/02-journey.png" width="260" alt="Journey screen"> <img src="docs/screenshots/03-step.png" width="260" alt="Step screen"> <img src="docs/screenshots/05-vault.png" width="260" alt="Vault screen">

Built with **Flutter** for Android, iOS and the web.

## Version 1: what's in it

| Area | What it does |
|---|---|
| **Onboarding** | Parents' names, then *planning*, *expecting* (due date, or calculated from the last period) or *child is here* (birth date). A "sample family" option lets anyone explore first. |
| **Journey** | A row of stage tabs (Planning → Pregnancy → Baby → Toddler → Preschool → School). The current stage shows **This week's steps**, **Coming up**, and a **Catch up** list for steps that closed before the family joined, so late joiners aren't flooded with "overdue". |
| **Step detail** | Why the step matters, a country caveat where rules vary, a checklist, an appointment date, and a link to save the result in the Vault. Ticking every task completes the step. |
| **Vault** | Records in five categories: Health & scans, Vaccines, Growth (with a weight chart), Milestones, Documents. |
| **Calendar** | The next 12 months: what's due now, then each month's steps, with booked appointments highlighted. |
| **Family** | Profile and details, the big life events ("We're expecting", "Our baby has arrived") that move the journey on, a guidance disclaimer, and delete-all-data. |

All dates are chosen with the native date picker. The journey has 53 steps across
6 stages, in `lib/data/content.dart`.

### Important limits of v1

- **Content needs clinical review.** The guidance is general and written to be safe across
  countries. Anything that varies by country (vaccine schedules, registration deadlines,
  school intake) is flagged in the app. Before a public launch, a qualified clinician
  must review every step and the content must be localised for each launch country.
- **Data stays on the device only** (SharedPreferences). There are no accounts, no sync
  between partners and no backup yet. Deleting the app deletes the data.
- **One child per family.**

## Run it

Requirements: Flutter 3.50 or later (Dart 3.14).

```bash
flutter pub get
flutter run              # pick an Android emulator, iOS simulator, a phone, or Chrome
flutter test             # unit tests for dates and the journey engine, plus UI tests
flutter analyze          # static checks
flutter build apk        # Android
flutter build ipa        # iOS (needs a Mac with Xcode)
flutter build web        # web
```

Material widgets come from the standalone `material_ui` package (Flutter's Material
library moved out of the core framework), so import `package:material_ui/material_ui.dart`
rather than `package:flutter/material.dart`.

## How it's built

- **Flutter** with `material_ui`, using plain `Navigator` routes and a bottom `NavigationBar`
- **provider** + a `ChangeNotifier` store, saved with **shared_preferences**
- **flutter_svg** for the bird characters
- **Plus Jakarta Sans** font, bundled in `assets/fonts` (SIL Open Font License)

```
lib/
  main.dart               start-up: loads saved data, provides the store
  app.dart                MaterialApp, onboarding gate, bottom tabs
  theme.dart              colours, text styles, Material theme
  data/
    dates.dart            calendar-day maths (time-zone safe)
    models.dart           profile, steps, progress, Vault records
    content.dart          stages and steps (the guidance)
    engine.dart           works out what's due, overdue, upcoming
    store.dart            app state and saving
    demo.dart             sample family
  widgets/                characters, UI kit, stage art, step cards
  screens/                onboarding, journey, step, vault, new record, calendar, family
test/
  engine_test.dart        16 tests for dates, content and the engine
  app_test.dart           6 UI tests for the main flows
```

### How the journey engine works

Each step has a time window measured from one of three **anchors**:

- `planning`: days since the family started planning in the app
- `pregnancy`: weeks of pregnancy (due date = week 40)
- `birth`: the child's age. Before birth this is estimated from the due date and shown as *(est.)*.

From the family's dates and today's date, every step gets one status: `done`,
`due` (window open), `overdue`, `catchup` (closed before the family joined),
`upcoming`, `past` (an earlier stage) or `unavailable`. The engine is a set of
pure functions, so it is fully unit-tested.

## TestFlight (iPhone builds)

Coo uploads to TestFlight the same way as My Wallet: `.github/workflows/ios-testflight.yml` builds the
app on GitHub's Macs and sends it to App Store Connect. It **never runs on its own**. It runs only when
a tag named `testflight-<anything>` is pushed (for example `testflight-1.0.0-1`), or from
**Actions › iOS TestFlight › Run workflow** once the workflow is on `main`. Each run uses the
GitHub run number as the build number.

- App ID (bundle ID): `com.nestiy.coo` (Android: `com.nestiy.coo`), Apple team `R3Q895HZ3L`.
- Repository secrets (Settings › Secrets and variables › Actions): the same Apple Distribution
  certificate and App Store Connect API key as My Wallet and My Grocery, plus Coo's own App Store
  provisioning profile:

| Secret | What it is |
|---|---|
| `APPLE_CERTIFICATE_P12_BASE64` | Apple Distribution certificate (.p12), base64 |
| `APPLE_CERTIFICATE_PASSWORD` | the password chosen when exporting the .p12 |
| `APPLE_PROVISIONING_PROFILE_BASE64` | App Store profile for `com.nestiy.coo`, base64 |
| `APP_STORE_CONNECT_KEY_ID` | App Store Connect API key ID |
| `APP_STORE_CONNECT_ISSUER_ID` | App Store Connect issuer ID |
| `APP_STORE_CONNECT_KEY_P8` | the API key file's text (`-----BEGIN PRIVATE KEY----- ...`) |

If a secret is missing, the first step stops and names it.

## Roadmap ideas

1. **Ask Coo**: an AI helper that knows the child's history, with strict
   "see a doctor now" safety rules
2. Accounts and syncing between both parents, with an encrypted backup
3. Photo and document attachments in the Vault
4. Push reminders when a step opens or an appointment is near
5. Country packs: localised vaccine schedules, paperwork and school rules
6. Growth percentile charts (WHO standards), and support for more than one child
7. Export or share records, for example a vaccination record for school registration

## Android

`.github/workflows/android-play.yml` ("Android Play") builds Coo for Android whenever the Android project
changes: `coo-apk-N` under the run's *Artifacts* is an APK to install straight on a phone. With the four
`PLAY_` upload-key secrets it also makes the signed bundle for Google Play (`coo-aab-N`). Nothing goes to
Google Play without the owner's approval: run the workflow with "upload" ticked, or push a `play-*` tag
(needs `PLAY_SERVICE_ACCOUNT_JSON`, and the app made in Play Console with its first bundle uploaded by
hand). versionCode = 1000 + run number.
