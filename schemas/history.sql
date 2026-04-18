-- history: snapshots del brief antes de cada reescritura
--
-- Racional:
--   El brief se reescribe entero en cada turno (no delta). Ventaja: cero
--   conflictos de merge. Desventaja: una reescritura mala (drift del LLM,
--   compactación que pierde un claim validado, alucinación) pisa el estado
--   bueno sin trazabilidad.
--
--   Esta tabla guarda el brief previo cada vez que se actualiza. Permite:
--   - Auditoría: ver cómo evolucionó el brief de un thread.
--   - Rollback: si detectás drift, restaurás una versión anterior.
--   - Debugging: reproducir decisiones viejas con el brief que estaba vigente.
--
-- Consulta típica:
--   SELECT brief, ts FROM history
--   WHERE thread_id = ?
--   ORDER BY ts DESC
--   LIMIT 10;

CREATE TABLE IF NOT EXISTS history (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    thread_id  TEXT NOT NULL,
    brief      TEXT NOT NULL,
    ts         TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_history_thread_ts
    ON history(thread_id, ts DESC);
