# DailyDashboard

DailyDashboard is a standalone, private, manual daily-life tracker built with Flutter. It runs in a fully functional local-only mode and is prepared for Supabase Auth/Postgres sync when project credentials are supplied. It contains no AI, chatbot, Jarvis, bank integration, social network, or automatic recognition features.

## What works now

- Responsive phone navigation and intentional desktop sidebar
- Today dashboard, fast Quick Add, and `Ctrl+N` desktop shortcut
- Tasks/reminders, priorities, categories, recurrence metadata, calendar agenda, completion, and local notification scheduling
- Alarm records with repeat/snooze/vibration preferences and supported-platform scheduling
- Searchable, pinned, tagged, archiveable plain/checklist notes
- Weight/body, gym, nutrition/macros, water, sleep, habits, routines, and custom tracker logging/history
- Exercise library, workout templates, repeat-last-workout action, volume/PR metadata
- Saved foods and meal templates
- Expenses/income/transfers, budgets, categories, subscriptions, totals, and charts
- Journal entries with related same-day data
- Global search, weekly/monthly deterministic summaries, and charts
- JSON full backup and CSV export for key modules
- Light, dark, and system themes; units, currency, week start, daily targets, and notification preferences
- SQLite persistence on Android/Windows with a pending-change sync queue
- Supabase-ready email/password Auth screen, sync adapter, complete normalized SQL migration, indexes, triggers, and owner-only RLS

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

First install Visual Studio's **Desktop development with C++** workload including MSVC, CMake tools, and the Windows 10/11 SDK. Enable Windows Developer Mode so Flutter can create plugin symlinks. Then:

```powershell
.\scripts\run_windows.ps1
```

### Android

Install Android Studio and its Android SDK/command-line tools, accept licenses, and create or connect a device. Then:

```powershell
& '..\..\work\flutter-sdk\bin\flutter.bat' doctor --android-licenses
& '..\..\work\flutter-sdk\bin\flutter.bat' devices
& '..\..\work\flutter-sdk\bin\flutter.bat' run -d <device-id>
```

Build an APK after the SDK is ready:

```powershell
& '..\..\work\flutter-sdk\bin\flutter.bat' build apk --release
```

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
  --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLISHABLE_KEY
```

The checked-in `.env.example` documents the names only; the app intentionally does not bundle a plaintext `.env` file.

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

See `BUILD_STATUS.md` for the precise boundary. Important follow-ups are normalized per-module cloud pull/merge, true structured set-by-set workout editing, recurrence materialization, one-tap saved meal reuse, data import, Windows notifications, and biometric app lock. The current interfaces expose these areas without pretending account/platform-dependent work is finished.
