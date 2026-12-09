#!/usr/bin/env bash
#
# First-time setup: creates the database schema and the admin account.
# Run once, after `docker compose up -d postgres redis`:
#
#   cd deploy
#   CANVAS_LMS_ADMIN_EMAIL=you@example.sch.id \
#   CANVAS_LMS_ADMIN_PASSWORD='a long passphrase' \
#   bash setup.sh
#
# Safe to re-run only on an empty database; it will not wipe an existing one.
set -euo pipefail

cd "$(dirname "$0")"

: "${CANVAS_LMS_ADMIN_EMAIL:?set CANVAS_LMS_ADMIN_EMAIL}"
: "${CANVAS_LMS_ADMIN_PASSWORD:?set CANVAS_LMS_ADMIN_PASSWORD}"
export CANVAS_LMS_ACCOUNT_NAME="${CANVAS_LMS_ACCOUNT_NAME:-SMK Negeri 1 Banyudono}"

docker compose up -d postgres redis
docker compose up -d --wait postgres redis

docker compose run --rm --no-deps \
  -e CANVAS_LMS_ADMIN_EMAIL -e CANVAS_LMS_ADMIN_PASSWORD \
  -e CANVAS_LMS_ACCOUNT_NAME \
  -e CANVAS_LMS_STATS_COLLECTION=opt_out \
  web bundle exec rake db:initial_setup

docker compose up -d
echo "Canvas is starting. First boot takes a few minutes: docker compose logs -f web"
