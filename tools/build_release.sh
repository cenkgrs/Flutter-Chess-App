#!/usr/bin/env bash
# The App Store build, with the two defines it cannot start without.
#
# 1.1 went out assembled by hand and opened on nobody's phone: the IPA was
# built without ROK_SOURCE_REVISION, so verifyReleaseSourceIsPinned() threw
# before runApp. HANDOFF.md held the right command; a person typed a shorter
# one. This script is that command, so there is nothing left to retype.
set -euo pipefail

cd "$(dirname "$0")/.."

env_file=supabase.env.json
[ -f "$env_file" ] || { echo "$env_file yok — SUPABASE_SETUP.md'ye bak." >&2; exit 1; }

# The pinned revision must be public: a reader of the licence notice follows it
# to the source of this exact binary. A local commit would lead to a 404.
revision=$(git rev-parse HEAD)
if [ -n "$(git status --porcelain)" ]; then
  echo "Çalışma dizini temiz değil; önce commit et." >&2
  exit 1
fi
if ! git branch -r --contains "$revision" 2>/dev/null | grep -q .; then
  echo "HEAD ($revision) push edilmemiş. Kaynak bağlantısı 404 verir." >&2
  exit 1
fi

echo "Sürüm: $(grep '^version:' pubspec.yaml)"
echo "Revizyon: $revision"

exec flutter build ipa --release \
  --dart-define-from-file="$env_file" \
  --dart-define=ROK_SOURCE_REVISION="$revision" \
  "$@"
