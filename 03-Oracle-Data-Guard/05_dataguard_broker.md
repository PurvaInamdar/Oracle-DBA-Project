# Oracle Data Guard Broker Configuration

## Overview

Oracle Data Guard Broker is a centralized
management framework used to configure,
monitor and manage Oracle Data Guard environments.

The DGMGRL command-line utility provides an
interface for managing Broker configurations.

## Lab Environment

| Parameter | Primary | Standby |
|---|---|---|
| Database Version | Oracle 19c | Oracle 19c |
| DB_NAME | ORCL | ORCL |
| DB_UNIQUE_NAME | ORCL_PRIM | ORCL_STBY |
| Database Role | PRIMARY | PHYSICAL STANDBY |
| Protection Mode | Maximum Performance | Maximum Performance |

## Prerequisites

- Primary and physical standby databases configured
- Oracle Net connectivity between both databases
- Matching password files
- Standby redo logs configured
- SPFILE used by both databases
- Appropriate SYSDBA or SYSDG privileges
- No conflicting existing Broker configuration
- Static Broker listener services configured

## Step 1: Prepare Remote Archive Destinations

Before adding databases to Broker, review and
remove manually configured remote archive
destinations that conflict with Broker management.

Example for this two-database lab only:

Execute on the primary and standby databases:

```sql
ALTER SYSTEM SET log_archive_dest_2=''
    SCOPE=BOTH;
```

This temporarily interrupts manually configured
redo transport. Perform during an approved
configuration window. Preserve local destinations.

## Step 2: Enable Data Guard Broker

Execute on both primary and standby databases:

```sql
ALTER SYSTEM SET dg_broker_start=TRUE
    SCOPE=BOTH;
```

Verify the parameter:

```sql
SHOW PARAMETER dg_broker_start
```

## Step 3: Connect to DGMGRL

```bash
dgmgrl
```

```text
CONNECT sys@ORCL_PRIM;
```

Enter the password when prompted.

## Step 4: Create Broker Configuration

```text
CREATE CONFIGURATION 'ORCL_DG_CONFIG'
AS PRIMARY DATABASE IS 'ORCL_PRIM'
CONNECT IDENTIFIER IS 'ORCL_PRIM';
```

## Step 5: Add Physical Standby Database

```text
ADD DATABASE 'ORCL_STBY'
AS CONNECT IDENTIFIER IS 'ORCL_STBY'
MAINTAINED AS PHYSICAL;
```

## Step 6: Configure Protection Mode

Configure asynchronous redo transport:

```text
EDIT DATABASE 'ORCL_PRIM'
SET PROPERTY LogXptMode='ASYNC';

EDIT DATABASE 'ORCL_STBY'
SET PROPERTY LogXptMode='ASYNC';

EDIT CONFIGURATION
SET PROTECTION MODE AS MAXPERFORMANCE;
```

## Step 7: Enable Broker Configuration

```text
ENABLE CONFIGURATION;
```

## Step 8: Verify Broker Configuration

```text
SHOW CONFIGURATION;
SHOW CONFIGURATION VERBOSE;
```

## Step 9: Verify Individual Databases

```text
SHOW DATABASE 'ORCL_PRIM';
SHOW DATABASE 'ORCL_STBY';

SHOW DATABASE VERBOSE 'ORCL_PRIM';
SHOW DATABASE VERBOSE 'ORCL_STBY';
```

## Step 10: Validate Data Guard Configuration

```text
VALIDATE DATABASE VERBOSE 'ORCL_STBY';

VALIDATE NETWORK CONFIGURATION
FOR ALL;

VALIDATE STATIC CONNECT IDENTIFIER
FOR ALL;
```

Review validation results and resolve any errors
before performing a role transition.

## Step 11: Configure Monitoring Thresholds

Example alert thresholds in seconds:

```text
EDIT DATABASE 'ORCL_STBY'
SET PROPERTY TransportLagThreshold=60;

EDIT DATABASE 'ORCL_STBY'
SET PROPERTY ApplyLagThreshold=120;
```

Adjust thresholds according to recovery objectives.

## Step 12: Verify Transport and Apply States

```text
EDIT DATABASE 'ORCL_PRIM'
SET STATE='TRANSPORT-ON';

EDIT DATABASE 'ORCL_STBY'
SET STATE='APPLY-ON';
```

## Expected Configuration Output

```text
Configuration - ORCL_DG_CONFIG

  Protection Mode: MaxPerformance

  Members:
    ORCL_PRIM - Primary database
    ORCL_STBY - Physical standby database

  Fast-Start Failover: Disabled

Configuration Status:
SUCCESS
```

This is an illustrative expected output.

## Important Considerations

- Verify Broker static connect identifiers.
- Confirm network and listener configuration.
- Manage redo transport through Broker after enabling it.
- Investigate configuration warnings and errors.
- Fast-Start Failover requires separate configuration.
- Do not perform switchover or failover without validation.

## Project Status

Documented for non-production lab practice.
Live Broker configuration and testing pending.

## Author

Purva Inamdar
Oracle OCA | AWS Certified Cloud Practitioner
