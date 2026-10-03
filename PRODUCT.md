# DailyDashboard product context

DailyDashboard is a standalone personal daily-life tracker for one person using a phone and laptop. Its job is to make remembering, reminding, logging, tracking, reviewing, and backing up everyday information fast and calm. Manual entry is deliberate.

The common scene is a brief entry during the day and a quick review later. Frequent actions must take only a few taps. The product is private, local-first, useful without an account, and optionally synchronized through the user's own Supabase project.

DailyDashboard is not an AI assistant, second brain, chatbot, social network, bank client, smartwatch app, food-recognition tool, or collaborative database builder.

V1 targets Android and Windows first while preserving practical web/iOS compatibility. The cloud boundary is Supabase Auth/Postgres with secure RLS. Offline logging is non-negotiable; simple last-write-wins is acceptable.
