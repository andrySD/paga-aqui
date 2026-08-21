#!/usr/bin/env bash
# Publish docs/appcast/appcast.xml to Supabase Storage (app-public bucket).
#
# Secrets (pick one):
#   - gitignored .env.publish (recommended) — see .env.publish.example
#   - or export SUPABASE_SERVICE_ROLE_KEY_* in the shell
#
# Never put service_role in .env.dev / .env.prod (those ship inside the APK).
#
# Usage:
#   ./scripts/publish_appcast.sh --dev
#   ./scripts/publish_appcast.sh --dev --prod
#   ./scripts/publish_appcast.sh          # needs SUPABASE_URL + SUPABASE_SERVICE_ROLE_KEY
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$ROOT/docs/appcast/appcast.xml"
ENV_FILE="$ROOT/.env.publish"
DEV_URL="https://jbewqnpqcmlzugdyckpj.supabase.co"
PROD_URL="https://ymlndmhhupyusajxqoyt.supabase.co"

if [[ -f "$ENV_FILE" ]]; then
  set -a
  # shellcheck disable=SC1090
  source "$ENV_FILE"
  set +a
fi

upload() {
  local base="$1"
  local key="$2"
  local object_url="${base%/}/storage/v1/object/app-public/appcast.xml"
  local public_url="${base%/}/storage/v1/object/public/app-public/appcast.xml"
  echo "Uploading to $object_url"
  # Delete first so CDN/public URL is less likely to keep a stale HIT without criticalUpdate.
  curl -fsS -X DELETE "$object_url" \
    -H "Authorization: Bearer $key" \
    -H "apikey: $key" >/dev/null || true
  curl -fsS -X POST "$object_url" \
    -H "Authorization: Bearer $key" \
    -H "apikey: $key" \
    -H "Content-Type: application/xml" \
    -H "Cache-Control: no-cache, max-age=0" \
    -H "x-upsert: true" \
    --data-binary @"$FILE" >/dev/null
  echo "OK: $public_url"
}

if [[ ! -f "$FILE" ]]; then
  echo "Missing $FILE" >&2
  exit 1
fi

do_dev=false
do_prod=false
if [[ $# -eq 0 ]]; then
  do_dev=true
elif [[ "$*" == *--dev* ]]; then
  do_dev=true
fi
if [[ "$*" == *--prod* ]]; then
  do_prod=true
fi
if [[ $# -eq 0 ]]; then
  if [[ -z "${SUPABASE_URL:-}" || -z "${SUPABASE_SERVICE_ROLE_KEY:-}" ]]; then
    echo "Set SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY, or use --dev/--prod." >&2
    echo "Tip: copy .env.publish.example → .env.publish and fill service_role keys." >&2
    exit 1
  fi
  upload "$SUPABASE_URL" "$SUPABASE_SERVICE_ROLE_KEY"
  exit 0
fi

if $do_dev; then
  if [[ -z "${SUPABASE_SERVICE_ROLE_KEY_DEV:-}" ]]; then
    echo "Missing SUPABASE_SERVICE_ROLE_KEY_DEV (set in .env.publish or the environment)." >&2
    exit 1
  fi
  upload "$DEV_URL" "$SUPABASE_SERVICE_ROLE_KEY_DEV"
fi
if $do_prod; then
  if [[ -z "${SUPABASE_SERVICE_ROLE_KEY_PROD:-}" ]]; then
    echo "Missing SUPABASE_SERVICE_ROLE_KEY_PROD (set in .env.publish or the environment)." >&2
    exit 1
  fi
  upload "$PROD_URL" "$SUPABASE_SERVICE_ROLE_KEY_PROD"
fi
