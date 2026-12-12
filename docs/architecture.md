# Network & System Architecture - Pixel Steppe Studio (Variant 2)

## 1. Studio Target Topology (15 Workstations -> Central Linux Server)
Pixel Steppe Studio has 15 employees: 7 web developers, 4 designers (on Windows), 2 project managers, 1 sales manager, and 1 founder. All desks connect to the internal studio LAN (`192.168.56.0/24`) to reach the central Ubuntu Server (`192.168.56.10`):
- **Internal Git Server (Gitea):** Centralized code hosting and SSH/HTTP repository access for developers and designers.
- **Staging Web Server (Nginx):** Internal preview environment reachable via browser from every workstation (developers, designers, PMs, sales, and founder).

```text
[ 7x Web Devs ]    [ 4x Designers (Win 11) ]    [ 2x PM / 1x Sales / 1x Founder ]
       \                      |                                 /
        +---------------------+--------------------------------+
                              |
            [ Internal Studio LAN: 192.168.56.0/24 ]
                              |
              +-------------------------------+
              | ubuntu-server (192.168.56.10) |
              | - Internal Git Server (Gitea) |
              | - Staging Web Server (Nginx)  |
              +-------------------------------+
```

## 2. Portable Virtual Lab Implementation (VirtualBox - Host-Only + NAT)
Every team member runs a standardized local VirtualBox lab on their own laptop so scripts, configs, and runbooks behave identically across machines and during the Week 15 swap test:
- **Hypervisor:** Oracle VirtualBox (local portable lab per team laptop)
- **Dual-Network Design:**
  1. **Host-Only Network (`192.168.56.0/24`, mask `255.255.255.0`, no default gateway):** Dedicated private LAN for east-west traffic between the Windows workstation (`192.168.56.103`) and the Ubuntu server (`192.168.56.10`), plus direct browser/SSH verification from the host laptop.
  2. **NAT Interface (`10.0.2.0/24`, mask `255.255.255.0`, gateway `10.0.2.1`):** Outbound internet access for OS updates, `apt` packages, and tooling without exposing internal services to external Wi-Fi networks.

| Standardized Node | Role & Owner | OS / Version | Adapter 1 (NAT - Internet) | Adapter 2 (Host-Only - Studio LAN) | Configuration Notes |
| --- | --- | --- | --- | --- | --- |
| `ubuntu-server` | Central Server (Member 1) | Ubuntu Server `26.04 LTS` | `10.0.2.0/24` (GW `10.0.2.1`) | **`192.168.56.10/24`** | Hosts internal Git (Gitea) & Staging (Nginx) |
| `win11-workstation` | Staff PC (Member 2) | Microsoft Windows 11 Enterprise Evaluation (`10.0.26300`, Build `26300`) | `10.0.2.3/24` (GW `10.0.2.1`) | **`192.168.56.103/24`** (`Ethernet 2`) | Standalone Workstation; ICMPv4 allowed on Host-Only LAN |

```text
+---------------------------------------------------------------------------+
| Team Member Laptop (Portable VirtualBox Environment)                      |
|                                                                           |
|    [ Outbound Internet via VirtualBox NAT: 10.0.2.0/24, GW 10.0.2.1 ]     |
|                 ^                                       ^                 |
|                 | Adapter 1 (NAT)                       | Ethernet (NAT)  |
|                 |                                       | IP: 10.0.2.3    |
|   +-------------------------------+     +-------------------------------+ |
|   | Linux Node: ubuntu-server     |     | Win Node: win11-workstation   | |
|   | Ubuntu Server 26.04 LTS       |     | Win 11 Enterprise Build 26300 | |
|   | Role: Git + Staging Server    |     | Role: Staff Workstation       | |
|   +-------------------------------+     +-------------------------------+ |
|                 | Adapter 2                             | Ethernet 2      |
|                 | IP: 192.168.56.10                     | IP: 192.168.56.103
|                 v                                       v                 |
|    [========= Host-Only Studio LAN: 192.168.56.0/24 (ICMP OK) =========]  |
+---------------------------------------------------------------------------+
```

## 3. Milestone 1 Connectivity Verification
- **Windows -> Linux (`ping 192.168.56.10`):** 4 packets sent, 4 received, `0% loss`, TTL=64 (`evidence/screenshots/pingwindows.png`).
- **Linux -> Windows (`ping -c 4 192.168.56.103`):** 4 packets transmitted, 4 received, `0% packet loss`, TTL=128 (`evidence/screenshots/pingubuntu.png`).

### Windows to Linux Ping (`192.168.56.10`)
![Windows to Linux Ping](../evidence/screenshots/pingwindows.png)

### Linux to Windows Ping (`192.168.56.103`)
![Linux to Windows Ping](../evidence/screenshots/pingubuntu.png)
