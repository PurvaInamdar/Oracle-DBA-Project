# Oracle Data Guard Switchover

## Overview

A Data Guard switchover is a planned role
transition between a primary database and
a standby database without data loss when
successfully completed.

The existing primary becomes the physical standby,
and the existing standby becomes the new primary.

## Use Cases

- Planned server maintenance
- Operating system patching
- Oracle database patching
- Data center migration
- Disaster recovery drills
- Infrastructure upgrades

## Lab Environment

| Database | Before Switchover | After Switchover |
|---|---|---|
| ORCL_PRIM | PRIMARY | PHYSICAL STANDBY |
| ORCL_STBY | PHYSICAL STANDBY | PRIMARY |

## Prerequisites

- Healthy Data Guard Broker configuration
- Redo transport and redo apply operational
- No unresolved archive log gaps
- Acceptable transport and apply lag
- Standby redo logs configured on both databases
- Valid backups available
- Application downtime approved
- Network connectivity verified
- Application service transition plan prepared

## Step 1: Verify Database Roles

Execute on both databases:

```sql
SELECT
    db_unique_name,
    database_role,
    open_mode,
    switchover_status,
    protection_mode
FROM v$database;
```

## Step 2: Verify Replication Lag

Execute on the physical standby:

```sql
SELECT
    name,
    value,
    time_computed,
    datum_time
FROM v$dataguard_stats
WHERE name IN ('transport lag', 'apply lag');
```

## Step 3: Check Archive Log Gaps

Execute on the standby:

```sql
SELECT thread#,
       low_sequence#,
       high_sequence#
FROM v$archive_gap;
```

Investigate unresolved gaps before proceeding.

## Step 4: Connect to Data Guard Broker

```bash
dgmgrl
```

```text
CONNECT sys@ORCL_PRIM;
```

## Step 5: Validate Broker Configuration

```text
SHOW CONFIGURATION;

SHOW DATABASE VERBOSE 'ORCL_PRIM';

SHOW DATABASE VERBOSE 'ORCL_STBY';

VALIDATE DATABASE VERBOSE 'ORCL_STBY';

VALIDATE NETWORK CONFIGURATION FOR ALL;

VALIDATE STATIC CONNECT IDENTIFIER FOR ALL;
```

Confirm the configuration is healthy and
the target database is ready for switchover.

## Step 6: Prepare Application Services

- Notify application stakeholders.
- Stop or drain application write activity.
- Verify final redo synchronization.
- Confirm role-based service configuration.

## Step 7: Perform Switchover

Execute using DGMGRL:

```text
SWITCHOVER TO 'ORCL_STBY';
```

Data Guard Broker coordinates the role
transition between both databases.

## Step 8: Verify Updated Configuration

```text
SHOW CONFIGURATION;

SHOW DATABASE 'ORCL_PRIM';

SHOW DATABASE 'ORCL_STBY';
```

## Step 9: Verify New Primary Database

Connect to ORCL_STBY using SQL*Plus:

```sql
SELECT
    db_unique_name,
    database_role,
    open_mode
FROM v$database;
```

Expected result:

ORCL_STBY | PRIMARY | READ WRITE

## Step 10: Verify New Standby Database

Connect to ORCL_PRIM using SQL*Plus:

```sql
SELECT
    db_unique_name,
    database_role,
    open_mode
FROM v$database;
```

Expected result:

ORCL_PRIM | PHYSICAL STANDBY | MOUNTED

## Step 11: Verify Redo Transport and Apply

Execute using DGMGRL:

```text
SHOW DATABASE 'ORCL_STBY';

SHOW DATABASE 'ORCL_PRIM';

VALIDATE DATABASE VERBOSE 'ORCL_PRIM';
```

Confirm redo transport from the new primary
and redo apply on the new standby.

## Step 12: Post-Switchover Validation

- Verify new primary application connectivity.
- Verify database services and listener status.
- Confirm redo transport and apply.
- Monitor transport lag and apply lag.
- Review database alert logs.
- Verify backup job configuration.
- Resume application operations after validation.

## Optional: Switch Back to Original Primary

Perform only after both databases are
synchronized and a new switchover is approved.

```text
VALIDATE DATABASE VERBOSE 'ORCL_PRIM';

SWITCHOVER TO 'ORCL_PRIM';

SHOW CONFIGURATION;
```

## Important Considerations

- Switchover is a planned role transition.
- Application interruption may occur.
- Do not proceed with unresolved replication errors.
- Do not use failover for routine maintenance.
- If switchover fails, diagnose the current database
  roles before attempting another transition.

## Project Status

Documented for non-production lab practice.
Live switchover testing pending.

## Author

Purva Inamdar
Oracle OCA | AWS Certified Cloud Practitioner
