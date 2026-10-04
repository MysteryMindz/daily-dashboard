-- DailyDashboard V1 normalized cloud schema. Run with `supabase db push`.
create extension if not exists pgcrypto;

create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end;
$$;

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.user_settings (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  theme text not null default 'system', currency text not null default 'INR', metric_units boolean not null default true,
  week_starts_monday boolean not null default true, notifications_enabled boolean not null default true,
  water_target_ml integer not null default 2500, calorie_target integer not null default 2200,
  protein_target integer not null default 120, carbs_target integer not null default 250, fat_target integer not null default 70,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz,
  unique(user_id)
);

create table public.tasks (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  title text not null, description text, due_at timestamptz, all_day boolean not null default false,
  category text, priority text not null default 'normal' check (priority in ('low','normal','high','urgent')),
  is_completed boolean not null default false, completed_at timestamptz, repeat_rule jsonb not null default '{}', notes text,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);
create table public.reminder_notifications (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  task_id uuid references public.tasks(id) on delete cascade, remind_at timestamptz not null, offset_minutes integer,
  platform_notification_id integer, is_enabled boolean not null default true,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);
create table public.alarms (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  label text not null, alarm_time time not null, next_fire_at timestamptz, enabled boolean not null default true,
  repeat_weekdays integer[] not null default '{}', snooze_minutes integer not null default 10, sound text, vibrate boolean not null default true,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);
create table public.notes (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  title text not null default '', body text not null default '', note_type text not null default 'plain' check (note_type in ('plain','checklist')),
  checklist jsonb not null default '[]', color integer, is_pinned boolean not null default false, is_archived boolean not null default false,
  tags text[] not null default '{}', linked_task_id uuid references public.tasks(id) on delete set null,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);

create table public.weight_entries (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  measured_at timestamptz not null default now(), weight_kg numeric(7,3) not null, body_fat_percent numeric(5,2), notes text,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);
create table public.body_measurements (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  measured_at timestamptz not null default now(), waist_cm numeric(7,2), chest_cm numeric(7,2), arm_cm numeric(7,2),
  hip_cm numeric(7,2), thigh_cm numeric(7,2), custom_values jsonb not null default '{}', notes text,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);

create table public.exercises (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  name text not null, category text, primary_muscle text, equipment text, notes text,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);
create table public.workout_templates (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  name text not null, notes text, created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);
create table public.workout_template_exercises (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  template_id uuid not null references public.workout_templates(id) on delete cascade,
  exercise_id uuid not null references public.exercises(id) on delete cascade, position integer not null,
  target_sets integer, target_reps text, target_weight_kg numeric(8,2), notes text,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);
create table public.workouts (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  template_id uuid references public.workout_templates(id) on delete set null, name text not null,
  started_at timestamptz not null, ended_at timestamptz, duration_minutes integer, notes text,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);
create table public.workout_sets (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  workout_id uuid not null references public.workouts(id) on delete cascade, exercise_id uuid not null references public.exercises(id),
  set_number integer not null, weight_kg numeric(8,2), reps integer, duration_seconds integer, distance_meters numeric(10,2),
  rpe numeric(3,1), is_warmup boolean not null default false, is_pr boolean not null default false, notes text,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);

create table public.foods (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  name text not null, serving_label text, serving_grams numeric(9,2), calories numeric(9,2) not null default 0,
  protein_g numeric(9,2) not null default 0, carbs_g numeric(9,2) not null default 0, fat_g numeric(9,2) not null default 0,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);
create table public.saved_meals (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  name text not null, meal_type text, created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);
create table public.saved_meal_items (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  saved_meal_id uuid not null references public.saved_meals(id) on delete cascade, food_id uuid not null references public.foods(id),
  servings numeric(8,3) not null default 1, created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);
create table public.food_logs (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  food_id uuid references public.foods(id) on delete set null, food_name text not null, logged_at timestamptz not null default now(),
  meal_type text not null default 'snack', servings numeric(8,3) not null default 1, calories numeric(9,2) not null default 0,
  protein_g numeric(9,2) not null default 0, carbs_g numeric(9,2) not null default 0, fat_g numeric(9,2) not null default 0,
  notes text, created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);
create table public.nutrition_goals (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  effective_from date not null default current_date, calorie_target integer, protein_target_g numeric(8,2), carbs_target_g numeric(8,2), fat_target_g numeric(8,2),
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);

create table public.sleep_entries (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  bedtime timestamptz not null, wake_time timestamptz not null, duration_minutes integer not null, manual_duration boolean not null default false,
  quality integer check (quality between 1 and 5), notes text,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);
create table public.water_entries (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  logged_at timestamptz not null default now(), amount_ml integer not null check (amount_ml > 0),
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);
create table public.habits (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  name text not null, habit_type text not null check (habit_type in ('boolean','number','duration')), unit text,
  target numeric(10,2), schedule jsonb not null default '{}', reminder_times time[] not null default '{}', enabled boolean not null default true,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);
create table public.habit_entries (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  habit_id uuid not null references public.habits(id) on delete cascade, entry_date date not null,
  boolean_value boolean, numeric_value numeric(10,2), duration_minutes integer, notes text,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz,
  unique(habit_id, entry_date)
);
create table public.routines (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  name text not null, schedule jsonb not null default '{}', enabled boolean not null default true,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);
create table public.routine_items (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  routine_id uuid not null references public.routines(id) on delete cascade, title text not null, position integer not null,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);
create table public.routine_entries (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  routine_id uuid not null references public.routines(id) on delete cascade, entry_date date not null,
  completed_item_ids uuid[] not null default '{}', completed_at timestamptz,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz,
  unique(routine_id, entry_date)
);
create table public.custom_trackers (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  name text not null, description text, tracker_type text not null check (tracker_type in ('number','duration','boolean','rating','text')),
  unit text, target numeric(12,3), schedule jsonb not null default '{}', reminders jsonb not null default '[]',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);
