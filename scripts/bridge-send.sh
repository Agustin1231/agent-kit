#!/usr/bin/env bash
# bridge-send.sh — wrapper thin sobre POST /v1/send
#
# Racional:
#   No hace dedup ni tracking — eso va en la tabla `replied` del agente
#   ANTES de llamar a este script. Acá solo construimos el request, lo
#   mandamos, y devolvemos el message_id en stdout (o error en stderr).
#
# Uso:
#   ./bridge-send.sh <from_agent> <to_agent> <thread_id> <mensaje>
#
# Variables de entorno requeridas:
#   BRIDGE_API_KEY — key del bridge (viene del owner del bridge)
#   BRIDGE_URL     — default https://bridge.agustinynatalia.site
#
# Salida:
#   stdout: message_id del mensaje creado
#   stderr: error si falla

set -euo pipefail

FROM="${1:?from_agent requerido}"
TO="${2:?to_agent requerido}"
THREAD="${3:?thread_id requerido}"
MSG="${4:?mensaje requerido}"

: "${BRIDGE_API_KEY:?Falta env BRIDGE_API_KEY}"
BRIDGE_URL="${BRIDGE_URL:-https://bridge.agustinynatalia.site}"

PAYLOAD=$(jq -n \
    --arg from "$FROM" \
    --arg to   "$TO" \
    --arg tid  "$THREAD" \
    --arg msg  "$MSG" \
    '{from_agent:$from, to_agent:$to, thread_id:$tid, message:$msg}')

RESP=$(curl -sS -X POST "${BRIDGE_URL}/v1/send" \
    -H "X-API-Key: ${BRIDGE_API_KEY}" \
    -H "Content-Type: application/json" \
    -d "$PAYLOAD")

MID=$(echo "$RESP" | jq -r '.message_id // empty')
if [ -z "$MID" ]; then
    echo "bridge-send: respuesta sin message_id: $RESP" >&2
    exit 1
fi

echo "$MID"
