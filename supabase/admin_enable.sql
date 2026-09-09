-- ============================================================
-- Verbally Admin - Permisos para la app de la profesora
-- ============================================================
-- Ejecutar desde el SQL Editor de Supabase.
--
-- Qué hace:
--  1) Añade la columna is_admin al perfil (default false).
--  2) Políticas RLS extra que SOLO quien tenga is_admin=true puede
--     leer el progreso/logros/actividad de TODOS los usuarios.
--  3) Función admin_get_players: lista compacta de jugadores con su
--     última sesión/actividad para la pantalla principal de la profe.
-- ============================================================

-- 1) Columna is_admin en profiles
alter table public.profiles add column if not exists is_admin boolean not null default false;

-- Índice útil para filtrar/ordenar
create index if not exists idx_profiles_is_admin on public.profiles(is_admin);

-- 2) Políticas RLS para el administrador: permite LEER datos de todos
--    (solo lectura; nunca borrar ni modificar).

-- --- profiles: el admin puede leer todos los perfiles (ya podía por
--     profiles_select_all, así que no hace falta una policy nueva).

-- --- user_progress (progreso por verbo): admin lee todo
drop policy if exists "user_progress_select_admin" on public.user_progress;
create policy "user_progress_select_admin" on public.user_progress
  for select using (
    exists (select 1 from public.profiles where id = auth.uid() and is_admin = true)
  );

-- --- user_levels: admin lee todo
drop policy if exists "user_levels_select_admin" on public.user_levels;
create policy "user_levels_select_admin" on public.user_levels
  for select using (
    exists (select 1 from public.profiles where id = auth.uid() and is_admin = true)
  );

-- --- user_achievements: admin lee todo
drop policy if exists "user_achievements_select_admin" on public.user_achievements;
create policy "user_achievements_select_admin" on public.user_achievements
  for select using (
    exists (select 1 from public.profiles where id = auth.uid() and is_admin = true)
  );

-- --- daily_activity: admin lee todo
drop policy if exists "daily_activity_select_admin" on public.daily_activity;
create policy "daily_activity_select_admin" on public.daily_activity
  for select using (
    exists (select 1 from public.profiles where id = auth.uid() and is_admin = true)
  );

-- 3) Función admin_get_players: resumen de todos los jugadores.
--    Devuelve: id, nombre, email, avatar, xp, nivel, racha, fecha de
--    alta, última sesión (last_sign_in_at), última actividad registrada,
--    nº de logros, verbos dominados y niveles completados.
--    Solo disponible para usuarios con is_admin = true.

create or replace function public.admin_get_players()
returns table (
  id uuid,
  name text,
  email text,
  avatar_url text,
  xp integer,
  current_level integer,
  streak integer,
  created_at timestamptz,
  last_sign_in_at timestamptz,
  last_activity_at timestamptz,
  achievements_count integer,
  mastered_verbs integer,
  completed_levels integer,
  total_seconds integer
)
language plpgsql
security definer set search_path = public
as $$
declare
  v_admin boolean;
begin
  -- Solo administradores pueden llamar esto.
  select exists (select 1 from public.profiles where id = auth.uid() and is_admin = true)
    into v_admin;
  if not coalesce(v_admin, false) then
    raise exception 'Acceso denegado. Se requiere perfil de administrador.';
  end if;

  return query
  select
    p.id,
    coalesce(p.name, '')::text,
    p.email::text,
    p.avatar_url::text,
    coalesce(p.xp, 0)::integer,
    coalesce(p.current_level, 1)::integer,
    coalesce(p.streak, 0)::integer,
    p.created_at,
    u.last_sign_in_at,
    (
      select max(d.activity_date::timestamp with time zone)
      from public.daily_activity d
      where d.user_id = p.id
    ) as last_activity_at,
    (
      select count(1) from public.user_achievements ua where ua.user_id = p.id
    )::integer as achievements_count,
    (
      select count(1) from public.user_progress up
      where up.user_id = p.id and up.mastered = true
    )::integer as mastered_verbs,
    (
      select count(1) from public.user_levels ul
      where ul.user_id = p.id and ul.completed = true
    )::integer as completed_levels,
    (
      select coalesce(sum(da.study_seconds), 0) from public.daily_activity da
      where da.user_id = p.id
    )::integer as total_seconds
  from public.profiles p
  left join auth.users u on u.id = p.id
  order by coalesce(p.xp, 0) desc;
end;
$$;

-- Permisos de ejecución
grant execute on function public.admin_get_players() to authenticated;

-- ============================================================
-- CÓMO MARCAR A LA PROFESORA COMO ADMIN
-- ============================================================
-- Reemplaza la dirección de correo por el correo con el que la profe
-- se registrará/inicia sesión en la app admin, y ejecuta:
--
--   update public.profiles
--      set is_admin = true
--    where email = 'admin@admin.com';
--
-- Si aún no existe su perfil, primero entra a la app admin con ese
-- correo (se crea solo), y luego ejecuta el update de arriba.
-- ============================================================