#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
umask 077
docker compose version
if [[ ! -f .env ]]; then
  read -rp 'Alan adı (https:// olmadan): ' domain
  [[ "$domain" =~ ^[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]] || { echo 'Geçersiz alan adı'; exit 1; }
  secret=$(openssl rand -hex 48)
  password=$(openssl rand -hex 32)
  printf 'DOMAIN=%s\nSECRET_KEY=%s\nPGPASSWORD=%s\n' "${domain,,}" "$secret" "$password" >.env
fi
docker compose config --quiet
docker compose build app
docker compose up -d --wait db
docker compose run --rm --no-deps app python manage.py migrate --noinput
if ! docker compose run --rm --no-deps app python manage.py shell -c 'from django.contrib.auth.models import User; import sys; sys.exit(0 if User.objects.filter(is_superuser=True).exists() else 1)'; then
  docker compose run --rm --no-deps app python manage.py owner
fi
docker compose up -d
docker compose ps
echo "https://$(sed -n 's/^DOMAIN=//p' .env)"