create table public.custom_tracker_entries (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  tracker_id uuid not null references public.custom_trackers(id) on delete cascade, logged_at timestamptz not null default now(),
  numeric_value numeric(14,3), boolean_value boolean, text_value text, duration_minutes integer, rating_value integer, notes text,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);

create table public.transaction_categories (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  name text not null, kind text not null default 'expense', color integer, icon text,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz,
  unique(user_id, name, kind)
);
create table public.transactions (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  transaction_type text not null check (transaction_type in ('expense','income','transfer')), amount numeric(14,2) not null check (amount >= 0),
  occurred_at timestamptz not null default now(), category_id uuid references public.transaction_categories(id) on delete set null,
  description text not null, payment_method text, notes text, recurring boolean not null default false,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);
create table public.budgets (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  month date not null, amount numeric(14,2) not null check (amount >= 0), category_id uuid references public.transaction_categories(id) on delete cascade,
  alert_threshold_percent integer default 80, created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);
create table public.subscriptions (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  name text not null, amount numeric(14,2) not null check (amount >= 0), frequency text not null,
  next_due_date date not null, category_id uuid references public.transaction_categories(id) on delete set null,
  notes text, enabled boolean not null default true, reminder_days_before integer[] not null default '{1}',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz
);
create table public.journal_entries (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  entry_date date not null, body text not null default '', mood text, energy integer check (energy between 1 and 10), highlights text,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), deleted_at timestamptz,
  unique(user_id, entry_date)
);

-- Generic offline-sync envelope used by the current client adapter. Normalized
-- module repositories can replace it incrementally without changing local UX.
create table public.app_records (
  id uuid primary key, user_id uuid not null references auth.users(id) on delete cascade,
  type text not null, title text not null, occurred_at timestamptz not null, value numeric, unit text, note text,
  is_done boolean not null default false, is_archived boolean not null default false, color integer,
  details jsonb not null default '{}', created_at timestamptz not null, updated_at timestamptz not null, deleted_at timestamptz
);

-- Common query indexes.
create index tasks_user_due_idx on public.tasks(user_id, due_at) where deleted_at is null;
create index notes_user_updated_idx on public.notes(user_id, updated_at desc) where deleted_at is null;
create index weight_user_date_idx on public.weight_entries(user_id, measured_at desc) where deleted_at is null;
create index workouts_user_date_idx on public.workouts(user_id, started_at desc) where deleted_at is null;
create index food_logs_user_date_idx on public.food_logs(user_id, logged_at desc) where deleted_at is null;
create index sleep_user_date_idx on public.sleep_entries(user_id, bedtime desc) where deleted_at is null;
create index water_user_date_idx on public.water_entries(user_id, logged_at desc) where deleted_at is null;
create index transactions_user_date_idx on public.transactions(user_id, occurred_at desc) where deleted_at is null;
create index journal_user_date_idx on public.journal_entries(user_id, entry_date desc) where deleted_at is null;
create index app_records_user_updated_idx on public.app_records(user_id, updated_at desc);

-- Enable RLS and create owner-only policies on every user-owned table.
do $$
declare table_name text;
begin
  foreach table_name in array array[
    'user_settings','tasks','reminder_notifications','alarms','notes','weight_entries','body_measurements',
    'exercises','workout_templates','workout_template_exercises','workouts','workout_sets','foods','saved_meals',
    'saved_meal_items','food_logs','nutrition_goals','sleep_entries','water_entries','habits','habit_entries',
    'routines','routine_items','routine_entries','custom_trackers','custom_tracker_entries','transaction_categories',
    'transactions','budgets','subscriptions','journal_entries','app_records'
  ] loop
    execute format('alter table public.%I enable row level security', table_name);
    execute format('create policy "owner_select" on public.%I for select using (auth.uid() = user_id)', table_name);
    execute format('create policy "owner_insert" on public.%I for insert with check (auth.uid() = user_id)', table_name);
    execute format('create policy "owner_update" on public.%I for update using (auth.uid() = user_id) with check (auth.uid() = user_id)', table_name);
    execute format('create policy "owner_delete" on public.%I for delete using (auth.uid() = user_id)', table_name);
    execute format('create trigger set_updated_at before update on public.%I for each row execute function public.set_updated_at()', table_name);
  end loop;
end $$;

alter table public.profiles enable row level security;
create policy "profile_select" on public.profiles for select using (auth.uid() = id);
create policy "profile_insert" on public.profiles for insert with check (auth.uid() = id);
create policy "profile_update" on public.profiles for update using (auth.uid() = id) with check (auth.uid() = id);
create policy "profile_delete" on public.profiles for delete using (auth.uid() = id);
create trigger set_updated_at before update on public.profiles for each row execute function public.set_updated_at();

create or replace function public.handle_new_user()
returns trigger security definer set search_path = public language plpgsql as $$
begin
  insert into public.profiles(id, display_name) values (new.id, coalesce(new.raw_user_meta_data->>'display_name', split_part(new.email, '@', 1)));
  insert into public.user_settings(user_id) values (new.id);
  insert into public.transaction_categories(user_id, name, kind) values
    (new.id, 'Groceries', 'expense'),
    (new.id, 'Transport', 'expense'),
    (new.id, 'Housing', 'expense'),
    (new.id, 'Health', 'expense'),
    (new.id, 'Entertainment', 'expense'),
    (new.id, 'Salary', 'income');
  return new;
end;
$$;
create trigger on_auth_user_created after insert on auth.users for each row execute function public.handle_new_user();

grant usage on schema public to authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;
grant usage, select on all sequences in schema public to authenticated;
