-- ============================================================
-- Verbally / [NOMBRE_DE_LA_APP]  - Esquema Supabase (PostgreSQL)
-- Ejecutar desde el SQL Editor de Supabase.
--
-- Incluye: auth helper, tablas, RLS, policies, roles auxiliares
-- y datos base (niveles, logros).
-- Este archivo NO inserta los 200 verbos (se hace en seed_verbs.sql).
-- ============================================================

-- Extensión para UUIDs
create extension if not exists "uuid-ossp";

-- ============================================================
-- Tabla: profiles
-- ============================================================
create table if not exists public.profiles (
  id uuid references auth.users on delete cascade primary key,
  name text not null default '',
  email text,
  avatar_url text,
  birth_date date,
  country text,
  xp integer not null default 0,
  current_level integer not null default 1,
  streak integer not null default 0,
  tutorial_completed boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ============================================================
-- Tabla: verbs
-- ============================================================
create table if not exists public.verbs (
  id uuid default uuid_generate_v4() primary key,
  base_form text not null,
  past text not null,
  past_participle text not null,
  spanish_meaning text not null,
  pronunciation text,
  memory_tip text,
  example_present text,
  example_past text,
  example_participle text,
  difficulty integer not null default 1,
  created_at timestamptz not null default now()
);
alter table public.verbs
  add constraint verbs_base_unique unique (base_form);

-- ============================================================
-- Tabla: levels
-- ============================================================
create table if not exists public.levels (
  id uuid default uuid_generate_v4() primary key,
  level_number integer not null unique,
  name text not null,
  description text,
  required_percentage integer not null default 100,
  created_at timestamptz not null default now()
);

-- ============================================================
-- Tabla: level_verbs  (relación ACUMULATIVA: el nivel N incluye
-- todos los verbos con difficulty <= N, es decir, repasa los de
-- niveles anteriores y añade sus 3 verbos nuevos)
-- ============================================================
create table if not exists public.level_verbs (
  id uuid default uuid_generate_v4() primary key,
  level_id uuid references public.levels(id) on delete cascade,
  verb_id uuid references public.verbs(id) on delete cascade,
  unique (level_id, verb_id)
);

-- ============================================================
-- Tabla: user_progress
-- ============================================================
create table if not exists public.user_progress (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users(id) on delete cascade not null,
  verb_id uuid references public.verbs(id) on delete cascade not null,
  attempts integer not null default 0,
  correct_answers integer not null default 0,
  incorrect_answers integer not null default 0,
  mastery_percentage integer not null default 0,
  last_practiced timestamptz,
  mastered boolean not null default false,
  unique (user_id, verb_id)
);

-- ============================================================
-- Tabla: user_levels
-- ============================================================
create table if not exists public.user_levels (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users(id) on delete cascade not null,
  level_id uuid references public.levels(id) on delete cascade not null,
  progress integer not null default 0,
  completed boolean not null default false,
  completed_at timestamptz,
  unique (user_id, level_id)
);

-- ============================================================
-- Tabla: achievements
-- ============================================================
create table if not exists public.achievements (
  id uuid default uuid_generate_v4() primary key,
  name text not null,
  description text not null,
  icon text not null default '🏆',
  requirement text not null,
  xp_reward integer not null default 0,
  created_at timestamptz not null default now()
);

-- ============================================================
-- Tabla: user_achievements
-- ============================================================
create table if not exists public.user_achievements (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users(id) on delete cascade not null,
  achievement_id uuid references public.achievements(id) on delete cascade not null,
  unlocked_at timestamptz not null default now(),
  unique (user_id, achievement_id)
);

-- ============================================================
-- Tabla: daily_activity
-- ============================================================
create table if not exists public.daily_activity (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users(id) on delete cascade not null,
  activity_date date not null,
  xp_earned integer not null default 0,
  exercises_completed integer not null default 0,
  study_seconds integer not null default 0,
  unique (user_id, activity_date)
);

-- ============================================================
-- Índices
-- ============================================================
create index if not exists idx_user_progress_user on public.user_progress(user_id);
create index if not exists idx_user_levels_user on public.user_levels(user_id);
create index if not exists idx_user_achievements_user on public.user_achievements(user_id);
create index if not exists idx_daily_activity_user on public.daily_activity(user_id, activity_date);
create index if not exists idx_level_verbs_level on public.level_verbs(level_id);

-- ============================================================
-- Función: registrar perfil automáticamente tras el signup
-- ============================================================
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, name, email, avatar_url)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'name', new.raw_user_meta_data->>'full_name', ''),
    new.email,
    new.raw_user_meta_data->>'avatar_url'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

