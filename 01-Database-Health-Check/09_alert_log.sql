
-- ==================================================
-- Project : Oracle DBA Project
-- Author  : Purva Inamdar
-- Version : Oracle Database 19c
-- Purpose : Database Alert Log Monitoring
-- ==================================================

SET LINESIZE 250
SET PAGESIZE 100

COLUMN message_text FORMAT A100
COLUMN originating_timestamp FORMAT A35

-- Identify the database alert log location

SELECT
    name,
    value
FROM v$diag_info
WHERE name IN (
    'Diag Trace',
    'Diag Alert',
    'ADR Home'
);

-- Oracle errors reported in the last 24 hours

SELECT
    originating_timestamp,
    message_type,
    message_level,
    message_text
FROM v$diag_alert_ext
WHERE originating_timestamp >=
      SYSTIMESTAMP - INTERVAL '1' DAY
    AND REGEXP_LIKE(message_text, 'ORA-[0-9]{5}')
ORDER BY originating_timestamp DESC;

-- Summary of Oracle error occurrences

SELECT
    REGEXP_SUBSTR(message_text, 'ORA-[0-9]{5}')
        AS error_code,
    COUNT(*) AS error_count
FROM v$diag_alert_ext
WHERE originating_timestamp >=
      SYSTIMESTAMP - INTERVAL '1' DAY
    AND REGEXP_LIKE(message_text, 'ORA-[0-9]{5}')
GROUP BY REGEXP_SUBSTR(message_text, 'ORA-[0-9]{5}')
ORDER BY error_count DESC;
