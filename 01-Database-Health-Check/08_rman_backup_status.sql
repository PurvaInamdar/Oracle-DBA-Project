
-- ==================================================
-- Project : Oracle DBA Project
-- Author  : Purva Inamdar
-- Version : Oracle Database 19c
-- Purpose : RMAN Backup Status Monitoring
-- ==================================================

SET LINESIZE 250
SET PAGESIZE 100

-- RMAN backup history for the last 7 days

SELECT
    session_key,
    input_type,
    status,
    start_time,
    end_time,
    ROUND(elapsed_seconds / 60, 2) AS duration_minutes,
    ROUND(input_bytes / POWER(1024, 3), 2) AS input_gb,
    ROUND(output_bytes / POWER(1024, 3), 2) AS output_gb,
    output_device_type
FROM v$rman_backup_job_details
WHERE start_time >= SYSDATE - 7
ORDER BY start_time DESC;

-- Failed or problematic backup jobs

SELECT
    session_key,
    input_type,
    status,
    start_time,
    end_time
FROM v$rman_backup_job_details
WHERE start_time >= SYSDATE - 7
    AND status IN (
        'FAILED',
        'COMPLETED WITH ERRORS',
        'COMPLETED WITH WARNINGS'
    )
ORDER BY start_time DESC;

-- Last successfully completed backup by type

SELECT
    input_type,
    MAX(end_time) AS last_successful_backup
FROM v$rman_backup_job_details
WHERE status = 'COMPLETED'
GROUP BY input_type
ORDER BY input_type;
