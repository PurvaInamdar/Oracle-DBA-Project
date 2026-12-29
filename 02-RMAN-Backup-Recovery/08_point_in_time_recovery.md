# Oracle RMAN Point-in-Time Recovery (PITR)

## Overview

Point-in-Time Recovery (PITR) is an incomplete
recovery technique used to restore an Oracle
database to a specific earlier point.

## Use Cases

- Accidental data deletion
- Accidental table drop
- Incorrect application deployment
- Logical database corruption
- Incorrect data modification

## Prerequisites

- Oracle Database 19c
- Database running in ARCHIVELOG mode
- Valid backups before the recovery target
- Required archived redo logs
- Appropriate administrative privileges
- Confirmed recovery target and database identity
- Isolated non-production recovery environment
- Current control file and SPFILE available

## Scenario 1: Time-Based Recovery

Example: Incorrect data modification occurred
on 29 December 2026 at 10:30 AM.

Recover the database to 10:25 AM.

The timestamp is illustrative. Confirm the database
time zone and actual recovery target before execution.

### Step 1: Connect to RMAN

```bash
rman target /
```

### Step 2: Shut down and mount the database

```sql
SHUTDOWN IMMEDIATE;
STARTUP MOUNT;
```

### Step 3: Restore and recover until target time

```sql
RUN {
    SET UNTIL TIME
        "TO_DATE('2026-12-29 10:25:00',
        'YYYY-MM-DD HH24:MI:SS')";

    RESTORE DATABASE;
    RECOVER DATABASE;
}
```

### Step 4: Open the database with RESETLOGS

```sql
ALTER DATABASE OPEN RESETLOGS;
```

## Scenario 2: SCN-Based Recovery

SCN stands for System Change Number.

Use a verified recovery target SCN.

The SCN below is an illustrative example.
RMAN UNTIL SCN is an exclusive upper boundary.

```sql
RUN {
    SET UNTIL SCN 123456789;

    RESTORE DATABASE;
    RECOVER DATABASE;
}

ALTER DATABASE OPEN RESETLOGS;
```

## Scenario 3: Sequence-Based Recovery

Recover until a specified archived redo log
sequence for the relevant redo thread.

Example sequence and thread numbers:

```sql
RUN {
    SET UNTIL SEQUENCE 105 THREAD 1;

    RESTORE DATABASE;
    RECOVER DATABASE;
}

ALTER DATABASE OPEN RESETLOGS;
```

The specified sequence is excluded from recovery.
For RAC, verify the correct recovery boundary
across redo threads.

## Post-Recovery Verification

Connect using SQL*Plus.

```sql
SELECT
    name,
    open_mode,
    database_role,
    current_scn,
    resetlogs_time
FROM v$database;

SELECT file#, error, change#, time
FROM v$recover_file;
```

Verify application data, connectivity,
database alert logs and recovery consistency.

## Post-Recovery Backup

After successful recovery and verification,
take a fresh Level 0 backup.

```sql
BACKUP AS COMPRESSED BACKUPSET
    INCREMENTAL LEVEL 0
    DATABASE PLUS ARCHIVELOG
    TAG 'POST_PITR_BACKUP';
```

## Important Considerations

- PITR rolls back the entire database to an earlier point.
- Changes made after the recovery target are lost
  from the recovered database.
- OPEN RESETLOGS creates a new database incarnation.
- Preserve existing backups and redo before recovery.
- Consider Flashback Database or RMAN table recovery
  when appropriate.
- Obtain approval before production recovery.

## Project Status

Documented for non-production lab practice.
Live recovery testing pending.

## Author

Purva Inamdar
Oracle OCA | AWS Certified Cloud Practitioner
