# Oracle RAC Architecture

## Overview

Oracle Real Application Clusters (RAC) allows
multiple Oracle database instances running on
different servers to access a single shared database.

Oracle RAC provides high availability, workload
distribution and horizontal scalability.

## Lab Environment

| Component | Node 1 | Node 2 |
|---|---|---|
| Hostname | rac-node1 | rac-node2 |
| Instance Name | RACDB1 | RACDB2 |
| DB_NAME | RACDB | RACDB |
| DB_UNIQUE_NAME | RACDB | RACDB |
| Public IP | 192.168.1.101 | 192.168.1.102 |
| Private IP | 10.0.0.101 | 10.0.0.102 |
| Virtual IP | 192.168.1.111 | 192.168.1.112 |
| Oracle Version | 19c | 19c |
| Storage | Shared ASM | Shared ASM |

SCAN Name: rac-scan.example.com

All network addresses and hostnames are
illustrative lab values.

## Architecture Diagram

```mermaid
flowchart TD
    A[Client Applications] --> B[SCAN Listeners]
    B --> C[Node 1 Local Listener]
    B --> D[Node 2 Local Listener]
    C --> E[RACDB1 Instance]
    D --> F[RACDB2 Instance]
    E <-->|Cache Fusion| F
    E --> G[Shared ASM Storage]
    F --> G
    G --> H[Datafiles]
    G --> I[Control Files]
    G --> J[Redo Logs]
```

## Oracle RAC Components

### Cluster Nodes

Independent servers participating in the RAC cluster.
Each node may run a separate database instance.

### Database Instances

Each RAC instance has its own SGA, PGA,
background processes, redo thread and
normally a dedicated undo tablespace.

All instances access the same database.

### Oracle Grid Infrastructure

Grid Infrastructure provides Oracle Clusterware
and Automatic Storage Management.

It manages cluster membership, shared storage
and database resource availability.

### Oracle Clusterware

Manages cluster resources, node membership,
database services, resource dependencies
and failover operations.

### Oracle Cluster Registry (OCR)

Stores cluster configuration information,
resource definitions and dependencies.

### Voting Files

Help determine cluster membership and quorum.
They support node eviction decisions and
help prevent split-brain conditions.

### Automatic Storage Management (ASM)

Provides storage management for Oracle database
files through ASM disk groups.

Common disk groups:

- +DATA: Database storage
- +FRA: Fast Recovery Area

### SCAN

Single Client Access Name provides a common
connection endpoint for the RAC cluster.

SCAN listeners redirect clients to appropriate
local listeners based on service availability
and workload information.

### Virtual IP (VIP)

Provides node-specific virtual network addressing
and supports faster client connection failure
detection when a node becomes unavailable.

### Private Interconnect

A dedicated private network used for cluster
communication and Cache Fusion traffic.

## Cache Fusion

Cache Fusion allows RAC instances to transfer
database blocks directly between their buffer
caches through the private interconnect.

It reduces the need to read modified blocks
from disk during inter-instance access.

## Global Cache Service (GCS)

Coordinates database block access and cache
coherency across RAC instances.

## Global Enqueue Service (GES)

Coordinates global locks and enqueue resources
across RAC instances.

## Important Background Processes

| Process | Description |
|---|---|
| LMS | Global cache block transfer and messaging |
| LMD | Global enqueue resource management |
| LMON | Global resource monitoring and reconfiguration |
| LCK | Instance enqueue and resource management |
| DIAG | Diagnostic information collection |

## RAC High Availability

When one RAC instance fails, surviving
instances can continue accessing the shared
database.

Clusterware manages eligible resource and
service relocation.

Application continuity depends on client,
service and failover configuration.

## RAC Scalability

Additional cluster nodes can distribute
database workloads across multiple instances.

Scalability depends on workload characteristics,
shared storage performance and interconnect
capacity.

## Project Status

Architecture documented for lab practice.
Grid Infrastructure configuration and live
testing pending.

## Author

Purva Inamdar
Oracle OCA | AWS Certified Cloud Practitioner
