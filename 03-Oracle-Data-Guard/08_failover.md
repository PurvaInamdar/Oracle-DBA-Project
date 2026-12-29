# Oracle Data Guard Failover

## Overview

Data Guard failover is an emergency role
transition performed when the primary database
becomes unavailable and cannot be restored
within the required recovery time.

The physical standby database is promoted
to the new primary database.

Potential data loss depends on the protection
mode and available redo.

## Use Cases

- Primary server failure
- Storage failure
- Data center outage
- Natural disaster
- Unrecoverable primary database failure

## Lab Environment

| Database | Before Failover | After Failover |
|---|---|---|
| ORCL_PRIM | PRIMARY | Disabled / Former Primary |
| ORCL_STBY | PHYSICAL STANDBY | PRIMARY |

## Prerequisites

- Physical standby database available
- Data Guard Broker configured
- Standby database accessible
- Failover authorized by incident management
- Recovery Point Objective (RPO) assessed
- Recovery Time Objective (RTO) assessed
- Former primary isolated to prevent split-brain
- Application service recovery plan prepared

## Step 1: Assess Primary Database Failure

- Verify the primary database is unavailable.
- Review server, storage and network status.
- Assess whether primary recovery is possible
  within the required recovery time.
- Obtain authorization to initiate failover.
- Fence or isolate the former primary before
  allowing writes on the new primary.

## Step 2: Verify Standby Database Status

Connect to ORCL_STBY using SQL*Plus.

```sql
SELECT
    db_unique_name,
    database_role,
    open_mode,
    protection_mode,
    switchover_status
FROM v$database;
```

## Step 3: Check Replication Lag

```sql
SELECT
    name,
    value,
    time_computed,
    datum_time
FROM v$dataguard_stats
WHERE name IN ('transport lag', 'apply lag');
```

Review metric timestamps because lag values
can become stale when the primary is unavailable.

## Step 4: Check Available Archive Gaps

```sql
SELECT thread#,
       low_sequence#,
       high_sequence#
FROM v$archive_gap;
```

Assess missing redo and potential data loss.

## Step 5: Connect to Data Guard Broker

Connect directly to the standby database.

```bash
dgmgrl
```

```text
CONNECT sys@ORCL_STBY;
```

## Step 6: Validate Standby Readiness

```text
SHOW CONFIGURATION;

SHOW DATABASE VERBOSE 'ORCL_STBY';

VALIDATE DATABASE VERBOSE 'ORCL_STBY';
```

Assess validation results. Some warnings may
relate to the unavailable primary database.

## Step 7: Perform Complete Failover

```text
FAILOVER TO 'ORCL_STBY';
```

Complete failover attempts to apply available
redo before promoting the standby database.

Verify the command result before proceeding.

## Step 8: Verify New Primary Database

```text
SHOW CONFIGURATION;

SHOW DATABASE 'ORCL_STBY';
```

Connect to ORCL_STBY using SQL*Plus:

```sql
SELECT
    db_unique_name,
    database_role,
    open_mode,
    protection_mode
FROM v$database;
```

Expected result:

ORCL_STBY | PRIMARY | READ WRITE

## Step 9: Restore Application Services

- Start approved primary database services.
- Redirect application connections.
- Verify application connectivity.
- Validate critical business transactions.
- Reconcile potential lost transactions.
- Monitor alert logs and database performance.

## Step 10: Restore Backup Protection

Verify RMAN configuration and storage on the
new primary database.

Take an approved fresh backup.

```sql
BACKUP AS COMPRESSED BACKUPSET
    INCREMENTAL LEVEL 0
    DATABASE PLUS ARCHIVELOG
    TAG 'POST_FAILOVER_BACKUP';
```

Execute the backup command using RMAN.

## Step 11: Reinstate Former Primary

Reinstatement may be possible when Flashback
Database was enabled before failover and
sufficient flashback logs are available.

Repair the former primary server and prepare
the database according to Broker requirements.

Do not open the former primary for writes.

Connect to the new primary using DGMGRL:

```text
REINSTATE DATABASE 'ORCL_PRIM';
```

Verify configuration:

```text
SHOW CONFIGURATION;

SHOW DATABASE 'ORCL_PRIM';

VALIDATE DATABASE VERBOSE 'ORCL_PRIM';
```

If reinstatement is not possible, recreate the
former primary as a standby using a separate
approved RMAN duplication procedure.

## Expected Final Configuration

| Database | Role |
|---|---|
| ORCL_STBY | PRIMARY |
| ORCL_PRIM | PHYSICAL STANDBY |

The former primary becomes a physical standby
only after successful reinstatement or recreation.

## Important Considerations

- Failover is an emergency operation.
- Potential data loss must be assessed.
- Prevent both databases from accepting writes.
- Complete failover is preferred when possible.
- Immediate failover requires separate assessment
  because it may discard unapplied redo.
- Do not attempt an ordinary switchover until
  Data Guard protection has been restored.

## Project Status

Documented for non-production disaster recovery
lab practice. Live failover testing pending.

## Author

Purva Inamdar
Oracle OCA | AWS Certified Cloud Practitioner
