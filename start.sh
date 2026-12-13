#!/usr/bin/env bash
# Start the Poyga race game for local / Cursor preview.
set -euo pipefail
cd "$(dirname "$0")"

PORT="${PORT:-8080}"
HOST="${HOST:-0.0.0.0}"

if ! command -v php >/dev/null 2>&1; then
  echo "ERROR: php not found. Install PHP (php-cli + php-sqlite3)." >&2
  exit 1
fi

# Free the port if a stale php -S is left behind.
if command -v lsof >/dev/null 2>&1; then
  PIDS=$(lsof -tiTCP:"$PORT" -sTCP:LISTEN 2>/dev/null || true)
  if [ -n "${PIDS:-}" ]; then
    echo "Port $PORT busy (pids: $PIDS) — stopping old process..."
    kill $PIDS 2>/dev/null || true
    sleep 0.5
  fi
fi

echo ""
echo "  Poyga server:  http://localhost:${PORT}/"
echo "  Cursor:        Ports panel → Open in Browser  OR"
echo "                 Cmd/Ctrl+Shift+P → Simple Browser: Show"
echo "  Stop:          Ctrl+C"
echo ""

exec php -S "${HOST}:${PORT}" -t .
