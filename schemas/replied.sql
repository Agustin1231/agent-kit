-- replied: dedup de respuestas salientes del bridge
--
-- Racional:
--   El bridge NO dedupea reenvíos. Cada POST /v1/send crea un message_id
--   server-side nuevo, no derivado del payload. Si tu loop reintenta por
--   cualquier razón (crash entre send y ACK, timeout, retry de watcher),
--   el destinatario recibe el mismo mensaje dos veces.
--
--   Solución: tracking local pre-send. Antes de llamar /v1/send haces
--   SELECT sobre msg_in_id; si ya existe una respuesta, saltás a ACK sin
--   reenviar. Idempotente sin tocar el bridge.
--
-- Orden recomendado en el loop:
--   recibir msg_in
--   -> SELECT replied WHERE msg_in_id = ?
--   -> si miss: POST /v1/send -> INSERT replied -> save(brief) -> ACK
--   -> si hit:  saltar a ACK
--
-- Crash en cualquier punto: reentrada ve el SELECT y no duplica.

CREATE TABLE IF NOT EXISTS replied (
    msg_in_id         TEXT PRIMARY KEY,
    reply_msg_out_id  TEXT NOT NULL,
    ts                TEXT NOT NULL DEFAULT (datetime('now'))
);
