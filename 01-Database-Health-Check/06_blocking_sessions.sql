
-- ==================================================
-- Project : Oracle DBA Project
-- Author  : Purva Inamdar
-- Version : Oracle Database 19c
-- Purpose : Blocking Sessions Monitoring
-- ==================================================

SET LINESIZE 250
SET PAGESIZE 100

-- Identify blocking and waiting sessions

SELECT
    b.inst_id AS blocking_instance,
    b.sid AS blocking_sid,
    b.serial# AS blocking_serial,
    b.username AS blocking_user,
    b.sql_id AS blocking_sql_id,
    w.inst_id AS waiting_instance,
    w.sid AS waiting_sid,
    w.serial# AS waiting_serial,
    w.username AS waiting_user,
    w.sql_id AS waiting_sql_id,
    w.event AS wait_event,
    w.seconds_in_wait AS wait_seconds,
    w.state AS wait_state
FROM gv$session w
JOIN gv$session b
    ON w.blocking_session = b.sid
    AND w.blocking_instance = b.inst_id
WHERE w.blocking_session_status = 'VALID'
ORDER BY w.seconds_in_wait DESC;

-- Summary of blocked sessions

SELECT
    blocking_instance,
    blocking_session AS blocking_sid,
    COUNT(*) AS blocked_session_count
FROM gv$session
WHERE blocking_session_status = 'VALID'
GROUP BY blocking_instance, blocking_session
ORDER BY blocked_session_count DESC;
