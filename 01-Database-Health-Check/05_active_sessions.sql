-- ==================================================
-- Project : Oracle DBA Project
-- Author  : Purva Inamdar
-- Version : Oracle Database 19c
-- Purpose : Active Database Sessions Monitoring
-- ==================================================

SET LINESIZE 250
SET PAGESIZE 100

-- Detailed active user sessions

SELECT
    inst_id,
    sid,
    serial#,
    username,
    status,
    machine,
    program,
    sql_id,
    event,
    wait_class,
    logon_time,
    last_call_et AS active_seconds
FROM gv$session
WHERE status = 'ACTIVE'
    AND type = 'USER'
    AND username IS NOT NULL
ORDER BY last_call_et DESC;

-- Session count by instance and status

SELECT
    inst_id,
    status,
    COUNT(*) AS session_count
FROM gv$session
WHERE type = 'USER'
    AND username IS NOT NULL
GROUP BY inst_id, status
ORDER BY inst_id, status;
