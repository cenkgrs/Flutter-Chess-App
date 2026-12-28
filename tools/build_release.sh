#!/usr/bin/env bash
# The App Store build, with the checks a person forgets.
#
# 1.1 went out assembled by hand and opened on nobody's phone because a define
# was missing. This script is the whole command, so there is nothing to retype.
set -euo pipefail

cd "$(dirname "$0")/.."

env_file=supabase.env.json
[ -f "$env_file" ] || { echo "$env_file yok — SUPABASE_SETUP.md'ye bak." >&2; exit 1; }

if [ -n "$(git status --porcelain)" ]; then
  echo "Çalışma dizini temiz değil; önce commit et." >&2
  exit 1
fi

# A release always asks for live ads. Without its own ad unit the button that
# promises one more analysis would never have an ad behind it.
if ! grep -Eq "rewardedUnit = 'ca-app-pub-[0-9]+/[0-9]+'" lib/ads/ad_units.dart; then
  echo "Ödüllü reklam birimi eksik: lib/ads/ad_units.dart içine yaz." >&2
  exit 1
fi

echo "Sürüm: $(grep '^version:' pubspec.yaml)"
echo "Revizyon: $(git rev-parse HEAD)"

exec flutter build ipa --release --dart-define-from-file="$env_file" "$@"
