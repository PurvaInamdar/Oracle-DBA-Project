-- ==================================================
-- Project : Oracle DBA Project
-- Author  : Purva Inamdar
-- Version : Oracle Database 19c
-- Purpose : Database Status and Configuration Check
-- ==================================================

SET LINESIZE 200
SET PAGESIZE 100

SELECT
    name AS database_name,
    db_unique_name,
    dbid,
    open_mode,
    database_role,
    log_mode,
    flashback_on,
    protection_mode,
    created
FROM v$database;
