-- ============================================================
-- MIGRACIÓN: pasar de 10 niveles acumulativos (20 verbos/nivel)
-- a 67 niveles de 3 verbos NUEVOS cada uno (ACUMULATIVO: cada
-- nivel repasa los anteriores y añade sus 3 verbos nuevos).
--
-- Ejecutar UNA sola vez desde el SQL Editor de Supabase
-- sobre una BD que ya tenga sembrados los 200 verbos.
-- ============================================================

-- 1) Crear los niveles que faltan (11..67). Los niveles 1..10 ya
--    existen y conservan su id/progreso de los usuarios.
insert into public.levels (level_number, name, description)
select
  g.n,
  'Nivel ' || g.n,
  'Aprende 3 verbos nuevos y repasa los anteriores.'
from generate_series(11, 67) as g(n)
on conflict (level_number) do nothing;

-- 2) Reasignar la dificultad de cada verbo: en el orden actual de la
--    tabla (que es el orden de inserción del seed original) se agrupan
--    de 3 en 3. difficulty pasa de 1..10 a 1..67 y representa el nivel
--    en el que se introduce el verbo.
with ranked as (
  select
    id,
    (row_number() over (
       order by difficulty, created_at, base_form
     ) - 1) / 3 + 1 as new_difficulty
  from public.verbs
)
update public.verbs v
set difficulty = r.new_difficulty
from ranked r
where v.id = r.id;

-- 3) Reconstruir la relación nivel-verbo (ACUMULATIVO): el nivel N
--    incluye todos los verbos con difficulty <= N (repaso de los
--    anteriores + sus 3 verbos nuevos).
delete from public.level_verbs;
insert into public.level_verbs (level_id, verb_id)
select l.id, v.id
from public.levels l
join public.verbs v on v.difficulty <= l.level_number;