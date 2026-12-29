
-- ==================================================
-- Project : Oracle DBA Project
-- Author  : Purva Inamdar
-- Version : Oracle Database 19c
-- Purpose : Tablespace Utilization Monitoring
-- ==================================================

SET LINESIZE 200
SET PAGESIZE 100

SELECT
    m.tablespace_name,
    ROUND(m.tablespace_size * t.block_size / 1024 / 1024, 2)
        AS capacity_mb,
    ROUND(m.used_space * t.block_size / 1024 / 1024, 2)
        AS used_mb,
    ROUND((m.tablespace_size - m.used_space)
        * t.block_size / 1024 / 1024, 2) AS available_mb,
    ROUND(m.used_percent, 2) AS used_percent,
    CASE
        WHEN m.used_percent >= 90 THEN 'CRITICAL'
        WHEN m.used_percent >= 80 THEN 'WARNING'
        ELSE 'NORMAL'
    END AS status
FROM dba_tablespace_usage_metrics m
JOIN dba_tablespaces t
    ON m.tablespace_name = t.tablespace_name
ORDER BY m.used_percent DESC;
