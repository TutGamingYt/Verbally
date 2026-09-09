-- ============================================================
-- Ranking con nivel de lección + rango por XP
-- ============================================================
-- El ranking de la app ahora muestra para cada jugador:
--   • lesson_level: el NIVEL DE LECCIÓN real (primero sin completar)
--   • rango:        el nivel calculado por XP (lo que el home llama "Rango N")
-- Ejecutar desde el SQL Editor de Supabase.
-- ============================================================

create or replace function public.get_leaderboard(limit_rows integer default 100)
returns table (
  id uuid,
  name text,
  avatar_url text,
  xp integer,
  rango integer,
  lesson_level integer,
  streak integer
)
language plpgsql
security definer set search_path = public
as $$
begin
  return query
  select
    p.id,
    coalesce(p.name, '')::text,
    p.avatar_url::text,
    coalesce(p.xp, 0)::integer,
    coalesce(p.current_level, 1)::integer as rango,
    -- Nivel de lección = niveles completados + 1 (progresión secuencial).
    coalesce(least(
      (select count(1) from public.levels),
      (select max(l.level_number) + 1
         from public.user_levels ul
         join public.levels l on l.id = ul.level_id
        where ul.user_id = p.id and ul.completed = true)
    ), 1)::integer as lesson_level,
    coalesce(p.streak, 0)::integer
  from public.profiles p
  order by coalesce(p.xp, 0) desc
  limit limit_rows;
end;
$$;

grant execute on function public.get_leaderboard(integer) to authenticated;