#!/usr/bin/env bash
# Prepares a Debian/Ubuntu server. Run as root from your machine; safe to run again:
#   tar -C infra -cf - scripts systemd | ssh __PROJECT_SLUG__-staging 'rm -rf /tmp/ops && mkdir /tmp/ops && tar -C /tmp/ops -xf - && bash /tmp/ops/scripts/server-setup.sh'
# Then add the deploy user's public key and the age public key, as printed at the end.
set -euo pipefail
[ "$(id -u)" = 0 ] || { echo "run as root" >&2; exit 1; }
src="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
slug="__PROJECT_SLUG__"
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
command -v docker >/dev/null || apt-get install -y -qq docker.io >/dev/null
apt-get install -y -qq age curl >/dev/null
id deploy >/dev/null 2>&1 || useradd --create-home --shell /bin/bash deploy
usermod -aG docker deploy
install -d -m 0700 -o deploy -g deploy /home/deploy/.ssh "/var/backups/$slug"
install -d -m 0755 "/opt/$slug/ops" "/etc/$slug"
install -m 0755 "$src/scripts/pg-backup.sh" "/opt/$slug/ops/pg-backup.sh"
if [ ! -f "/etc/$slug/backup.env" ]; then
  printf 'BACKUP_DIR=/var/backups/%s\nAGE_RECIPIENTS_FILE=/etc/%s/age-recipients.txt\n' "$slug" "$slug" >"/etc/$slug/backup.env"
  chown root:deploy "/etc/$slug/backup.env"; chmod 0640 "/etc/$slug/backup.env"
fi
install -m 0644 "$src/systemd/backup.service" "/etc/systemd/system/$slug-backup.service"
install -m 0644 "$src/systemd/backup.timer" "/etc/systemd/system/$slug-backup.timer"
systemctl daemon-reload
systemctl enable --now "$slug-backup.timer"
echo "Ready. Still needed:"
[ -s /home/deploy/.ssh/authorized_keys ] || echo "  - /home/deploy/.ssh/authorized_keys: public key of the deploy user"
[ -s "/etc/$slug/age-recipients.txt" ] || echo "  - /etc/$slug/age-recipients.txt: age public key (age-keygen on your machine)"
