
-- ==================================================
-- Project : Oracle Data Guard
-- Author  : Purva Inamdar
-- Version : Oracle Database 19c
-- Purpose : Data Guard Replication Monitoring
-- ==================================================

SET LINESIZE 250
SET PAGESIZE 100

-- 1. Database role and protection status
-- Execute on primary and standby

SELECT
    name,
    db_unique_name,
    database_role,
    open_mode,
    protection_mode,
    protection_level,
    switchover_status
FROM v$database;

-- 2. Transport and apply lag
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

-- 3. Monitor Data Guard processes
-- Execute on standby

SELECT
    name,
    role,
    action,
    thread#,
    sequence#
FROM v$dataguard_process;

-- 4. Monitor archive destinations
-- Execute on primary

SELECT
    dest_id,
    status,
    destination,
    db_unique_name,
    error
FROM v$archive_dest
WHERE destination IS NOT NULL
ORDER BY dest_id;

-- 5. Detect archive log gaps
-- Execute on standby

SELECT
    thread#,
    low_sequence#,
    high_sequence#
FROM v$archive_gap;

-- 6. Compare received and applied redo sequences
-- Execute on physical standby

SELECT
    thread#,
    MAX(sequence#) AS last_received,
    MAX(CASE
        WHEN applied = 'YES'
        THEN sequence#
    END) AS last_applied,
    MAX(sequence#) -
    MAX(CASE
        WHEN applied = 'YES'
        THEN sequence#
    END) AS sequence_difference
FROM v$archived_log
WHERE registrar = 'RFS'
    AND resetlogs_change# = (
        SELECT resetlogs_change#
        FROM v$database
    )
GROUP BY thread#
ORDER BY thread#;

-- 7. Monitor recent Data Guard warnings and errors

SELECT
    timestamp,
    severity,
    facility,
    message
FROM v$dataguard_status
WHERE timestamp >= SYSDATE - 1
    AND severity IN ('Warning', 'Error', 'Fatal')
ORDER BY timestamp DESC;

-- 8. Monitor standby redo logs

SELECT
    group#,
    thread#,
    sequence#,
    ROUND(bytes / 1024 / 1024) AS size_mb,
    status
FROM v$standby_log
ORDER BY thread#, group#;
