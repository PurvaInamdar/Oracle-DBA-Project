# Oracle Data Guard Architecture

## Overview

Oracle Data Guard provides high availability,
data protection and disaster recovery by
maintaining standby databases synchronized
with a primary database.

## Lab Environment

| Component | Primary | Standby |
|---|---|---|
| Database Version | Oracle 19c | Oracle 19c |
| Hostname | primary-db | standby-db |
| DB_NAME | ORCL | ORCL |
| DB_UNIQUE_NAME | ORCL_PRIM | ORCL_STBY |
| Database Role | PRIMARY | PHYSICAL STANDBY |
| Operating System | Oracle Linux | Oracle Linux |
| Listener Port | 1521 | 1521 |

These are illustrative lab configuration values.

## Architecture Diagram

```mermaid
flowchart LR
    A[Application] --> B[Primary Database]
    B --> C[Online Redo Logs]
    C --> D[Redo Transport Services]
    D --> E[Standby Redo Logs]
    E --> F[Redo Apply Services]
    F --> G[Physical Standby Database]
    H[Data Guard Broker] -.-> B
    H -.-> G
```

## Data Guard Components

### Primary Database

The production database that processes
application transactions in read-write mode.

### Physical Standby Database

A block-level copy of the primary database
maintained through redo apply.

### Redo Transport Services

Transports redo data from the primary
database to the standby database.

Supports synchronous and asynchronous
redo transport.

### Redo Apply Services

Applies received redo to the physical standby
database using managed recovery processes.

### Standby Redo Logs

Receive incoming redo from the primary database.
They support real-time apply.

### Data Guard Broker

Centralized management and monitoring of
Data Guard configurations using DGMGRL.

## Types of Standby Databases

### Physical Standby

Maintains a block-level copy using Redo Apply.

### Logical Standby

Maintains logical data consistency using SQL Apply.

### Snapshot Standby

Allows temporary read-write operations for testing.
Local changes are discarded when it is converted
back to a physical standby.

## Data Guard Protection Modes

| Protection Mode | Transport | Data Protection |
|---|---|---|
| Maximum Performance | ASYNC | Possible data loss |
| Maximum Availability | SYNC | Zero data loss under synchronized conditions |
| Maximum Protection | SYNC | Zero data loss under required configuration |

## Role Transition

### Switchover

A planned role reversal between primary and
standby databases, typically without data loss.

### Failover

An unplanned role transition when the primary
database becomes unavailable.

Potential data loss depends on the protection
mode and available redo.

## Important Monitoring Metrics

- Transport Lag
- Apply Lag
- Archive Log Gap
- Database Role
- Database Open Mode
- Protection Mode
- Switchover Status

## Recovery Objectives

- RPO: Maximum acceptable data loss.
- RTO: Maximum acceptable recovery time.

## Project Status

Architecture documented for lab practice.
Configuration and live testing pending.

## Author

Purva Inamdar
Oracle OCA | AWS Certified Cloud Practitioner
