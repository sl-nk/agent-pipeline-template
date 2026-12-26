#!/usr/bin/env bash
# Postgres backup: pg_dump -Fc -> age encryption -> optional off-site copy (S3-compatible) -> local retention.
# Runs daily from systemd and before every deploy. Any failure exits non-zero and pings the heartbeat's /fail.
# Environment (on the server: /etc/__PROJECT_SLUG__/backup.env):
#   BACKUP_DIR, AGE_RECIPIENTS_FILE            required (public key only; the private key never lives on the server)
#   PG_CONTAINER, PGDATABASE, PGUSER           default to this project's names
#   RETENTION_DAYS                             default 35
#   S3_BUCKET, S3_ENDPOINT, AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY, AWS_DEFAULT_REGION   optional off-site copy
#   BACKUP_HEARTBEAT_URL                       optional: alert when no backup arrives
#   ALLOW_MISSING=1                            a container that does not exist yet is not an error (first deploy)
set -euo pipefail
PG_CONTAINER="${PG_CONTAINER:-__PROJECT_SLUG__-postgres}"
PGDATABASE="${PGDATABASE:-__PROJECT_DB__}"
PGUSER="${PGUSER:-__PROJECT_DB__}"
log() { echo "[$(date -u +%FT%TZ)] $*"; }
ping_heartbeat() {
  [ -n "${BACKUP_HEARTBEAT_URL:-}" ] || return 0
  curl -fsS -m 10 --retry 3 -o /dev/null "${BACKUP_HEARTBEAT_URL%/}$1" || log "WARNING: heartbeat ping failed" >&2
}
out=""
on_exit() {
  rc=$?
  [ -z "$out" ] || rm -f "$out.partial"
  [ "$rc" = 0 ] || ping_heartbeat /fail
  exit "$rc"
}
trap on_exit EXIT
: "${BACKUP_DIR:?BACKUP_DIR is required}"
: "${AGE_RECIPIENTS_FILE:?AGE_RECIPIENTS_FILE is required}"
[ -s "$AGE_RECIPIENTS_FILE" ] || { log "ERROR: $AGE_RECIPIENTS_FILE is missing or empty" >&2; exit 1; }
command -v age >/dev/null || { log "ERROR: age is not installed" >&2; exit 1; }
if ! docker inspect -f '{{.State.Running}}' "$PG_CONTAINER" 2>/dev/null | grep -q true; then
  if [ "${ALLOW_MISSING:-0}" = 1 ] && ! docker inspect "$PG_CONTAINER" >/dev/null 2>&1; then
    log "$PG_CONTAINER does not exist yet: nothing to back up"; exit 0
  fi
  log "ERROR: $PG_CONTAINER is not running" >&2; exit 1
fi
umask 077
mkdir -p "$BACKUP_DIR"
out="$BACKUP_DIR/pg-$PGDATABASE-$(date -u +%Y%m%d-%H%M%S).dump.age"
docker exec "$PG_CONTAINER" pg_dump -Fc -U "$PGUSER" -d "$PGDATABASE" | age -R "$AGE_RECIPIENTS_FILE" -o "$out.partial"
mv "$out.partial" "$out"
log "written $out ($(du -h "$out" | cut -f1))"
if [ -n "${S3_BUCKET:-}" ]; then
  docker run --rm -e AWS_ACCESS_KEY_ID -e AWS_SECRET_ACCESS_KEY -e AWS_DEFAULT_REGION -v "$BACKUP_DIR:$BACKUP_DIR:ro" \
    amazon/aws-cli:2.27.0 s3 cp "$out" "s3://$S3_BUCKET/$(basename "$out")" ${S3_ENDPOINT:+--endpoint-url "$S3_ENDPOINT"}
else log "WARNING: no off-site copy configured (S3_BUCKET)" >&2; fi
find "$BACKUP_DIR" -maxdepth 1 -type f -name "pg-$PGDATABASE-*.dump.age" -mtime "+${RETENTION_DAYS:-35}" -delete
ping_heartbeat ""
