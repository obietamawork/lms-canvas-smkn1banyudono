#!/usr/bin/env bash
#
# Restores a backup made by backup.sh.
#
#   bash restore.sh backup/20261118-020000 canvas_restore_test
#       Restores the database into a separate scratch database. Production is
#       not touched. Use this to check that a backup is readable.
#
#   RESTORE_CONFIRM=yes bash restore.sh backup/20261118-020000
#       REPLACES the production database and uploaded files with the backup.
#       Everything entered since the backup is lost. Canvas is stopped during
#       the restore and started again afterwards.
set -euo pipefail

cd "$(dirname "$0")"

# Git Bash on Windows would otherwise rewrite /usr/src/... into a Windows path.
export MSYS_NO_PATHCONV=1

dir="${1:?usage: restore.sh <backup-dir> [scratch-database-name]}"
target="${2:-canvas_production}"

[ -s "$dir/database.dump" ] || { echo "no database.dump in $dir" >&2; exit 1; }

if [ "$target" != "canvas_production" ]; then
  docker compose exec -T postgres psql -U postgres -c "DROP DATABASE IF EXISTS \"$target\""
  docker compose exec -T postgres psql -U postgres -c "CREATE DATABASE \"$target\""
  docker compose exec -T postgres pg_restore -U postgres -d "$target" --no-owner < "$dir/database.dump"
  echo "restored into scratch database '$target'. Drop it when done:"
  echo "  docker compose exec postgres psql -U postgres -c 'DROP DATABASE \"$target\"'"
  exit 0
fi

if [ "${RESTORE_CONFIRM:-}" != "yes" ]; then
  echo "This replaces the PRODUCTION database. Re-run with RESTORE_CONFIRM=yes to proceed." >&2
  exit 1
fi

[ -s "$dir/files.tar.gz" ] || { echo "no files.tar.gz in $dir" >&2; exit 1; }

docker compose stop web jobs
docker compose exec -T postgres psql -U postgres -c "DROP DATABASE canvas_production WITH (FORCE)"
docker compose exec -T postgres psql -U postgres -c "CREATE DATABASE canvas_production"
docker compose exec -T postgres pg_restore -U postgres -d canvas_production --no-owner < "$dir/database.dump"

docker compose run --rm --no-deps -T -u root --entrypoint bash web \
  -c 'rm -rf /usr/src/app/tmp/files/* /usr/src/app/tmp/files/.[!.]* 2>/dev/null; tar xzf - -C /usr/src/app/tmp/files && chown -R docker:docker /usr/src/app/tmp/files' \
  < "$dir/files.tar.gz"

docker compose up -d
echo "production restored from $dir"
