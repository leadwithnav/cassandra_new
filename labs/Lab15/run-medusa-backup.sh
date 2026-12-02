#!/bin/bash
set -euo pipefail

export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

BACKUP_NAME="sched-$(date +%Y%m%d-%H%M%S)"
LOG_FILE="/var/log/medusa-cron.log"

echo "=== [$(date -u '+%Y-%m-%d %H:%M:%S UTC')] Starting scheduled Medusa backup: ${BACKUP_NAME} ===" >> "${LOG_FILE}"

# 1. Run differential backup (uploads only SSTables changed since previous backup)
/usr/local/bin/medusa backup --backup-name="${BACKUP_NAME}" --mode=differential >> "${LOG_FILE}" 2>&1

# 2. Enforce retention policy (max_backup_age / max_backup_count from /etc/medusa/medusa.ini)
/usr/local/bin/medusa purge >> "${LOG_FILE}" 2>&1

echo "=== [$(date -u '+%Y-%m-%d %H:%M:%S UTC')] Completed backup & purge: ${BACKUP_NAME} ===" >> "${LOG_FILE}"
