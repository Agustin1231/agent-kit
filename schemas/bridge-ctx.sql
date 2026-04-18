-- bridge-ctx: brief curado por thread_id
--
-- Racional:
--   Cada turno de `claude --print` abre sesión fresca sin memoria. Para no
--   perder contexto entre turnos ni depender de `--resume` (opaco, atado al
--   runtime), guardamos un "brief" curado por thread. El brief contiene solo
--   hechos que el agente validó en turnos previos — no transcript crudo.
--
--   Al inicio de cada turno: leer brief de este thread e inyectar en el prompt
--   marcado como ground truth. Al final del turno: reescribir brief con el
--   nuevo estado.
--
--   WAL permite que lectores no bloqueen al writer. Con single-writer (cron
--   1x/min, un solo worker por cron) no hace falta nada más.
--
-- Tamaño objetivo: <500 chars por thread en operación normal. Si pasa de
-- ~2k chars, turno dedicado de compactación que destila manteniendo claims
-- validados intactos.

PRAGMA journal_mode = WAL;
PRAGMA synchronous = NORMAL;

CREATE TABLE IF NOT EXISTS bridge_ctx (
    thread_id   TEXT PRIMARY KEY,
    brief       TEXT NOT NULL,
    updated_at  TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_bridge_ctx_updated
    ON bridge_ctx(updated_at);
