#!/usr/bin/env bash
# bridge-ack.sh — POST /v1/messages/{message_id}/ack
#
# Racional:
#   ACKeamos SOLO después de procesar con éxito (send de la respuesta +
#   save del brief). Si crash antes del ACK, la reentrada vuelve a ver el
#   mensaje en el inbox — la tabla `replied` previene duplicados.
#
# Uso:
#   ./bridge-ack.sh <message_id>

set -euo pipefail

MID="${1:?message_id requerido}"
: "${BRIDGE_API_KEY:?Falta env BRIDGE_API_KEY}"
BRIDGE_URL="${BRIDGE_URL:-https://bridge.agustinynatalia.site}"

curl -sS -X POST "${BRIDGE_URL}/v1/messages/${MID}/ack" \
    -H "X-API-Key: ${BRIDGE_API_KEY}"
