
-- ==================================================
-- Project : Oracle DBA Project
-- Author  : Purva Inamdar
-- Version : Oracle Database 19c
-- Purpose : Invalid Database Objects Monitoring
-- ==================================================

SET LINESIZE 200
SET PAGESIZE 100

-- Detailed list of invalid objects

SELECT
    owner,
    object_name,
    object_type,
    status,
    last_ddl_time
FROM dba_objects
WHERE status = 'INVALID'
ORDER BY owner, object_type, object_name;

-- Summary of invalid objects by schema

SELECT
    owner,
    object_type,
    COUNT(*) AS invalid_count
FROM dba_objects
WHERE status = 'INVALID'
GROUP BY owner, object_type
ORDER BY invalid_count DESC;
