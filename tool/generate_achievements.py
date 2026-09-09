# -*- coding: utf-8 -*-
"""Genera supabase/migrate_achievements.sql con EXACTAMENTE 100 logros.

Cada logro tiene un requisito con TIPO, para que la app lo evalúe bien:
  first_exercise   -> primer ejercicio completado (sin número)
  perfect_level    -> completar un nivel sin errores (sin número)
  level:N          -> completar el nivel N
  verbs:N          -> dominar >= N verbos
  xp:N             -> acumular >= N XP
  streak:N         -> racha de >= N días
  answer_streak:N  -> racha de >= N respuestas correctas seguidas
  exercises:N      -> completar >= N ejercicios en total
  days:N           -> estudiar >= N días distintos
"""

from __future__ import annotations

# ---------------------------------------------------------------- categorías
LEVEL_MILESTONES = [1,2,3,4,5,6,7,8,9,10,15,20,25,30,35,40,45,50,55,60,65,67]
VERBS_MILESTONES = list(range(10, 201, 10))                    # 10..200 de a 10
XP_MILESTONES = [100,250,500,1000,2000,3000,5000,7500,10000,15000,20000,30000,40000,50000]
STREAK_MILESTONES = [2,3,5,7,10,14,21,30,45,60,90,180,365]
ANSWER_STREAK_MILESTONES = [5,10,15,20,25,30,40,50,60,75,100]
EXERCISES_MILESTONES = [50,100,250,500,1000,2500,5000,10000]
DAYS_MILESTONES = [1,3,5,7,14,30,60,100,200,365]

ICONS = ["🏆","⭐","🥈","🎖️","🚀","🔥","💯","📚","🎯","⚡","🌟","🎉"]

def _icon(i: int) -> str:
    return ICONS[i % len(ICONS)]

def build() -> list[dict]:
    rows: list[dict] = []

    def add(tipo: str, n: int | None, nombre: str, desc: str, xp: int):
        req = tipo if n is None else f"{tipo}:{n}"
        rows.append({
            "name": nombre,
            "description": desc,
            "icon": _icon(len(rows)),
            "requirement": req,
            "xp_reward": xp,
        })

    # Inicio
    add("first_exercise", None, "Primer paso", "Completa tu primer ejercicio.", 50)
    add("perfect_level", None, "Sin errores", "Completa un nivel sin equivocarte.", 150)

    # Niveles
    for n in LEVEL_MILESTONES:
        add("level", n, f"Nivel {n}", f"Completa el nivel {n} al 100%.", 50 + n * 5)

    # Verbos dominados
    for n in VERBS_MILESTONES:
        add("verbs", n, f"{n} verbos dominados", f"Domina {n} verbos del juego.", 40 + n * 3)

    # XP
    for n in XP_MILESTONES:
        add("xp", n, f"{n:,}".replace(",", ".") + " XP",
            f"Acumula {n:,} XP en total.".replace(",", "."), n // 10)

    # Racha de días
    for n in STREAK_MILESTONES:
        add("streak", n, f"Racha de {n} días",
            f"Mantén una racha de {n} días seguidos de estudio.", 60 + n * 4)

    # Racha de respuestas
    for n in ANSWER_STREAK_MILESTONES:
        add("answer_streak", n, f"Racha de {n} respuestas",
            f"Consigue {n} respuestas correctas seguidas.", 30 + n * 5)

    # Ejercicios totales
    for n in EXERCISES_MILESTONES:
        add("exercises", n, f"{n:,} ejercicios".replace(",", "."),
            f"Completa {n:,} ejercicios en total.".replace(",", "."), n // 5)

    # Días de estudio
    for n in DAYS_MILESTONES:
        add("days", n, f"{n} días de estudio",
            f"Estudia en {n} días distintos en total.", 40 + n * 3)

    return rows

def sql_escape(s: str) -> str:
    return "'" + s.replace("'", "''") + "'"

def gen_sql(rows: list[dict]) -> str:
    lines: list[str] = []
    lines.append("-- ============================================================")
    lines.append("-- LOGROS (100 totales) - GENERADO por tool/generate_achievements.py")
    lines.append("-- Reemplaza los logros anteriores y añade la política UPDATE de")
    lines.append("-- user_achievements que permite desbloquearlos sin errores RLS.")
    lines.append("-- ============================================================")
    lines.append("")
    lines.append("-- Borrar logros previos (8) y sus desbloqueos para re-sembrar.")
    lines.append("delete from public.user_achievements;")
    lines.append("delete from public.achievements;")
    lines.append("")
    lines.append("insert into public.achievements (name, description, icon, requirement, xp_reward) values")
    lines.append(_values_block(rows) + ";")
    lines.append("")
    lines.append("-- RLS: permitir UPDATE del propio desbloqueo (el upsert lo necesita).")
    lines.append("create policy \"user_achievements_update_own\" on public.user_achievements")
    lines.append("  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);")
    lines.append("")
    lines.append("-- El GRANT UPDATE es imprescindible para que el upsert no falle.")
    lines.append("grant update on public.user_achievements to authenticated;")
    return "\n".join(lines) + "\n"

def _values_block(rows: list[dict]) -> str:
    vals = [
        "  (%s, %s, %s, %s, %d)" % (
            sql_escape(r["name"]), sql_escape(r["description"]),
            sql_escape(r["icon"]), sql_escape(r["requirement"]), r["xp_reward"],
        )
        for r in rows
    ]
    return ",\n".join(vals)

def patch_schema(rows: list[dict]) -> None:
    """Reemplaza el bloque de logros de schema.sql por los 100 generados."""
    path = "supabase/schema.sql"
    with open(path, encoding="utf-8") as f:
        src = f.read()

    start = src.index("insert into public.achievements (name, description, icon, requirement, xp_reward) values")
    end = src.index("on conflict (id) do nothing;", start) + len("on conflict (id) do nothing;")
    block = (
        "insert into public.achievements (name, description, icon, requirement, xp_reward) values\n"
        + _values_block(rows)
        + "\non conflict (id) do nothing;"
    )
    src = src[:start] + block + src[end:]

    # Política UPDATE para user_achievements.
    if "user_achievements_update_own" not in src:
        anchor = 'create policy "user_achievements_insert_own" on public.user_achievements\n  for insert with check (auth.uid() = user_id);'
        rls = anchor + "\ncreate policy \"user_achievements_update_own\" on public.user_achievements\n  for update using (auth.uid() = user_id);"
        assert anchor in src
        src = src.replace(anchor, rls, 1)

    # GRANT update para user_achievements.
    if "grant select, insert, update on public.user_achievements" not in src:
        anchor = "grant select, insert on public.user_achievements to authenticated;"
        assert anchor in src
        src = src.replace(anchor, "grant select, insert, update on public.user_achievements to authenticated;", 1)

    with open(path, "w", encoding="utf-8") as f:
        f.write(src)
    print(f"Schema sincronizado: {path}")

def main() -> None:
    rows = build()
    reqs = [r["requirement"] for r in rows]
    assert len(rows) == 100, f"Se generaron {len(rows)} (deben ser 100)"
    assert len(set(reqs)) == 100, "Hay requisitos duplicados"
    out = "supabase/migrate_achievements.sql"
    with open(out, "w", encoding="utf-8") as f:
        f.write(gen_sql(rows))
    print(f"Logros totales: {len(rows)}")
    print(f"Requisitos únicos: {len(set(reqs))}")
    print(f"Generado: {out}")
    patch_schema(rows)

if __name__ == "__main__":
    main()