-- Trigger que crea el perfil al crear el usuario
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- ============================================================
-- Función: actualizar updated_at automáticamente
-- ============================================================
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists set_profiles_updated_at on public.profiles;
create trigger set_profiles_updated_at
  before update on public.profiles
  for each row execute procedure public.set_updated_at();

-- ============================================================
-- ROW LEVEL SECURITY
-- ============================================================
alter table public.profiles enable row level security;
alter table public.verbs enable row level security;
alter table public.levels enable row level security;
alter table public.level_verbs enable row level security;
alter table public.user_progress enable row level security;
alter table public.user_levels enable row level security;
alter table public.achievements enable row level security;
alter table public.user_achievements enable row level security;
alter table public.daily_activity enable row level security;

-- --- profiles ---
-- Cada usuario puede editar su propio perfil.
create policy "profiles_update_own" on public.profiles
  for update using (auth.uid() = id);
-- Permitir que todos los autenticados lean la información del top
-- (nombres, avatares y XP para el ranking); editar solo el propio.
create policy "profiles_select_all" on public.profiles
  for select using (auth.role() = 'authenticated');
-- Permitir que la app cree su propio perfil si el trigger aún no corrió
-- (por ejemplo, si el usuario se creó antes de aplicar este schema).
create policy "profiles_insert_own" on public.profiles
  for insert with check (auth.uid() = id);

-- --- verbs (público de lectura para autenticados) ---
create policy "verbs_select_auth" on public.verbs
  for select using (auth.role() = 'authenticated');

-- --- levels (público de lectura para autenticados) ---
create policy "levels_select_auth" on public.levels
  for select using (auth.role() = 'authenticated');

-- --- level_verbs (público de lectura para autenticados) ---
create policy "level_verbs_select_auth" on public.level_verbs
  for select using (auth.role() = 'authenticated');

-- --- achievements (público de lectura para autenticados) ---
create policy "achievements_select_auth" on public.achievements
  for select using (auth.role() = 'authenticated');

-- --- user_progress (solo propio) ---
create policy "user_progress_select_own" on public.user_progress
  for select using (auth.uid() = user_id);
create policy "user_progress_insert_own" on public.user_progress
  for insert with check (auth.uid() = user_id);
create policy "user_progress_update_own" on public.user_progress
  for update using (auth.uid() = user_id);

-- --- user_levels (solo propio) ---
create policy "user_levels_select_own" on public.user_levels
  for select using (auth.uid() = user_id);
create policy "user_levels_insert_own" on public.user_levels
  for insert with check (auth.uid() = user_id);
create policy "user_levels_update_own" on public.user_levels
  for update using (auth.uid() = user_id);

-- --- user_achievements (solo propio) ---
create policy "user_achievements_select_own" on public.user_achievements
  for select using (auth.uid() = user_id);
create policy "user_achievements_insert_own" on public.user_achievements
  for insert with check (auth.uid() = user_id);
create policy "user_achievements_update_own" on public.user_achievements
  for update using (auth.uid() = user_id);

-- --- daily_activity (solo propio) ---
create policy "daily_activity_select_own" on public.daily_activity
  for select using (auth.uid() = user_id);
create policy "daily_activity_insert_own" on public.daily_activity
  for insert with check (auth.uid() = user_id);
create policy "daily_activity_update_own" on public.daily_activity
  for update using (auth.uid() = user_id);

-- ============================================================
-- GRANTS: permisos base a los roles (las políticas RLS por sí solas
-- no bastan; el rol debe tener GRANT sobre cada tabla).
-- ============================================================
grant usage on schema public to anon;
grant usage on schema public to authenticated;

-- --- profiles ---
grant select, insert, update on public.profiles to authenticated;

-- --- lectura pública para los catálogos ---
grant select on public.verbs to authenticated;
grant select on public.levels to authenticated;
grant select on public.level_verbs to authenticated;
grant select on public.achievements to authenticated;

-- --- datos del usuario ---
grant select, insert, update on public.user_progress to authenticated;
grant select, insert, update on public.user_levels to authenticated;
grant select, insert, update on public.user_achievements to authenticated;
grant select, insert, update on public.daily_activity to authenticated;

-- --- funciones RPC ---
grant execute on function public.increment_daily_activity(uuid, date, integer, integer, integer) to authenticated;

