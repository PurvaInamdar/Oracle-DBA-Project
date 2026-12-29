# Oracle Physical Standby Database Configuration

## Overview

This document describes the preparation and
configuration of an Oracle 19c physical standby
database using Oracle Data Guard and RMAN
Active Duplicate.

## Lab Environment

| Parameter | Primary | Standby |
|---|---|---|
| Hostname | primary-db | standby-db |
| ORACLE_SID | ORCL | ORCL |
| DB_NAME | ORCL | ORCL |
| DB_UNIQUE_NAME | ORCL_PRIM | ORCL_STBY |
| Listener Port | 1521 | 1521 |
| Oracle Version | 19c | 19c |

## Prerequisites

- Oracle 19c Enterprise Edition installed on both servers
- Compatible Oracle versions and patch levels
- Primary database in ARCHIVELOG mode
- FORCE LOGGING enabled on primary
- Network connectivity between both servers
- Sufficient storage on standby server
- Matching administrative password file
- Primary database backup and recovery readiness

## Step 1: Configure Oracle Environment

On the standby server:

```bash
export ORACLE_SID=ORCL
export ORACLE_HOME=/u01/app/oracle/product/19.0.0/dbhome_1
export PATH=$ORACLE_HOME/bin:$PATH
```

## Step 2: Create Required Directories

Example filesystem-based OMF environment.

```bash
mkdir -p /u01/app/oracle/admin/ORCL/adump
mkdir -p /u02/oradata
mkdir -p /u03/fra
```

Ensure correct ownership, permissions and
sufficient filesystem capacity.

## Step 3: Copy Password File

From the primary server, securely copy the
existing password file to the standby server.

```bash
scp $ORACLE_HOME/dbs/orapwORCL \
oracle@standby-db:/u01/app/oracle/product/19.0.0/dbhome_1/dbs/orapwORCL
```

Do not upload password files to GitHub.

## Step 4: Configure TNS Entries

Configure tnsnames.ora on both servers.

```text
ORCL_PRIM =
  (DESCRIPTION =
    (ADDRESS =
      (PROTOCOL = TCP)
      (HOST = primary-db)
      (PORT = 1521)
    )
    (CONNECT_DATA =
      (SERVER = DEDICATED)
      (SERVICE_NAME = ORCL_PRIM)
    )
  )

ORCL_STBY =
  (DESCRIPTION =
    (ADDRESS =
      (PROTOCOL = TCP)
      (HOST = standby-db)
      (PORT = 1521)
    )
    (CONNECT_DATA =
      (SERVER = DEDICATED)
      (SERVICE_NAME = ORCL_STBY)
    )
  )
```

## Step 5: Configure Standby Listener

Configure a static listener entry for auxiliary
database connectivity during RMAN duplication.

Example listener.ora configuration:

```text
LISTENER =
  (DESCRIPTION_LIST =
    (DESCRIPTION =
      (ADDRESS =
        (PROTOCOL = TCP)
        (HOST = standby-db)
        (PORT = 1521)
      )
    )
  )

SID_LIST_LISTENER =
  (SID_LIST =
    (SID_DESC =
      (GLOBAL_DBNAME = ORCL_STBY)
      (ORACLE_HOME =
        /u01/app/oracle/product/19.0.0/dbhome_1)
      (SID_NAME = ORCL)
    )
  )
```

Merge these settings with existing listener
configuration instead of overwriting it.

Start or reload the listener:

```bash
lsnrctl start
lsnrctl status
```

## Step 6: Create Standby Initialization File

Create the following file:

$ORACLE_HOME/dbs/initORCL.ora

```text
db_name='ORCL'
db_unique_name='ORCL_STBY'
remote_login_passwordfile='EXCLUSIVE'
audit_file_dest='/u01/app/oracle/admin/ORCL/adump'
db_create_file_dest='/u02/oradata'
db_recovery_file_dest='/u03/fra'
db_recovery_file_dest_size=50G
```

The FRA size is an illustrative lab value.

## Step 7: Start Standby Instance in NOMOUNT

```bash
sqlplus / as sysdba
```

```sql
STARTUP NOMOUNT
PFILE='/u01/app/oracle/product/19.0.0/dbhome_1/dbs/initORCL.ora';
```

## Step 8: Verify Network Connectivity

```bash
tnsping ORCL_PRIM
tnsping ORCL_STBY
```

Verify remote administrative authentication
and actual database connectivity as well.

## Step 9: Create Physical Standby Database

Use the RMAN Active Duplicate procedure
documented in:

04_rman_duplicate.rman

The duplicate operation must explicitly preserve
standby-specific parameter values and configure
suitable datafile, control file and redo log locations.

## Step 10: Configure Standby Parameters

Execute after successful duplication.

```sql
ALTER SYSTEM SET log_archive_config=
    'DG_CONFIG=(ORCL_PRIM,ORCL_STBY)'
    SCOPE=BOTH;

ALTER SYSTEM SET log_archive_dest_1=
    'LOCATION=USE_DB_RECOVERY_FILE_DEST
     VALID_FOR=(ALL_LOGFILES,ALL_ROLES)
     DB_UNIQUE_NAME=ORCL_STBY'
    SCOPE=BOTH;

ALTER SYSTEM SET log_archive_dest_2=
    'SERVICE=ORCL_PRIM ASYNC
     VALID_FOR=(ONLINE_LOGFILES,PRIMARY_ROLE)
     DB_UNIQUE_NAME=ORCL_PRIM'
    SCOPE=BOTH;

ALTER SYSTEM SET fal_server='ORCL_PRIM'
    SCOPE=BOTH;

ALTER SYSTEM SET standby_file_management='AUTO'
    SCOPE=BOTH;
```

Verify standby redo logs on both databases.

Enable redo transport on the primary once
the standby database is ready.

## Step 11: Start Managed Recovery

On the mounted physical standby database:

```sql
ALTER DATABASE RECOVER MANAGED STANDBY
    DATABASE DISCONNECT FROM SESSION;
```

## Step 12: Verify Standby Database Status

```sql
SELECT name,
       db_unique_name,
       database_role,
       open_mode,
       protection_mode
FROM v$database;
```

## Step 13: Monitor Data Guard Processes

```sql
SELECT name,
       role,
       action,
       thread#,
       sequence#
FROM v$dataguard_process;
```

## Step 14: Monitor Replication Lag

```sql
SELECT name,
       value,
       unit,
       time_computed,
       datum_time
FROM v$dataguard_stats
WHERE name IN ('transport lag', 'apply lag');
```

## Expected Result

- Standby database role: PHYSICAL STANDBY
- Database open mode: MOUNTED
- Redo transport enabled
- Managed recovery running
- Transport and apply lag monitored

## Important Considerations

- Verify primary and standby database identities.
- Configure standby redo logs on both databases.
- Review archive destinations and available storage.
- Do not expose passwords or private configuration files.
- Active Data Guard read-only access with redo apply
  requires appropriate licensing.

## Project Status

Documented for non-production lab practice.
Live configuration and testing pending.

## Author

Purva Inamdar
Oracle OCA | AWS Certified Cloud Practitioner
