# Oracle RMAN Database Restore and Recovery

## Overview

This document demonstrates Oracle 19c database
restore and recovery procedures using RMAN.

## Prerequisites

- Oracle Database 19c
- Valid RMAN backups
- Available archived redo logs
- Appropriate SYSBACKUP or SYSDBA privileges
- Sufficient disk space
- Non-production recovery environment

## Scenario 1: Complete Database Recovery

Assumption: The current control file and SPFILE
are available, and all required redo is accessible.

### Step 1: Connect to RMAN

```bash
rman target /
```

### Step 2: Shut down and mount the database

```sql
SHUTDOWN IMMEDIATE;
STARTUP MOUNT;
```

### Step 3: Verify available backups

```sql
LIST BACKUP SUMMARY;
RESTORE DATABASE PREVIEW;
RESTORE DATABASE VALIDATE;
```

### Step 4: Restore the database

```sql
RESTORE DATABASE;
```

### Step 5: Recover the database

```sql
RECOVER DATABASE;
```

### Step 6: Open the database

```sql
ALTER DATABASE OPEN;
```

## Scenario 2: Datafile Restore and Recovery

Example: A damaged non-SYSTEM application datafile
in an open database running in ARCHIVELOG mode.

The datafile number 5 is illustrative. Verify
the actual file number before execution.

```sql
SQL 'ALTER DATABASE DATAFILE 5 OFFLINE';

RESTORE DATAFILE 5;

RECOVER DATAFILE 5;

SQL 'ALTER DATABASE DATAFILE 5 ONLINE';
```

## Scenario 3: Tablespace Restore and Recovery

Example: Restore and recover the USERS tablespace.

```sql
SQL 'ALTER TABLESPACE USERS OFFLINE IMMEDIATE';

RESTORE TABLESPACE USERS;

RECOVER TABLESPACE USERS;

SQL 'ALTER TABLESPACE USERS ONLINE';
```

## Post-Recovery Verification

Connect using SQL*Plus and verify database status.

```sql
SELECT name, open_mode, database_role
FROM v$database;

SELECT file#, status, error, recover, fuzzy
FROM v$datafile_header;

SELECT file#, error, change#, time
FROM v$recover_file;

SELECT tablespace_name, status
FROM dba_tablespaces;
```

Also verify application connectivity, data integrity
and database alert logs.

## Restore vs Recovery

- Restore: Retrieves database files from backups.
- Recovery: Applies incremental backups and redo
  to bring restored files to the required state.

## Important Considerations

- Verify backup availability before recovery.
- Confirm the database identity and file locations.
- Perform recovery testing in an isolated environment.
- Missing control files and incomplete recovery require
  different procedures.
- Do not use OPEN RESETLOGS unless required by the
  specific recovery scenario.

## Project Status

Documented for lab practice.
Live restore and recovery testing pending.

## Author

Purva Inamdar
Oracle OCA | AWS Certified Cloud Practitioner
