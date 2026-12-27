#!/usr/bin/env bash
set -euo pipefail

if [[ "$(id -u)" -ne 0 ]]; then
    echo "[ERROR] Run as root: sudo bash scripts/bash/backup-git-staging.sh [--install-cron]" >&2
    exit 1
fi

BACKUP_ROOT="/srv/pixelsteppe/backups"
LOG_FILE="/var/log/pixelsteppe-backup.log"
INSTALL_BIN="/usr/local/bin/pixelsteppe-backup.sh"
CRON_FILE="/etc/cron.d/pixelsteppe-backup"
RETENTION_DAYS=7

mkdir -p "$BACKUP_ROOT" "$(dirname "$LOG_FILE")" /var/www/staging/tmp
chmod 750 "$BACKUP_ROOT"
touch "$LOG_FILE"

log_entry() {
    local ts
    ts=$(date +"%Y-%m-%d %H:%M:%S")
    echo "[$ts] [CRON-BACKUP] $1" | tee -a "$LOG_FILE"
}

if [[ "${1:-}" == "--install-cron" ]]; then
    cp -f "$0" "$INSTALL_BIN"
    chmod 755 "$INSTALL_BIN"
    cat << EOF > "$CRON_FILE"
SHELL=/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
0 2 * * * root $INSTALL_BIN >/dev/null 2>&1
EOF
    chmod 644 "$CRON_FILE"
    systemctl enable --now cron >/dev/null 2>&1 || true
    log_entry "[OK] Installed daily cron job at $CRON_FILE (02:00)."
fi

TARGETS=()
for item in /var/lib/gitea /etc/gitea /var/www/staging /etc/nginx /srv/pixelsteppe/shared; do
    if [[ -e "$item" ]]; then
        TARGETS+=("$item")
    fi
done

if [[ ${#TARGETS[@]} -eq 0 ]]; then
    mkdir -p /srv/pixelsteppe/shared
    TARGETS=("/srv/pixelsteppe/shared")
fi

STAMP=$(date +"%Y%m%d-%H%M%S")
ARCHIVE_PATH="$BACKUP_ROOT/pixelsteppe-backup-$STAMP.tar.gz"

tar -czf "$ARCHIVE_PATH" "${TARGETS[@]}" 2>/dev/null || tar -czf "$ARCHIVE_PATH" "${TARGETS[0]}"
ARCHIVE_SIZE=$(du -h "$ARCHIVE_PATH" | cut -f1)
log_entry "[OK] Created archive $ARCHIVE_PATH (size: $ARCHIVE_SIZE)."

CLEANED_TMP=$(find /var/www/staging/tmp -type f -mtime +3 -print -delete 2>/dev/null | wc -l || echo "0")
CLEANED_OLD=$(find "$BACKUP_ROOT" -name "pixelsteppe-backup-*.tar.gz" -type f -mtime +$RETENTION_DAYS -print -delete 2>/dev/null | wc -l || echo "0")
log_entry "[DONE] Cleanup complete (staging_tmp_removed=$CLEANED_TMP, expired_backups_removed=$CLEANED_OLD)."
exit 0
