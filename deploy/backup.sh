#!/usr/bin/env bash
#
# Backs up everything that cannot be rebuilt from the repository:
#   - the PostgreSQL database (users, courses, grades, themes, settings)
#   - uploaded files (the canvas_files volume)
#   - deploy/.env (the secrets without which the database cannot be fully read)
#
#   bash backup.sh                 # writes deploy/backup/<timestamp>/
#   KEEP_DAYS=30 bash backup.sh    # keep 30 days instead of the default 14
#
# Schedule it on the VPS, for example nightly at 02:00:
#   0 2 * * * cd /opt/lms/deploy && bash backup.sh >> backup/backup.log 2>&1
#
# Copy deploy/backup/ off the server as well: a backup on the same disk does
# not survive the disk.
set -euo pipefail

cd "$(dirname "$0")"

# Git Bash on Windows would otherwise rewrite /usr/src/... into a Windows path.
export MSYS_NO_PATHCONV=1

KEEP_DAYS="${KEEP_DAYS:-14}"
stamp="$(date +%Y%m%d-%H%M%S)"
dest="backup/$stamp"

mkdir -p "$dest"
umask 077

# A backup that fails half way must not be left behind looking like a good one.
ok=0
trap '[ "$ok" = 1 ] || { echo "backup FAILED; removing partial $dest" >&2; rm -rf "$dest"; }' EXIT

echo "[$stamp] database..."
docker compose exec -T postgres pg_dump -U postgres -Fc canvas_production > "$dest/database.dump"

echo "[$stamp] uploaded files..."
docker compose exec -T web tar czf - -C /usr/src/app/tmp/files . > "$dest/files.tar.gz"

cp .env "$dest/env.backup"

# An empty or truncated dump must never be mistaken for a good backup.
docker compose exec -T postgres pg_restore --list < "$dest/database.dump" > /dev/null
tar tzf "$dest/files.tar.gz" > /dev/null
[ -s "$dest/database.dump" ] && [ -s "$dest/env.backup" ]

# Drop backups older than KEEP_DAYS (only directories named like a timestamp).
find backup -mindepth 1 -maxdepth 1 -type d -name '20??????-??????' -mtime "+$KEEP_DAYS" -exec rm -rf {} +

ok=1
echo "[$stamp] done: $dest ($(du -sh "$dest" | cut -f1))"