-- ============================================================
-- Datos base: Niveles (67 niveles; cada uno introduce 3 verbos
-- NUEVOS y repasa los de niveles anteriores)
-- 200 verbos / 3 = 66 niveles completos + 1 final con 2 verbos
-- ============================================================
insert into public.levels (level_number, name, description)
select
  g.n,
  'Nivel ' || g.n,
  'Aprende 3 verbos nuevos y repasa los anteriores.'
from generate_series(1, 67) as g(n)
on conflict (level_number) do nothing;

-- ============================================================
-- Datos base: Logros
-- ============================================================
insert into public.achievements (name, description, icon, requirement, xp_reward) values
  ('Primer paso', 'Completa tu primer ejercicio.', '🏆', 'first_exercise', 50),
  ('Sin errores', 'Completa un nivel sin equivocarte.', '⭐', 'perfect_level', 150),
  ('Nivel 1', 'Completa el nivel 1 al 100%.', '🥈', 'level:1', 55),
  ('Nivel 2', 'Completa el nivel 2 al 100%.', '🎖️', 'level:2', 60),
  ('Nivel 3', 'Completa el nivel 3 al 100%.', '🚀', 'level:3', 65),
  ('Nivel 4', 'Completa el nivel 4 al 100%.', '🔥', 'level:4', 70),
  ('Nivel 5', 'Completa el nivel 5 al 100%.', '💯', 'level:5', 75),
  ('Nivel 6', 'Completa el nivel 6 al 100%.', '📚', 'level:6', 80),
  ('Nivel 7', 'Completa el nivel 7 al 100%.', '🎯', 'level:7', 85),
  ('Nivel 8', 'Completa el nivel 8 al 100%.', '⚡', 'level:8', 90),
  ('Nivel 9', 'Completa el nivel 9 al 100%.', '🌟', 'level:9', 95),
  ('Nivel 10', 'Completa el nivel 10 al 100%.', '🎉', 'level:10', 100),
  ('Nivel 15', 'Completa el nivel 15 al 100%.', '🏆', 'level:15', 125),
  ('Nivel 20', 'Completa el nivel 20 al 100%.', '⭐', 'level:20', 150),
  ('Nivel 25', 'Completa el nivel 25 al 100%.', '🥈', 'level:25', 175),
  ('Nivel 30', 'Completa el nivel 30 al 100%.', '🎖️', 'level:30', 200),
  ('Nivel 35', 'Completa el nivel 35 al 100%.', '🚀', 'level:35', 225),
  ('Nivel 40', 'Completa el nivel 40 al 100%.', '🔥', 'level:40', 250),
  ('Nivel 45', 'Completa el nivel 45 al 100%.', '💯', 'level:45', 275),
  ('Nivel 50', 'Completa el nivel 50 al 100%.', '📚', 'level:50', 300),
  ('Nivel 55', 'Completa el nivel 55 al 100%.', '🎯', 'level:55', 325),
  ('Nivel 60', 'Completa el nivel 60 al 100%.', '⚡', 'level:60', 350),
  ('Nivel 65', 'Completa el nivel 65 al 100%.', '🌟', 'level:65', 375),
  ('Nivel 67', 'Completa el nivel 67 al 100%.', '🎉', 'level:67', 385),
  ('10 verbos dominados', 'Domina 10 verbos del juego.', '🏆', 'verbs:10', 70),
  ('20 verbos dominados', 'Domina 20 verbos del juego.', '⭐', 'verbs:20', 100),
  ('30 verbos dominados', 'Domina 30 verbos del juego.', '🥈', 'verbs:30', 130),
  ('40 verbos dominados', 'Domina 40 verbos del juego.', '🎖️', 'verbs:40', 160),
  ('50 verbos dominados', 'Domina 50 verbos del juego.', '🚀', 'verbs:50', 190),
  ('60 verbos dominados', 'Domina 60 verbos del juego.', '🔥', 'verbs:60', 220),
  ('70 verbos dominados', 'Domina 70 verbos del juego.', '💯', 'verbs:70', 250),
  ('80 verbos dominados', 'Domina 80 verbos del juego.', '📚', 'verbs:80', 280),
  ('90 verbos dominados', 'Domina 90 verbos del juego.', '🎯', 'verbs:90', 310),
  ('100 verbos dominados', 'Domina 100 verbos del juego.', '⚡', 'verbs:100', 340),
  ('110 verbos dominados', 'Domina 110 verbos del juego.', '🌟', 'verbs:110', 370),
  ('120 verbos dominados', 'Domina 120 verbos del juego.', '🎉', 'verbs:120', 400),
  ('130 verbos dominados', 'Domina 130 verbos del juego.', '🏆', 'verbs:130', 430),
  ('140 verbos dominados', 'Domina 140 verbos del juego.', '⭐', 'verbs:140', 460),
  ('150 verbos dominados', 'Domina 150 verbos del juego.', '🥈', 'verbs:150', 490),
  ('160 verbos dominados', 'Domina 160 verbos del juego.', '🎖️', 'verbs:160', 520),
  ('170 verbos dominados', 'Domina 170 verbos del juego.', '🚀', 'verbs:170', 550),
  ('180 verbos dominados', 'Domina 180 verbos del juego.', '🔥', 'verbs:180', 580),
  ('190 verbos dominados', 'Domina 190 verbos del juego.', '💯', 'verbs:190', 610),
  ('200 verbos dominados', 'Domina 200 verbos del juego.', '📚', 'verbs:200', 640),
  ('100 XP', 'Acumula 100 XP en total.', '🎯', 'xp:100', 10),
  ('250 XP', 'Acumula 250 XP en total.', '⚡', 'xp:250', 25),
  ('500 XP', 'Acumula 500 XP en total.', '🌟', 'xp:500', 50),
  ('1.000 XP', 'Acumula 1.000 XP en total.', '🎉', 'xp:1000', 100),
  ('2.000 XP', 'Acumula 2.000 XP en total.', '🏆', 'xp:2000', 200),
  ('3.000 XP', 'Acumula 3.000 XP en total.', '⭐', 'xp:3000', 300),
  ('5.000 XP', 'Acumula 5.000 XP en total.', '🥈', 'xp:5000', 500),
  ('7.500 XP', 'Acumula 7.500 XP en total.', '🎖️', 'xp:7500', 750),
  ('10.000 XP', 'Acumula 10.000 XP en total.', '🚀', 'xp:10000', 1000),
  ('15.000 XP', 'Acumula 15.000 XP en total.', '🔥', 'xp:15000', 1500),
  ('20.000 XP', 'Acumula 20.000 XP en total.', '💯', 'xp:20000', 2000),
  ('30.000 XP', 'Acumula 30.000 XP en total.', '📚', 'xp:30000', 3000),
  ('40.000 XP', 'Acumula 40.000 XP en total.', '🎯', 'xp:40000', 4000),
  ('50.000 XP', 'Acumula 50.000 XP en total.', '⚡', 'xp:50000', 5000),
  ('Racha de 2 días', 'Mantén una racha de 2 días seguidos de estudio.', '🌟', 'streak:2', 68),
  ('Racha de 3 días', 'Mantén una racha de 3 días seguidos de estudio.', '🎉', 'streak:3', 72),
  ('Racha de 5 días', 'Mantén una racha de 5 días seguidos de estudio.', '🏆', 'streak:5', 80),
  ('Racha de 7 días', 'Mantén una racha de 7 días seguidos de estudio.', '⭐', 'streak:7', 88),
  ('Racha de 10 días', 'Mantén una racha de 10 días seguidos de estudio.', '🥈', 'streak:10', 100),
  ('Racha de 14 días', 'Mantén una racha de 14 días seguidos de estudio.', '🎖️', 'streak:14', 116),
  ('Racha de 21 días', 'Mantén una racha de 21 días seguidos de estudio.', '🚀', 'streak:21', 144),
  ('Racha de 30 días', 'Mantén una racha de 30 días seguidos de estudio.', '🔥', 'streak:30', 180),
  ('Racha de 45 días', 'Mantén una racha de 45 días seguidos de estudio.', '💯', 'streak:45', 240),
  ('Racha de 60 días', 'Mantén una racha de 60 días seguidos de estudio.', '📚', 'streak:60', 300),
  ('Racha de 90 días', 'Mantén una racha de 90 días seguidos de estudio.', '🎯', 'streak:90', 420),
  ('Racha de 180 días', 'Mantén una racha de 180 días seguidos de estudio.', '⚡', 'streak:180', 780),
  ('Racha de 365 días', 'Mantén una racha de 365 días seguidos de estudio.', '🌟', 'streak:365', 1520),
  ('Racha de 5 respuestas', 'Consigue 5 respuestas correctas seguidas.', '🎉', 'answer_streak:5', 55),
  ('Racha de 10 respuestas', 'Consigue 10 respuestas correctas seguidas.', '🏆', 'answer_streak:10', 80),
  ('Racha de 15 respuestas', 'Consigue 15 respuestas correctas seguidas.', '⭐', 'answer_streak:15', 105),
  ('Racha de 20 respuestas', 'Consigue 20 respuestas correctas seguidas.', '🥈', 'answer_streak:20', 130),
  ('Racha de 25 respuestas', 'Consigue 25 respuestas correctas seguidas.', '🎖️', 'answer_streak:25', 155),
  ('Racha de 30 respuestas', 'Consigue 30 respuestas correctas seguidas.', '🚀', 'answer_streak:30', 180),
  ('Racha de 40 respuestas', 'Consigue 40 respuestas correctas seguidas.', '🔥', 'answer_streak:40', 230),
  ('Racha de 50 respuestas', 'Consigue 50 respuestas correctas seguidas.', '💯', 'answer_streak:50', 280),
  ('Racha de 60 respuestas', 'Consigue 60 respuestas correctas seguidas.', '📚', 'answer_streak:60', 330),
  ('Racha de 75 respuestas', 'Consigue 75 respuestas correctas seguidas.', '🎯', 'answer_streak:75', 405),
  ('Racha de 100 respuestas', 'Consigue 100 respuestas correctas seguidas.', '⚡', 'answer_streak:100', 530),
  ('50 ejercicios', 'Completa 50 ejercicios en total.', '🌟', 'exercises:50', 10),
  ('100 ejercicios', 'Completa 100 ejercicios en total.', '🎉', 'exercises:100', 20),
  ('250 ejercicios', 'Completa 250 ejercicios en total.', '🏆', 'exercises:250', 50),
  ('500 ejercicios', 'Completa 500 ejercicios en total.', '⭐', 'exercises:500', 100),
  ('1.000 ejercicios', 'Completa 1.000 ejercicios en total.', '🥈', 'exercises:1000', 200),
  ('2.500 ejercicios', 'Completa 2.500 ejercicios en total.', '🎖️', 'exercises:2500', 500),
  ('5.000 ejercicios', 'Completa 5.000 ejercicios en total.', '🚀', 'exercises:5000', 1000),
  ('10.000 ejercicios', 'Completa 10.000 ejercicios en total.', '🔥', 'exercises:10000', 2000),
  ('1 días de estudio', 'Estudia en 1 días distintos en total.', '💯', 'days:1', 43),
  ('3 días de estudio', 'Estudia en 3 días distintos en total.', '📚', 'days:3', 49),
  ('5 días de estudio', 'Estudia en 5 días distintos en total.', '🎯', 'days:5', 55),
  ('7 días de estudio', 'Estudia en 7 días distintos en total.', '⚡', 'days:7', 61),
  ('14 días de estudio', 'Estudia en 14 días distintos en total.', '🌟', 'days:14', 82),
  ('30 días de estudio', 'Estudia en 30 días distintos en total.', '🎉', 'days:30', 130),
  ('60 días de estudio', 'Estudia en 60 días distintos en total.', '🏆', 'days:60', 220),
  ('100 días de estudio', 'Estudia en 100 días distintos en total.', '⭐', 'days:100', 340),
  ('200 días de estudio', 'Estudia en 200 días distintos en total.', '🥈', 'days:200', 640),
  ('365 días de estudio', 'Estudia en 365 días distintos en total.', '🎖️', 'days:365', 1135)
on conflict (id) do nothing;

-- ============================================================
-- Vista para ranking (sin datos privados)
-- ============================================================
create or replace view public.leaderboard as
select
  p.id,
  p.name,
  p.avatar_url,
  p.xp,
  p.current_level
from public.profiles p
order by p.xp desc;

-- ============================================================
-- Función: incrementar actividad diaria (racha y estadísticas)
-- ============================================================
create or replace function public.increment_daily_activity(
  p_user_id uuid,
  p_date date,
  p_xp integer,
  p_exercises integer,
  p_seconds integer
)
returns void
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.daily_activity (user_id, activity_date, xp_earned, exercises_completed, study_seconds)
  values (p_user_id, p_date, p_xp, p_exercises, p_seconds)
  on conflict (user_id, activity_date)
  do update set
    xp_earned = public.daily_activity.xp_earned + excluded.xp_earned,
    exercises_completed = public.daily_activity.exercises_completed + excluded.exercises_completed,
    study_seconds = public.daily_activity.study_seconds + excluded.study_seconds;
end;
$$;
