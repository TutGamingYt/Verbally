-- ============================================================
-- Ver todos los usuarios en el Top (ranking por XP)
-- Permite que los usuarios autenticados lean los perfiles de
-- todos para mostrar el ranking, manteniendo los demás datos
-- privados (cada uno solo puede editar su propio perfil).
-- ============================================================

drop policy if exists "profiles_select_all" on public.profiles;

create policy "profiles_select_all" on public.profiles
  for select using (auth.role() = 'authenticated');