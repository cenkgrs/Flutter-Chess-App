#!/usr/bin/env bash
# Double-click to open the analytics dashboard, always at the same address so
# the browser keeps you signed in. Close the Terminal window to stop it.
cd "$(dirname "$0")/admin_dashboard" || exit 1
address=http://127.0.0.1:5180

if curl -fs "$address" | grep -q "ROK Analitik"; then
  [ "${BROWSER:-}" = none ] || open "$address"
  echo "Panel zaten açık: $address"
  exit 0
fi

[ -f .env ] || { echo "admin_dashboard/.env yok; admin_dashboard/README.md'ye bak."; exit 1; }
[ -d node_modules ] || npm ci || exit 1
exec npm run dev -- --port 5180 --strictPort
