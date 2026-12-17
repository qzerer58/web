#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
umask 077
mkdir -p backups
dest="backups/ipc-$(date -u +%Y%m%dT%H%M%SZ).dump"
trap 'rm -f "$dest.part"' EXIT
docker compose exec -T db pg_dump -U ipc -d ipc -Fc > "$dest.part"
docker compose exec -T db pg_restore -l < "$dest.part" >/dev/null
mv "$dest.part" "$dest"
echo "$dest"
