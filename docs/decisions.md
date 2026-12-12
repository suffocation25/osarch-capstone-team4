# Technical Decision Log

## Decision 1: Virtual Network Topology & Addressing - Host-Only (`192.168.56.0/24`) + NAT (`10.0.2.0/24`)
- **Author:** Kim Amir (`@suffocation25`, Member 3)
- **Considered:**
  1. **Single Standard NAT Adapter:** Gives each VM outbound internet (`10.0.2.0/24`), but isolates guests from each other unless manual port forwarding is maintained for every service.
  2. **Bridged Adapter:** Puts VMs directly on the physical Wi-Fi router, causing IP addresses to change across home, campus, and mobile Wi-Fi networks (and often failing due to university Wi-Fi client isolation).
  3. **Dual-Adapter Host-Only (`192.168.56.0/24`) + NAT (`10.0.2.0/24`):** Adapter 1 (NAT, gateway `10.0.2.1`) handles outbound internet for package installs, while Adapter 2 (Host-Only) provides an isolated studio LAN with static server IP `192.168.56.10` (`lab01-ubuntu`) and Host-Only DHCP client leases `192.168.56.101+` for Windows workstations (`192.168.56.101` on Member 2 lab, `192.168.56.103` on `DESKTOP-DOP72VO`).
- **Chose:** Dual-Adapter **Host-Only (`192.168.56.0/24`) + NAT (`10.0.2.0/24`)** (with fixed static IP `192.168.56.10` for the Linux server and standardized static/parameterized Windows IP target for Milestone 2 cross-node scripts).
- **Why:** Allows all three team members (and the Week 15 swap-test team) to run the exact same server address (`192.168.56.10`) on their own laptops independent of external Wi-Fi, while allowing direct host browser checks (`http://192.168.56.10`).
- **Cost:** `0 KZT` (built into VirtualBox; minor overhead of configuring two NICs per VM and pinning/passing client IP when DHCP assigns `.101` vs `.103`).

## Decision 2: Internal Git and Staging Web Stack - Gitea + Nginx vs GitLab CE vs Bare Git + Apache
- **Author:** Vitalina Shemetova (`@algolot`, Member 1)
- **Considered:**
  1. **GitLab Community Edition (Omnibus):** Full DevOps platform, but requires `4-8 GB RAM` minimum alone, making local multi-VM execution heavy on student laptops.
  2. **Bare Git over SSH + Apache HTTP Server:** Lightweight, but offers no web UI for designers, PMs, or the founder to inspect repositories and branches.
  3. **Gitea (self-hosted single binary) + Nginx:** Lightweight web-based Git service (`~100-150 MB RAM`) paired with Nginx for fast static and reverse-proxy staging sites.
- **Chose:** **Gitea + Nginx** on Ubuntu Server `26.04 LTS` (`lab01-ubuntu`, `192.168.56.10`).
- **Why:** Delivers a clean web Git interface, SSH/HTTP repository access, and fast Nginx staging previews while running smoothly alongside Windows 11 on any team laptop.
- **Cost:** `0 KZT` (open-source MIT-licensed Gitea and BSD-licensed Nginx).

## Decision 3: Windows 11 Workstation OS Baseline & Scoped Firewall Policy
- **Author:** Inzhu Jazylbekova (`@soeoeoeoeoe`, Member 2)
- **Considered:**
  1. Disable Windows Defender Firewall completely on the Windows 11 workstation (Windows 11 Enterprise Evaluation, Build `26300`) so Linux pings and scripts work without blocks.
  2. Keep Windows Defender Firewall enabled and configure explicit inbound rules for ICMPv4 Echo Request and studio LAN management traffic on `192.168.56.0/24`.
- **Chose:** Windows 11 Enterprise Evaluation (`10.0.26300`, Build `26300`) with **Windows Defender Firewall enabled + explicit scoped ICMPv4/LAN rules**.
- **Why:** Matches real enterprise workstation security for designers and developers while allowing bidirectional connectivity checks (`ping -c 4 192.168.56.103` / `192.168.56.101`) and remote automation from `lab01-ubuntu` (`192.168.56.10`).
- **Cost:** `0 KZT` (90-day Microsoft Enterprise Evaluation ISO + native Windows Firewall rules).

## Decision 4: Resolving the Unstated Client Gap - Automated Git Backups & Role-Based Access
- **Author:** Team 4 (Joint Architectural Decision)
- **Client Gap Identified:** Founder Arman T. requested one place for code and a test server to replace Telegram ZIPs, but omitted **backups** (a single disk failure on `lab01-ubuntu` would wipe all studio code) and **role separation** (7 developers push code, 4 designers update assets, while PMs, sales, and the founder only need read/preview access to staging).
- **Considered:**
  1. Single shared folder/account for all 15 employees with manual backups.
  2. Role-based OS/Git groups (`devs`, `designers`, `staff`) provisioned by the onboarding script + automated nightly `cron` backup of Gitea repositories and staging configs with log verification.
- **Chose:** Role-based group permissions during onboarding + scheduled `cron` backup job on `lab01-ubuntu`.
- **Why:** Prevents single-server data loss and protects repositories and staging configurations from accidental changes by non-developer roles.
- **Cost:** `0 KZT` (native Linux groups, SSH keys, and `cron` + local backup directory quota).
