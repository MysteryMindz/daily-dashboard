# Personal v1.3.0

- Home day review, backdated logging, macro targets, repeat with undo, overdue tasks, calendar selection, full-period insights and category browsing.
- Personal mode skips licensing. Keep deferred SQL outside migrations.
- Before upgrading, sync and export both v1.2 installations. Signed-in users get a separate cache populated by cloud sync. Unsynced legacy entries remain in the local workspace. Sign out and choose Open local data to access them. Restart to return to sign-in. No automatic transfer.
- 15 tests passed. Physical two-device sync and notification delivery still need confirmation.

## Historical v1.2 notes

# DailyDashboard build status

Updated: 2026-10-05 (Asia/Calcutta)

## Verified complete in this repository

- Flutter project and Git repository scaffold for Android, Windows, and web
- Material 3 light/dark themes and adaptive phone/desktop shell
- Home, Plan, Calendar, Track, Money, Notes, Journal, Insights, Settings, Search, and Quick Add screens
- Local CRUD, archive/delete/completion actions, validation, empty states, and same-session search/summary updates
- Persistent SQLite database for Android/Windows plus sync queue; in-memory compatibility mode on web
- Central local notification service and Android manifest permissions/boot receivers
- JSON backup and module CSV export service
- Supabase initialization, email/password auth UI, automatic offline queue pull/merge/push sync, and last-write-wins shared-settings sync
- Reusable saved-food library with serving labels, default meal, calories, and macros; entries can be edited, deleted, or logged in scaled portions
- Meal-template editor that combines saved foods, calculates totals live, preserves item snapshots, and logs a complete meal in one action
- Complete normalized cloud migration for every requested domain table, timestamps, useful indexes, triggers, and owner-only RLS
- Analyzer: **No issues found**
- Tests: **9 passed**
- Release web build: **succeeded** (`build/web`)
- Release Windows build: **succeeded** (`dist/DailyDashboard-Windows-x64-v1.2.0.zip`); product version `1.2.0+5` and embedded Supabase configuration verified
- Release Android APK build: **succeeded** (`dist/DailyDashboard-Android-v1.2.0.apk`, 61.8 MB); version code `5`, `android.permission.INTERNET`, and the embedded Supabase configuration verified
- Android toolchain: **installed and verified** (SDK/API 36, build-tools 36.0.0, NDK 28.2, Java 17, licenses accepted)
- Live Supabase migration: **applied successfully** to the configured DailyDashboard project
- Supabase REST verification: **HTTP 200** for `app_records` with anonymous access correctly returning no RLS-visible rows
- Rendered runtime check: desktop and 390×844 phone layouts inspected; mobile dashboard/tracker overflow defects corrected
- Real-flow check: saved food → meal template → scaled quick log updated the daily nutrition calories and all four macro totals

## Implemented as a usable V1, with deeper workflow work remaining

- Repeat rules, reminder offsets, gym sets, habit schedules, routine items, and custom tracker definitions are captured and editable, but their advanced V2 engines/editors are not yet fully normalized in the local client.
- The V1 cloud adapter uses the `app_records` sync envelope while the normalized domain tables remain available for deeper per-module repositories.
- Last-write-wins, queued retries, remote pulls, deletion propagation, auth-state refresh, 15-second foreground polling, and resume-time sync are implemented. The user must install v1.2.0 and remain signed in on both devices for the final real-device check.
- Exact alarm behavior is OS-dependent. Windows scheduled notifications are unavailable in this V1.
- Import is deferred; exports are versioned for a future importer.
- Account deletion needs a secure Supabase Edge Function after the project exists.
- Biometric app lock is shown as unavailable rather than providing misleading protection.

## Remaining machine/account steps

- Install v1.2.0 on both devices and sign in to the same DailyDashboard account to activate settings, record, saved-food, and meal-template sync.
- No Android phone was connected during the build. The APK is ready for manual transfer/install or ADB installation after USB debugging is enabled.
- The personal-use APK currently uses Flutter's local debug signing key. A private long-term release key is required before Play Store distribution.

These remaining steps do not affect the clean analyzer result, tests, release builds, live schema verification, or local rendered-flow verification.
