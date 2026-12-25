# DailyDashboard

Plan your day, keep notes and record routines in a Flutter app that works offline on Android and Windows.

[Build status](BUILD_STATUS.md) · [Run locally](#run-locally) · [Architecture](#architecture)

> **Project status:** V1 prototype: SQLite on Android/Windows, web compatibility mode, optional Supabase sync; final real-device sync verification and some deeper workflows remain open.

**Try it offline**  
Create a task and a note without signing in. Close the app, reopen it and check that both entries remain on the device. Test account sync separately.

![Illustrative DailyDashboard workflow: Log: Tasks / notes / records → Store: Local SQLite → Sync: Optional Supabase → Review: Summaries & export](docs/portfolio-flow.svg)

<sub>Animated workflow illustration; not a recording or performance result.</sub>

DailyDashboard is a standalone, private, manual daily-life tracker built with Flutter. It works offline first and can securely sync signed-in data through Supabase. It contains no AI, chatbot, Jarvis, bank integration, social network, or automatic recognition features.

## What works now

- Responsive phone navigation and intentional desktop sidebar
- Today dashboard, fast Quick Add, and `Ctrl+N` desktop shortcut
- Tasks/reminders, priorities, categories, recurrence metadata, calendar agenda, completion, and local notification scheduling
- Alarm records with repeat/snooze/vibration preferences and supported-platform scheduling
- Searchable, pinned, tagged, archiveable plain/checklist notes
- Weight/body, gym, nutrition/macros, water, sleep, habits, routines, and custom tracker logging/history
- Exercise library, workout templates, repeat-last-workout action, volume/PR metadata
- Reusable saved foods with per-serving macros, plus meal templates that combine saved foods and log a complete meal in one action
- Expenses/income/transfers, budgets, categories, subscriptions, totals, and charts
- Journal entries with related same-day data
- Global search, weekly/monthly deterministic summaries, and charts
- JSON full backup and CSV export for key modules
- Light, dark, and system themes; units, currency, week start, daily targets, and notification preferences
- SQLite persistence on Android/Windows with a pending-change sync queue
- Supabase email/password Auth, automatic pull/merge/push sync for records and shared settings, last-write-wins conflict handling, normalized SQL migration, indexes, triggers, and owner-only RLS

## Architecture

```text
Flutter UI (Material 3, adaptive shell)
             │
      Riverpod controller
             │
   repository/service boundary
       ┌─────┴─────┐
 local SQLite   Supabase adapter
  + sync queue    + Auth/RLS
```

Local SQLite is the primary V1 store because it is mature on Android and Windows, works without a network, and keeps logging fast. Every mutation is marked pending in `sync_queue`. Cloud configuration is optional. Last-write-wins uses `updated_at`; no CRDT is introduced.

The present breadth-first client stores local module entries through a typed record envelope so every module is usable today. The cloud migration is normalized by domain. Moving each client repository from the envelope to its normalized cloud table is deliberately isolated behind the repository/sync boundary.

Key locations:

- `lib/src/models/` — typed records and settings
- `lib/src/data/` — SQLite store and sync queue
- `lib/src/state/` — Riverpod application controller and derived summaries
- `lib/src/services/` — notifications and Supabase sync abstraction
- `lib/src/ui/` — adaptive shell, pages, reusable components, and editors
- `supabase/migrations/001_initial_schema.sql` — complete schema, indexes, triggers, and RLS
- `BUILD_STATUS.md` — verified status and remaining environment/account work

## Run locally

The Flutter SDK downloaded for this workspace is at `..\..\work\flutter-sdk` relative to this project.

### Web preview (works on this machine now)

```powershell
.\scripts\run_web.ps1
```

### Windows

Launch the compiled desktop app:

```powershell
.\scripts\run_windows.ps1
```

To rebuild it after changing code:

```powershell
.\scripts\run_windows.ps1 -Rebuild
```

The build script automatically uses a temporary short drive path when needed to avoid Windows' legacy 260-character native-linker limit.

The ready-to-extract Windows package is `dist\DailyDashboard-Windows-x64-v1.2.0.zip`.

### Android

The workspace includes a configured Android command-line SDK. Build the APK with:

```powershell
.\scripts\build_android.ps1
```

The installable file is created at `build\app\outputs\flutter-apk\app-release.apk`. To install directly over USB after enabling Developer options and USB debugging on the phone:

```powershell
& '..\..\work\android-sdk\platform-tools\adb.exe' devices
& '..\..\work\android-sdk\platform-tools\adb.exe' install -r '.\build\app\outputs\flutter-apk\app-release.apk'
```

For this workspace, the ready-to-transfer copy is `dist\DailyDashboard-Android-v1.2.0.apk`. It is signed for personal sideloading, not Play Store publication. Version 1.2.0 synchronizes activity records, saved foods, meal templates, and shared settings—including all daily targets—between signed-in devices.

## Connect Supabase

1. Create a Supabase project.
2. Install the Supabase CLI and sign in.
3. From this directory, link the project and run the migration:

```powershell
supabase link --project-ref <your-project-ref>
supabase db push
```

4. Get the Project URL and publishable/anon key from Supabase project settings.
5. Run with compile-time values (secrets remain outside Git):

```powershell
& '..\..\work\flutter-sdk\bin\flutter.bat' run -d windows `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

The checked-in `.env.example` documents the names only. A local `supabase.local.json` may be used by the helper scripts and is ignored by Git so project configuration is never committed.

## Notifications and alarms

Android/iOS/macOS/Linux use `flutter_local_notifications`. Android 13+ asks for notification permission; exact alarms can additionally require exact-alarm access and may still be delayed by OEM battery policies. Windows scheduled local notifications are not claimed in this V1. DailyDashboard does not bypass operating-system power/security policies and should not be relied on as a safety-critical alarm clock.

## Verify

```powershell
.\scripts\verify.ps1
```

This formats the source, runs the analyzer, runs all tests, and creates a release web build.

## Data and privacy

Local data is stored under the operating system's application-support directory in `daily_dashboard.sqlite`. Exports are written to `Documents\DailyDashboard\exports`. The app contains no analytics or advertising. Cloud data is protected by Supabase Row Level Security so authenticated users can only access rows whose `user_id` matches their account.

## V1 follow-ups

See `BUILD_STATUS.md` for the precise boundary. Important follow-ups are normalized per-module cloud repositories, true structured set-by-set workout editing, recurrence materialization, data import, Windows notifications, and biometric app lock. The current interfaces expose these areas without pretending account/platform-dependent work is finished.
