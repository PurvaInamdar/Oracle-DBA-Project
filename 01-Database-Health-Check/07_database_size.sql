-- ==================================================
-- Project : Oracle DBA Project
-- Author  : Purva Inamdar
-- Version : Oracle Database 19c
-- Purpose : Database Size and Storage Monitoring
-- ==================================================

SET LINESIZE 200
SET PAGESIZE 100

-- Database storage breakdown

SELECT
    'Datafiles' AS file_type,
    ROUND(NVL(SUM(bytes), 0) / POWER(1024, 3), 2) AS size_gb
FROM dba_data_files

UNION ALL

SELECT
    'Tempfiles',
    ROUND(NVL(SUM(bytes), 0) / POWER(1024, 3), 2)
FROM dba_temp_files

UNION ALL

SELECT
    'Online Redo Logs',
    ROUND(NVL(SUM(bytes * members), 0) / POWER(1024, 3), 2)
FROM v$log

UNION ALL

SELECT
    'Control Files',
    ROUND(NVL(SUM(block_size * file_size_blks), 0)
        / POWER(1024, 3), 2)
FROM v$controlfile;

-- Permanent datafile storage by tablespace

SELECT
    tablespace_name,
    COUNT(*) AS datafile_count,
    ROUND(SUM(bytes) / POWER(1024, 3), 2) AS allocated_gb
FROM dba_data_files
GROUP BY tablespace_name
ORDER BY allocated_gb DESC;
