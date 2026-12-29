
#!/bin/bash

# ==================================================
# Project : Oracle RMAN Backup and Recovery
# Author  : Purva Inamdar
# Version : Oracle Database 19c
# Purpose : Automated RMAN Full Database Backup
# Environment : Non-production lab
# ==================================================

set -euo pipefail
umask 077

# Oracle environment variables
# Update these values according to your environment

export ORACLE_SID=ORCL
export ORACLE_HOME=/u01/app/oracle/product/19.0.0/dbhome_1
export PATH="${ORACLE_HOME}/bin:${PATH}"

# Define script and log directories

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="${HOME}/rman_logs"
BACKUP_SCRIPT="${SCRIPT_DIR}/02_full_backup.rman"
DATE=$(date '+%Y%m%d_%H%M%S')
LOG_FILE="${LOG_DIR}/rman_backup_${DATE}_$$.log"

# Create log directory

mkdir -p "${LOG_DIR}"

# Verify RMAN executable

if [ ! -x "${ORACLE_HOME}/bin/rman" ]; then
    echo "ERROR: RMAN executable not found."
    exit 1
fi

# Verify backup script exists

if [ ! -r "${BACKUP_SCRIPT}" ]; then
    echo "ERROR: RMAN backup script not found."
    exit 1
fi

# Prevent overlapping execution on the same host

exec 9>"${LOG_DIR}/rman_${ORACLE_SID}.lock"

if ! flock -n 9; then
    echo "ERROR: Another backup job is running."
    exit 1
fi

# Start RMAN backup

echo "RMAN Backup Started: $(date)" | tee "${LOG_FILE}"

if "${ORACLE_HOME}/bin/rman" target / \
    cmdfile="${BACKUP_SCRIPT}" \
    log="${LOG_FILE}" append; then

    echo "RMAN Backup Completed: $(date)" \
        | tee -a "${LOG_FILE}"

    exit 0

else

    STATUS=$?

    echo "RMAN Backup Failed: $(date)" \
        | tee -a "${LOG_FILE}"

    echo "Exit Status: ${STATUS}" \
        | tee -a "${LOG_FILE}"

    exit "${STATUS}"

fi
