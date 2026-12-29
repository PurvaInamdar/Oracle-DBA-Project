
-- ==================================================
-- Project : Oracle DBA Project
-- Author  : Purva Inamdar
-- Version : Oracle Database 19c
-- Purpose : Instance Status and Uptime Monitoring
-- ==================================================

SET LINESIZE 200
SET PAGESIZE 100

SELECT
    instance_name,
    host_name,
    version,
    status,
    database_status,
    startup_time,
    ROUND(SYSDATE - startup_time, 2) AS uptime_days
FROM v$instance;
