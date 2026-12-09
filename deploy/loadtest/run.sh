#!/usr/bin/env bash
#
# Load test with 40 synthetic students.
#
#   bash loadtest/run.sh            # create users, run, remove users
#   HOLD=5m bash loadtest/run.sh    # hold 40 users for 5 minutes
#
# Never point this at a server holding real student data: it creates and
# deletes accounts named uji01..uji40.
set -euo pipefail

cd "$(dirname "$0")/.."
export MSYS_NO_PATHCONV=1

cleanup() { bash seed.sh loadtest_cleanup apply || true; }
trap cleanup EXIT

course_id="$(bash seed.sh loadtest apply | sed -n 's/.*course_id=\([0-9]*\).*/\1/p' | tail -1)"
[ -n "$course_id" ] || { echo "could not create the test course" >&2; exit 1; }

domain="$(docker compose exec -T web printenv CANVAS_DOMAIN | tr -d '\r')"
network="$(docker inspect "$(docker compose ps -q web)" --format '{{range $k, $v := .NetworkSettings.Networks}}{{$k}}{{end}}')"

docker run --rm --network "$network" \
  -v "$PWD/loadtest:/scripts:ro" \
  -e COURSE_ID="$course_id" -e CANVAS_DOMAIN="$domain" -e HOLD="${HOLD:-2m}" \
  grafana/k6:0.54.0 run /scripts/canvas.js
