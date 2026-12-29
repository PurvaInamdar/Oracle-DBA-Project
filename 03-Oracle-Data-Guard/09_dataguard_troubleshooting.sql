
-- ==================================================
-- Project : Oracle Data Guard
-- Author  : Purva Inamdar
-- Version : Oracle Database 19c
-- Purpose : Data Guard Troubleshooting and Diagnostics
-- ==================================================

SET LINESIZE 250
SET PAGESIZE 100

-- 1. Check database role and configuration

SELECT
    name,
    db_unique_name,
    database_role,
    open_mode,
    protection_mode,
    protection_level,
    switchover_status,
    force_logging,
    flashback_on
FROM v$database;

-- 2. Identify archive destination errors
-- Execute on primary

SELECT
    inst_id,
    dest_id,
    status,
    destination,
    db_unique_name,
    error
FROM gv$archive_dest
WHERE destination IS NOT NULL
    AND (error IS NOT NULL OR status = 'ERROR')
ORDER BY inst_id, dest_id;

-- 3. Check archive destination synchronization
-- Execute on primary

SELECT
    dest_id,
    status,
    database_mode,
    recovery_mode,
    protection_mode,
    synchronization_status,
    gap_status,
    error
FROM v$archive_dest_status
WHERE status <> 'INACTIVE'
ORDER BY dest_id;

-- 4. Identify archive log gaps
-- Execute on standby

SELECT
    thread#,
    low_sequence#,
    high_sequence#
FROM v$archive_gap;

-- 5. Check Data Guard background processes
-- Execute on standby

SELECT
    name,
    role,
    action,
    thread#,
    sequence#
FROM v$dataguard_process;

-- 6. Check transport and apply lag
-- Execute on standby

SELECT
    name,
    value,
    unit,
    time_computed,
    datum_time
FROM v$dataguard_stats
WHERE name IN (
    'transport lag',
    'apply lag',
    'apply finish time'
);

-- 7. Review recent Data Guard errors

SELECT
    timestamp,
    severity,
    facility,
    message
FROM v$dataguard_status
WHERE timestamp >= SYSDATE - 1
    AND severity IN ('Warning', 'Error', 'Fatal')
ORDER BY timestamp DESC;

-- 8. Check standby redo log configuration

SELECT
    thread#,
    COUNT(*) AS online_log_groups,
    ROUND(MAX(bytes) / 1024 / 1024, 2)
        AS max_online_log_mb
FROM v$log
GROUP BY thread#
ORDER BY thread#;

SELECT
    thread#,
    COUNT(*) AS standby_log_groups,
    ROUND(MIN(bytes) / 1024 / 1024, 2)
        AS min_standby_log_mb
FROM v$standby_log
GROUP BY thread#
ORDER BY thread#;

-- 9. Check Fast Recovery Area utilization

SELECT
    name,
    ROUND(space_limit / POWER(1024, 3), 2)
        AS limit_gb,
    ROUND(space_used / POWER(1024, 3), 2)
        AS used_gb,
    ROUND(space_reclaimable / POWER(1024, 3), 2)
        AS reclaimable_gb,
    ROUND(space_used / NULLIF(space_limit, 0)
        * 100, 2) AS used_percent
FROM v$recovery_file_dest;

-- 10. Check important Data Guard parameters

SELECT
    name,
    value
FROM v$parameter
WHERE name IN (
    'db_name',
    'db_unique_name',
    'log_archive_config',
    'log_archive_dest_1',
    'log_archive_dest_2',
    'log_archive_dest_state_2',
    'fal_server',
    'standby_file_management',
    'dg_broker_start',
    'remote_login_passwordfile'
)
ORDER BY name;

-- 11. Identify recent Oracle errors in alert log

SELECT
    originating_timestamp,
    message_text
FROM v$diag_alert_ext
WHERE originating_timestamp >=
      SYSTIMESTAMP - INTERVAL '1' DAY
    AND REGEXP_LIKE(message_text, 'ORA-[0-9]{5}')
ORDER BY originating_timestamp DESC;
