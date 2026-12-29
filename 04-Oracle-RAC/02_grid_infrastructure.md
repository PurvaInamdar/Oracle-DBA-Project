# Oracle 19c Grid Infrastructure Configuration

## Overview

Oracle Grid Infrastructure combines Oracle
Clusterware and Automatic Storage Management
to provide the foundation for Oracle RAC.

This document describes the installation
and configuration workflow for a two-node
Oracle 19c RAC lab.

## Lab Environment

| Component | Value |
|---|---|
| Oracle Version | 19c |
| Operating System | Oracle Linux |
| Number of Nodes | 2 |
| Cluster Name | rac-cluster |
| Node 1 | rac-node1 |
| Node 2 | rac-node2 |
| SCAN Name | rac-scan.example.com |
| SCAN Port | 1521 |
| Grid Owner | grid |
| Database Owner | oracle |
| Grid Home | /u01/app/19.0.0/grid |
| Grid Base | /u01/app/grid |
| Database Home | /u01/app/oracle/product/19.0.0/dbhome_1 |

## Prerequisites

- Two compatible Linux servers
- Supported operating system and kernel
- Required Oracle software packages
- Public and private network interfaces
- Public IP and VIP addresses for each node
- SCAN name configured through DNS
- Shared storage accessible from both nodes
- Time synchronization configured
- SSH equivalence configured
- Appropriate user accounts and permissions
- Oracle Grid Infrastructure installation media
- Sufficient CPU, memory and storage

## Step 1: Verify Operating System

Execute on both nodes.

```bash
cat /etc/os-release
uname -r
lscpu
free -h
df -h
```

Verify compatibility with Oracle installation
requirements and the selected release update.

## Step 2: Configure Operating System Users

Example groups:

- oinstall
- dba
- oper
- asmadmin
- asmdba
- asmoper

Example ownership model:

```text
grid:
  Primary group: oinstall
  Secondary groups: asmadmin, asmdba, asmoper

oracle:
  Primary group: oinstall
  Secondary groups: dba, oper, asmdba
```

Use consistent user and group IDs across nodes.

## Step 3: Create Oracle Directories

Execute on both nodes using authorized root access.

```bash
mkdir -p /u01/app/19.0.0/grid
mkdir -p /u01/app/grid
mkdir -p /u01/app/oraInventory
mkdir -p /u01/app/oracle/product/19.0.0/dbhome_1

chown grid:oinstall /u01/app/19.0.0/grid
chown grid:oinstall /u01/app/grid
chown grid:oinstall /u01/app/oraInventory
chown oracle:oinstall /u01/app/oracle/product/19.0.0/dbhome_1

chmod 775 /u01/app/19.0.0/grid
chmod 775 /u01/app/grid
chmod 775 /u01/app/oraInventory
chmod 775 /u01/app/oracle/product/19.0.0/dbhome_1
```

Confirm parent directory access and installer
prerequisite requirements.

## Step 4: Configure Cluster Networking

| Network | Node 1 | Node 2 |
|---|---|---|
| Public IP | 192.168.1.101 | 192.168.1.102 |
| Private IP | 10.0.0.101 | 10.0.0.102 |
| VIP | 192.168.1.111 | 192.168.1.112 |

Example SCAN IP addresses:

- 192.168.1.121
- 192.168.1.122
- 192.168.1.123

Configure SCAN through DNS.
Reserve VIP and SCAN addresses for Clusterware.
Do not manually assign them to network interfaces.

Verify connectivity:

```bash
hostname
ip addr
ping -c 3 rac-node2
getent hosts rac-scan.example.com
nslookup rac-scan.example.com
```

## Step 5: Verify Time Synchronization

```bash
timedatectl status
chronyc tracking
chronyc sources -v
```

Ensure both cluster nodes use consistent time.

## Step 6: Configure SSH Equivalence

Configure passwordless SSH for the grid user
between both cluster nodes.

Verify connectivity from each node:

```bash
ssh rac-node1 hostname
ssh rac-node2 hostname
```

Never store private SSH keys in GitHub.

## Step 7: Verify Shared Storage

Inspect shared storage on both nodes.

```bash
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT
ls -l /dev/disk/by-id/
```

Use persistent device names and an appropriate
supported ASM disk discovery mechanism.

Verify disks are visible on both nodes and
reserved exclusively for the RAC lab.

## Step 8: Extract Grid Infrastructure Software

Log in as the grid user on node 1.

```bash
cd /u01/app/19.0.0/grid

unzip -q /stage/LINUX.X64_193000_grid_home.zip
```

The installation archive location is illustrative.

Use an appropriate supported Grid release update.

## Step 9: Execute Cluster Verification Utility

From the extracted Grid home:

```bash
./runcluvfy.sh stage -pre crsinst \
-n rac-node1,rac-node2 -verbose
```

Review and resolve prerequisite failures
before continuing.

## Step 10: Launch Grid Infrastructure Installer

As the grid user:

```bash
cd /u01/app/19.0.0/grid
./gridSetup.sh
```

Select:

- Configure Grid Infrastructure for a New Cluster
- Configure an Oracle Standalone Cluster
- Provide cluster name and SCAN information
- Add both RAC nodes
- Configure public and private networks
- Select shared ASM storage
- Configure initial ASM disk group
- Configure OS privilege groups
- Verify installation locations
- Review prerequisite checks

Proceed only after validation.

## Step 11: Execute Root Scripts

Execute the scripts requested by the installer,
using authorized root access and the required
node order.

Example:

```bash
/u01/app/oraInventory/orainstRoot.sh
/u01/app/19.0.0/grid/root.sh
```

Run the inventory script only when requested.

## Step 12: Verify Cluster Installation

As the grid user:

```bash
export GRID_HOME=/u01/app/19.0.0/grid
export PATH=$GRID_HOME/bin:$PATH

crsctl check cluster -all
crsctl status resource -t
olsnodes -n -s
ocrcheck
crsctl query css votedisk
asmcmd lsdg
srvctl status scan_listener
```

## Expected Results

- Clusterware services operational on both nodes
- Oracle Cluster Registry accessible
- Voting files online
- ASM disk groups mounted
- SCAN listeners available
- Cluster resources in expected states

## Important Considerations

- Verify shared disk identities before provisioning.
- Never initialize or overwrite production disks.
- Resolve installation prerequisite failures.
- Do not disable security controls indiscriminately.
- Verify network and storage redundancy.
- Use approved Oracle installation media and patches.

## Project Status

Installation workflow documented for lab practice.
Live Grid Infrastructure installation pending.

## Author

Purva Inamdar
