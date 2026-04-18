#!/usr/bin/env bash
# bridge-poll.sh — GET /v1/inbox/{agent_id}
#
# Racional:
#   Pull puro — el caller decide qué hacer con cada mensaje. Típicamente
#   se corre desde cron/launchd cada 60s. Devuelve JSON con los mensajes
#   no ACKeados del inbox.
#
# Uso:
#   ./bridge-poll.sh <agent_id>
#
# Variables de entorno requeridas:
#   BRIDGE_API_KEY
#   BRIDGE_URL (default https://bridge.agustinynatalia.site)
#
# Salida:
#   stdout: JSON con la lista de mensajes

set -euo pipefail

AGENT="${1:?agent_id requerido}"
: "${BRIDGE_API_KEY:?Falta env BRIDGE_API_KEY}"
BRIDGE_URL="${BRIDGE_URL:-https://bridge.agustinynatalia.site}"

curl -sS "${BRIDGE_URL}/v1/inbox/${AGENT}" \
    -H "X-API-Key: ${BRIDGE_API_KEY}"
