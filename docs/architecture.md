# Network & System Architecture - Pixel Steppe Studio (Variant 2)

## 1. Studio Target Topology (15 Workstations -> Central Linux Server)
Pixel Steppe Studio has 15 employees: 7 web developers, 4 designers (on Windows), 2 project managers, 1 sales manager, and 1 founder. All desks connect to the internal studio LAN (`192.168.56.0/24`) to reach the central Ubuntu Server (`lab01-ubuntu`, `192.168.56.10`):
- **Internal Git Server (Gitea):** Centralized code hosting and SSH/HTTP repository access for developers and designers.
- **Staging Web Server (Nginx):** Internal preview environment reachable via browser from every workstation.

```text
[ 7x Web Devs ]    [ 4x Designers (Win 11) ]    [ 2x PM / 1x Sales / 1x Founder ]
       \                      |                                 /
        +---------------------+--------------------------------+
                              |
            [ Internal Studio LAN: 192.168.56.0/24 ]
                              |
              +-------------------------------+
              | lab01-ubuntu (192.168.56.10)  |
              | - Internal Git Server (Gitea) |
              | - Staging Web Server (Nginx)  |
              +-------------------------------+
```

## 2. Portable Virtual Lab Implementation (VirtualBox - Host-Only + NAT)
Every team member reproduces the standardized VirtualBox lab locally on their own laptop:
- **Host-Only Network (`192.168.56.0/24`, mask `255.255.255.0`, no default gateway):** Private LAN for east-west traffic (ICMP, SSH port 22, Gitea, Nginx) between the Ubuntu server (`192.168.56.10`) and Windows 11 workstations (`192.168.56.101+` via Host-Only DHCP).
- **NAT Interface (`10.0.2.0/24`, gateway `10.0.2.1`):** Outbound internet access for OS and package installation.

| Node / Hostname | Role & Lead | OS / Version | Adapter 1 (NAT) | Adapter 2 (Host-Only LAN) | Notes |
| --- | --- | --- | --- | --- | --- |
| `lab01-ubuntu` | Central Server (Member 1 - Kim Amir) | Ubuntu Server `26.04 LTS` | `10.0.2.0/24` (GW `10.0.2.1`) | **`192.168.56.10/24`** (Static) | Gitea, Nginx, OpenSSH, `/srv/pixelsteppe` |
| `DESKTOP-DOP72VO` / `win11-workstation` | Staff PC (Member 2 - Inzhu Jazylbekova) | Windows 11 Enterprise Eval (`Build 26300`) | `10.0.2.3/24` (GW `10.0.2.1`) | **`192.168.56.103/24`** / **`192.168.56.101/24`** | ICMPv4 + OpenSSH Server on Host-Only LAN, `C:\PixelSteppe` |

```text
+-----------------------------------------------------------------------------+
| Team Member Laptop (Portable VirtualBox Environment)                        |
|                                                                             |
|     [ Outbound Internet via VirtualBox NAT: 10.0.2.0/24, GW 10.0.2.1 ]      |
|                 ^                                         ^                 |
|                 | Adapter 1 (NAT)                         | Ethernet (NAT)  |
|                 |                                         | IP: 10.0.2.3    |
|   +-------------------------------+     +---------------------------------+ |
|   | Linux Node: lab01-ubuntu      |     | Win Node: DESKTOP-DOP72VO       | |
|   | Ubuntu Server 26.04 LTS       |     | Win 11 Enterprise Build 26300   | |
|   | Lead: Member 1 (Amir)         |     | Lead: Member 2 (Inzhu)          | |
|   +-------------------------------+     +---------------------------------+ |
|                 | Adapter 2 (Static)                      | Ethernet 2      |
|                 | IP: 192.168.56.10                       | IP: .56.103/.101|
|                 v                                         v                 |
|     [===== Host-Only Studio LAN: 192.168.56.0/24 (ICMPv4 + SSH 22) =====]   |
+-----------------------------------------------------------------------------+
```

## 3. Milestone 1 Connectivity Verification (QA by Member 3 - Vitalina Shemetova)
- **Windows -> Linux (`ping 192.168.56.10` from `DESKTOP-DOP72VO`):** 4 packets sent, 4 received, `0% loss`, TTL=64 (`evidence/screenshots/pingwindows.png`).
- **Linux -> Windows (`ping -c 4 192.168.56.103` from `vita@lab01-ubuntu`):** 4 packets transmitted, 4 received, `0% packet loss`, TTL=128 (`evidence/screenshots/pingubuntu.png`).

### Windows (`DESKTOP-DOP72VO`, `192.168.56.103`) -> Linux (`lab01-ubuntu`, `192.168.56.10`)
![Windows to Linux Ping](../evidence/screenshots/pingwindows.png)

### Linux (`vita@lab01-ubuntu`, `192.168.56.10`) -> Windows (`DESKTOP-DOP72VO`, `192.168.56.103`)
![Linux to Windows Ping](../evidence/screenshots/pingubuntu.png)
