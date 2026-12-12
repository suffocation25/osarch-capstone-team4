# Network & System Architecture - Pixel Steppe Studio (Variant 2)

## 1. Studio Target Topology (15 Workstations -> Central Linux Server)
Pixel Steppe Studio employs 15 people (7 web developers, 4 designers on Windows, 2 project managers, 1 sales, 1 founder). All workstations connect through the internal studio LAN (`10.0.2.0/24`) to a central Linux server providing:
- **Internal Git Server** - replaces ad-hoc ZIP sharing in Telegram with centralized version control.
- **Staging Web Server** - allows PMs, designers, sales, founder, and clients to preview sites on the LAN before production release.

```text
[ 7x Web Devs ]    [ 4x Designers (Win 11) ]    [ 2x PM / 1x Sales / 1x Founder ]
       \                      |                                 /
        +---------------------+--------------------------------+
                              |
                 [ Studio LAN: 10.0.2.0/24 ]
                              |
              +-------------------------------+
              | Linux Server (KimAmirOSA25)   |
              | - Internal Git Server         |
              | - Staging Web Server          |
              +-------------------------------+
```

## 2. Virtual Lab Implementation (VirtualBox 7.2.20)
- **Physical Host:** ASUS TUF F15 FX507ZV4 (Windows 11)
- **Hypervisor:** Oracle VirtualBox `7.2.20`
- **Virtual Network:** NAT Network `LabNet` (`10.0.2.0/24`) - enables direct L2/L3 connectivity between guest nodes while providing outbound NAT internet access for package installation.

| Node | Role | OS / Version | Subnet & IPv4 | Hardware / Notes |
| --- | --- | --- | --- | --- |
| `KimAmirOSA25` (user `amir`) | Central Linux Server (Git + Staging) | Ubuntu Server `26.04.1 LTS` | `LabNet` (`10.0.2.0/24`), DHCP/Static in `10.0.2.0/24` | VirtualBox Linux guest |
| `lab02-windows` | Staff Windows Workstation | Windows 11 Enterprise (Evaluation) | `LabNet` (`10.0.2.0/24`), IP: `10.0.2.4` | 8 vCPU allocated (scaled 2 -> 4 -> 8 vCPU for boot stability) |

```text
+-------------------------------------------------------------------+
| Physical Host: ASUS TUF F15 FX507ZV4 (Windows 11)                 |
| Hypervisor: Oracle VirtualBox 7.2.20                              |
|                                                                   |
|  +-------------------------------------------------------------+  |
|  | VirtualBox NAT Network: LabNet (10.0.2.0/24)                |  |
|  |                                                             |  |
|  |   +---------------------------+     +---------------------+ |  |
|  |   | KimAmirOSA25 (Linux)      |<--->| lab02-windows       | |  |
|  |   | Ubuntu Server 26.04.1 LTS | ICMP| Win 11 Enterprise   | |  |
|  |   | Subnet: 10.0.2.0/24       | ping| IP: 10.0.2.4        | |  |
|  |   | Role: Git + Staging       |     | Role: Staff PC (8C) | |  |
|  |   +---------------------------+     +---------------------+ |  |
|  +-------------------------------------------------------------+  |
+-------------------------------------------------------------------+
```

## 3. Milestone 1 Connectivity Verification
- Bidirectional ICMP `ping` between `KimAmirOSA25` and `lab02-windows` (`10.0.2.4`) inside `LabNet` (`10.0.2.0/24`) succeeds.
- Verification screenshots / outputs are stored under `evidence/screenshots/`.
