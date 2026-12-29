
-- ==================================================
-- Project : Oracle Data Guard
-- Author  : Purva Inamdar
-- Version : Oracle Database 19c
-- Purpose : Primary Database Configuration
-- Environment : Non-production lab
-- ==================================================

-- Step 1: Verify database status

SELECT
    name,
    db_unique_name,
    database_role,
    open_mode,
    log_mode,
    force_logging
FROM v$database;

-- Step 2: Enable ARCHIVELOG mode if required
-- Execute separately during an approved lab outage

-- SHUTDOWN IMMEDIATE;
-- STARTUP MOUNT;
-- ALTER DATABASE ARCHIVELOG;
-- ALTER DATABASE OPEN;

-- Step 3: Enable FORCE LOGGING

ALTER DATABASE FORCE LOGGING;

-- Step 4: Configure primary database unique name
-- Requires an instance restart if changed

ALTER SYSTEM SET db_unique_name='ORCL_PRIM'
    SCOPE=SPFILE;

-- Step 5: Configure Data Guard members

ALTER SYSTEM SET log_archive_config=
    'DG_CONFIG=(ORCL_PRIM,ORCL_STBY)'
    SCOPE=BOTH;

-- Step 6: Configure local archive destination
-- Assumes Fast Recovery Area is configured

ALTER SYSTEM SET log_archive_dest_1=
    'LOCATION=USE_DB_RECOVERY_FILE_DEST
     VALID_FOR=(ALL_LOGFILES,ALL_ROLES)
     DB_UNIQUE_NAME=ORCL_PRIM'
    SCOPE=BOTH;

-- Step 7: Configure remote standby destination

ALTER SYSTEM SET log_archive_dest_2=
    'SERVICE=ORCL_STBY ASYNC
     VALID_FOR=(ONLINE_LOGFILES,PRIMARY_ROLE)
     DB_UNIQUE_NAME=ORCL_STBY'
    SCOPE=BOTH;

-- Keep remote transport deferred until standby is ready

ALTER SYSTEM SET log_archive_dest_state_2=DEFER
    SCOPE=BOTH;

-- Step 8: Set automatic standby file management

ALTER SYSTEM SET standby_file_management='AUTO'
    SCOPE=BOTH;

-- Step 9: Configure FAL server for future standby role

ALTER SYSTEM SET fal_server='ORCL_STBY'
    SCOPE=BOTH;

-- Step 10: Configure remote password authentication
-- Requires restart if the parameter is changed

ALTER SYSTEM SET remote_login_passwordfile='EXCLUSIVE'
    SCOPE=SPFILE;

-- Step 11: Inspect online and standby redo logs

SELECT
    thread#,
    group#,
    ROUND(bytes / 1024 / 1024) AS size_mb,
    status
FROM v$log
ORDER BY thread#, group#;

SELECT
    thread#,
    group#,
    ROUND(bytes / 1024 / 1024) AS size_mb,
    status
FROM v$standby_log
ORDER BY thread#, group#;

-- Example standby redo logs
-- Assumes OMF, single thread and 3 online groups
-- Adjust group numbers and size to actual configuration

-- ALTER DATABASE ADD STANDBY LOGFILE
-- THREAD 1 GROUP 11 SIZE 200M;

-- ALTER DATABASE ADD STANDBY LOGFILE
-- THREAD 1 GROUP 12 SIZE 200M;

-- ALTER DATABASE ADD STANDBY LOGFILE
-- THREAD 1 GROUP 13 SIZE 200M;

-- ALTER DATABASE ADD STANDBY LOGFILE
-- THREAD 1 GROUP 14 SIZE 200M;

-- Step 12: Verify Data Guard parameters

SHOW PARAMETER db_unique_name
SHOW PARAMETER log_archive_config
SHOW PARAMETER log_archive_dest
SHOW PARAMETER standby_file_management
SHOW PARAMETER fal_server
SHOW PARAMETER remote_login_passwordfile

-- Enable remote transport only after standby is ready

-- ALTER SYSTEM SET log_archive_dest_state_2=ENABLE
--     SCOPE=BOTH;

-- ALTER SYSTEM ARCHIVE LOG CURRENT;
