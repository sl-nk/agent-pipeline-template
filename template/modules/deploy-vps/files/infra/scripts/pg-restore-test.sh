#!/usr/bin/env bash
# Restores a backup into a throwaway container and checks that it holds data. Never touches a live database.
#   infra/scripts/pg-restore-test.sh <file.dump|file.dump.age>
# Environment: AGE_IDENTITY_FILE (for *.age), EXPECT_TABLES="users orders" (tables that must have rows).
set -euo pipefail
dump="${1:-}"
[ -s "$dump" ] || { echo "usage: $0 <dump file, optionally .age>" >&2; exit 2; }
# shellcheck source=../versions.env
. "$(dirname "${BASH_SOURCE[0]}")/../versions.env"
container="restore-test-$$"
work=$(mktemp -d)
trap 'docker rm -f "$container" >/dev/null 2>&1 || true; rm -rf "$work"' EXIT
case "$dump" in
  *.age) age -d -i "${AGE_IDENTITY_FILE:?needed to decrypt}" -o "$work/plain.dump" "$dump"; dump="$work/plain.dump" ;;
esac
docker run -d --name "$container" -e POSTGRES_PASSWORD="$(openssl rand -hex 16)" "postgres:$PG_MAJOR" >/dev/null
for _ in $(seq 1 60); do
  # Over TCP: during initialisation the image answers only on the socket.
  docker exec "$container" pg_isready -q -U postgres -h 127.0.0.1 && break
  sleep 1
done
docker exec "$container" createdb -U postgres -h 127.0.0.1 -T template0 restored
docker exec -i "$container" pg_restore -U postgres -h 127.0.0.1 -d restored --no-owner --no-acl --exit-on-error <"$dump"
sql() { docker exec "$container" psql -XqAt -v ON_ERROR_STOP=1 -U postgres -h 127.0.0.1 -d restored -c "$1"; }
tables=$(sql "select count(*) from information_schema.tables where table_schema not in ('pg_catalog','information_schema')")
[ "$tables" -gt 0 ] || { echo "FAIL: the backup has no tables" >&2; exit 1; }
for t in ${EXPECT_TABLES:-}; do
  n=$(sql "select count(*) from \"$t\"")
  [ "$n" -gt 0 ] || { echo "FAIL: table $t is empty" >&2; exit 1; }
  echo "table $t: $n rows"
done
echo "PASSED: restored $tables tables from $(basename "$1")"
