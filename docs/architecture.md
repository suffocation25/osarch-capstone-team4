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
              | Ubuntu Server (192.168.56.10) |
              | - Internal Git Server (Gitea) |
              | - Staging Web Server (Nginx)  |
              +-------------------------------+
```

## 2. Virtual Lab Implementation (VirtualBox 7.2.20 - Host-Only + NAT)
- **Physical Host:** ASUS TUF F15 FX507ZV4 (Windows 11)
- **Hypervisor:** Oracle VirtualBox `7.2.20`
- **Dual-Network Design:**
  1. **Host-Only Network (`192.168.56.0/24`, mask `255.255.255.0`, no default gateway):** Dedicated private LAN for east-west traffic between the Windows workstation (`192.168.56.101`) and the Ubuntu server (`192.168.56.10`), plus direct browser/SSH testing from the host.
  2. **NAT Interface (`10.0.2.0/24`, mask `255.255.255.0`, gateway `10.0.2.1`):** Outbound internet access for OS updates, `apt` packages, and tooling without exposing internal services to external networks.

| Node | Owner | OS / Version | Adapter 1 (NAT - Internet) | Adapter 2 (Host-Only - Studio LAN) | Notes |
| --- | --- | --- | --- | --- | --- |
| `KimAmirOSA25` (user `amir`) | Member 1 | Ubuntu Server `26.04 LTS` | `10.0.2.0/24` (GW `10.0.2.1`) | **`192.168.56.10/24`** | Hosts internal Git (Gitea) & Staging (Nginx) |
| `lab02-windows` | Member 2 | Windows 11 Enterprise (Eval) | `10.0.2.3/24` (GW `10.0.2.1`) | **`192.168.56.101/24`** (`Ethernet 2`) | 8 vCPU allocated; ICMP allowed in Windows Firewall |

```text
+-------------------------------------------------------------------------+
| Physical Host: ASUS TUF F15 FX507ZV4 (Windows 11) - VirtualBox 7.2.20   |
|                                                                         |
|   [ Outbound Internet via VirtualBox NAT: 10.0.2.0/24, GW 10.0.2.1 ]    |
|                 ^                                     ^                 |
|                 | Adapter 1 (NAT)                     | Ethernet (NAT)  |
|                 |                                     | IP: 10.0.2.3    |
|   +-----------------------------+       +-----------------------------+ |
|   | Linux Node: KimAmirOSA25    |       | Windows Node: lab02-windows | |
|   | Ubuntu Server 26.04 LTS     |       | Windows 11 Enterprise (8C)  | |
|   | Role: Git + Staging Server  |       | Role: Staff Workstation     | |
|   +-----------------------------+       +-----------------------------+ |
|                 | Adapter 2                           | Ethernet 2      |
|                 | IP: 192.168.56.10                   | IP: 192.168.56.101
|                 v                                     v                 |
|   [========= Host-Only Studio LAN: 192.168.56.0/24 (ICMP OK) =========] |
+-------------------------------------------------------------------------+
```

## 3. Milestone 1 Connectivity Verification
- **Linux -> Windows:** `ping 192.168.56.101` from `KimAmirOSA25` (`192.168.56.10`) succeeds after enabling ICMPv4 Echo Request in Windows Defender Firewall.
- **Windows -> Linux:** `ping 192.168.56.10` from `lab02-windows` (`192.168.56.101`) succeeds over the Host-Only LAN.
- Both screenshots are stored in `evidence/screenshots/`.
