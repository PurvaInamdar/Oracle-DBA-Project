
-- ==================================================
-- Project : Oracle DBA Project
-- Author  : Purva Inamdar
-- Version : Oracle Database 19c
-- Purpose : Resource-Intensive SQL Monitoring
-- ==================================================

SET LINESIZE 250
SET PAGESIZE 100

COLUMN sql_text FORMAT A80

-- Top 10 SQL statements by total elapsed time

SELECT
    inst_id,
    sql_id,
    plan_hash_value,
    executions,
    ROUND(elapsed_time / 1000000, 2) AS elapsed_sec,
    ROUND(cpu_time / 1000000, 2) AS cpu_sec,
    buffer_gets,
    disk_reads,
    ROUND(elapsed_time / NULLIF(executions, 0)
        / 1000000, 2) AS avg_elapsed_sec,
    SUBSTR(sql_text, 1, 80) AS sql_text
FROM gv$sql
WHERE executions > 0
ORDER BY elapsed_time DESC
FETCH FIRST 10 ROWS ONLY;

-- Top 10 SQL statements by CPU consumption

SELECT
    inst_id,
    sql_id,
    executions,
    ROUND(cpu_time / 1000000, 2) AS cpu_sec,
    ROUND(cpu_time / NULLIF(executions, 0)
        / 1000000, 2) AS avg_cpu_sec,
    SUBSTR(sql_text, 1, 80) AS sql_text
FROM gv$sql
WHERE executions > 0
ORDER BY cpu_time DESC
FETCH FIRST 10 ROWS ONLY;

-- Top 10 SQL statements by logical reads

SELECT
    inst_id,
    sql_id,
    executions,
    buffer_gets,
    disk_reads,
    ROUND(buffer_gets / NULLIF(executions, 0), 2)
        AS avg_buffer_gets,
    SUBSTR(sql_text, 1, 80) AS sql_text
FROM gv$sql
WHERE executions > 0
ORDER BY buffer_gets DESC
FETCH FIRST 10 ROWS ONLY;
