#!/usr/bin/env bash
#
# Runs a script from deploy/seed/ inside the Canvas environment:
#
#   bash seed.sh identity apply     # change settings (safe to re-run)
#   bash seed.sh identity verify    # check them; exit code 1 when wrong
#
# `apply` and `verify` live in seed/<name>.rb and seed/<name>_verify.rb.
set -euo pipefail

cd "$(dirname "$0")"

# Git Bash on Windows would otherwise rewrite /seed/... into a Windows path.
export MSYS_NO_PATHCONV=1

name="${1:?usage: seed.sh <name> apply|verify}"
action="${2:?usage: seed.sh <name> apply|verify}"

case "$action" in
  apply) file="/seed/${name}.rb" ;;
  verify) file="/seed/${name}_verify.rb" ;;
  *) echo "usage: seed.sh <name> apply|verify" >&2; exit 2 ;;
esac

# School data for a script, data/<name>.csv (e.g. data/akun.csv), reaches it
# on stdin. The host reads the file, so it can stay private to its owner
# (mode 600) and is never mounted into the long-running containers.
input=/dev/null
[ -f "data/${name}.csv" ] && input="data/${name}.csv"

docker compose run --rm --no-deps -T web bundle exec rails runner "$file" < "$input" 2>&1 |
  grep -vE '^ (Volume|Container) |warning: key|DEPRECATION WARNING'
exit "${PIPESTATUS[0]}"
