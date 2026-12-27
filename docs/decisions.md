# Technical Decision Log

## Decision 1: Virtual Network Topology & Addressing - Host-Only (`192.168.56.0/24`) + NAT (`10.0.2.0/24`)
- **Author:** Vitalina Shemetova (`@algolot`, Member 3)
- **Considered:**
  1. **Single Standard NAT Adapter:** Outbound internet works, but guests are isolated from each other without manual port forwarding.
  2. **Bridged Adapter:** Exposes VMs to physical Wi-Fi routers; IPs change across networks and university AP client isolation blocks VM-to-VM traffic.
  3. **Dual-Adapter Host-Only (`192.168.56.0/24`) + NAT (`10.0.2.0/24`):** Adapter 1 (NAT) handles internet packages; Adapter 2 (Host-Only) provides an isolated studio LAN with static Linux server IP `192.168.56.10` and Windows DHCP leases `192.168.56.101+`.
- **Chose:** Dual-Adapter **Host-Only (`192.168.56.0/24`) + NAT (`10.0.2.0/24`)**.
- **Why:** Keeps server IP `192.168.56.10` portable across all team laptops and the Week 15 swap test independent of external Wi-Fi.
- **Cost:** `0 KZT` (native VirtualBox networking).

## Decision 2: Internal Git and Staging Web Stack - Gitea + Nginx vs GitLab CE vs Bare Git + Apache
- **Author:** Kim Amir (`@suffocation25`, Member 1)
- **Considered:**
  1. **GitLab Community Edition:** Requires `4-8 GB RAM` alone, overloading laptops running two VMs simultaneously.
  2. **Bare Git over SSH + Apache:** Lightweight, but lacks a web UI for designers, PMs, and the founder to browse repositories.
  3. **Gitea + Nginx:** Lightweight self-hosted Git web service (`~100-150 MB RAM`) paired with Nginx for fast staging previews.
- **Chose:** **Gitea + Nginx** on Ubuntu Server `26.04 LTS` (`192.168.56.10`).
- **Why:** Provides full web Git UI, SSH/HTTP repo access, and fast staging previews within modest VM RAM limits.
- **Cost:** `0 KZT` (open-source MIT and BSD licenses).

## Decision 3: Windows 11 Workstation OS Baseline & Scoped Firewall Policy
- **Author:** Inzhu Jazylbekova (`@soeoeoeoeoe`, Member 2)
- **Considered:**
  1. Disable Windows Defender Firewall completely on Windows 11 Enterprise Evaluation (`Build 26300`).
  2. Keep Windows Defender Firewall enabled and add explicit inbound rules for ICMPv4 Echo Request and OpenSSH (TCP 22) on the Host-Only LAN.
- **Chose:** Windows 11 Enterprise Evaluation (`Build 26300`) with **Firewall enabled + scoped ICMPv4 and OpenSSH rules**.
- **Why:** Preserves workstation security while permitting health checks and cross-node SSH automation from `192.168.56.10`.
- **Cost:** `0 KZT` (Microsoft Evaluation ISO + built-in firewall).

## Decision 4: Resolving the Unstated Client Gap - Automated Git Backups & Role-Based Access
- **Author:** Team 4 (Joint Architectural Decision)
- **Client Gap Identified:** Founder Arman T. requested centralized Git and a staging server, but omitted **server backups** and **role-based access separation** among 7 developers, 4 designers, and 4 management/sales staff.
- **Considered:**
  1. Flat shared account/folder for all 15 employees with manual backups.
  2. Role-based groups (`devs`, `designers`, `staff`) created during onboarding (`chmod 2775` / NTFS Modify ACLs) + scheduled nightly `cron` backup of Git repositories and staging configs.
- **Chose:** Role-based groups (`devs`, `designers`, `staff`) in onboarding + automated nightly `cron` backup job.
- **Why:** Protects studio code against disk failure and prevents accidental changes by non-developer roles.
- **Cost:** `0 KZT` (native OS groups, ACLs, and `cron` + backup storage allocation detailed in `docs/hardware-standard.md`).

## Decision 5: Cross-Node Onboarding Transport & Idempotency - OpenSSH vs WinRM vs Manual Dual Run
- **Author:** Kim Amir (`@suffocation25`, Member 1)
- **Considered:**
  1. **Manual Dual Execution:** Run a Bash script on Ubuntu and manually type a second PowerShell command on Windows (violates the single-command requirement and risks human drift).
  2. **WinRM / PowerShell Remoting (`pwsh` on Linux -> WinRM on Windows):** Requires installing PowerShell 7 on Ubuntu and configuring WSMan/HTTPS listeners or TrustedHosts on Windows.
  3. **OpenSSH (`ssh` + `scp` over TCP 22 on both Ubuntu and Windows 11) invoking native OS scripts:** Orchestrator executes local node script and triggers the peer node script over OpenSSH, using `getent`/`id` checks on Linux and `SID`-based `LocalAccounts`/`Set-Acl` checks on Windows.
- **Chose:** **OpenSSH cross-node orchestration + native Bash (`onboard-linux.sh`) and PowerShell (`onboard-windows.ps1`) scripts**.
- **Why:** OpenSSH is built into both Ubuntu Server `26.04` and Windows 11 (`OpenSSH.Server`), uses one protocol (TCP 22) for both onboarding and inventory, and `SID`-based checks avoid Russian/English locale errors when re-running the command.
- **Cost:** `0 KZT` (built-in OpenSSH components on Ubuntu and Windows 11).

## Decision 6: Workstation Hardware by Role
- **Author:** Vitalina Shemetova (`@algolot`, Member 3)
- **Considered:** Using the [hardware standard](hardware-standard.md) prices dated 27 December 2026, compare towers alone to isolate the hardware cost.
  1. **15 A towers** (i5-14400, 16 GB, 512 GB SSD) cost `5,437,350 KZT`. This is the cheapest fleet, but large layered design files and concurrent applications compete for 16 GB of RAM.
  2. **15 B towers** (i5-14400, 32 GB, 1 TB SSD, RTX 3050) cost `9,005,850 KZT`. A single configuration simplifies replacements but gives every desk a dedicated GPU.
  3. **11 A and 4 B towers** cost `6,388,950 KZT`.
- **Chose:** Plan for A at seven developer desks and four office desks, and B at the four Windows design desks.
- **Why:** Developers use editors, browsers and local services. Managers, sales and the founder mostly review builds and documents. Designers have the strongest case for extra memory, asset storage and GPU acceleration. Test a large design file and the heaviest developer build before ordering. If developers experience sustained swapping, quote a RAM upgrade separately.
- **Cost:** The mixed fleet costs `951,600 KZT` more than all A and saves `2,616,900 KZT` against all B. The server is accounted for separately in Decision 8.

## Decision 7: Desktop OS and Licence Budget
- **Author:** Vitalina Shemetova (`@algolot`, Member 3)
- **Considered:**
  1. **Windows 11 Pro on all 15 desks** simplifies desktop support and costs `1,544,850 KZT` for OEM licences.
  2. **Ubuntu Desktop LTS for seven developers and Windows 11 Pro for eight other employees** costs `823,920 KZT` for eight OEM licences and requires support for two desktop systems.
- **Chose:** Budget for the mixed deployment, subject to checking developer tools and build dependencies on Ubuntu. Keep Windows for four designers, two project managers, sales and the founder.
- **Why:** A shared Linux toolchain lets developers reproduce issues from the Ubuntu staging host. Windows preserves the design team's current workflow. Decision 3 covers the evaluation VM only. For the studio, order each OEM licence with its PC.
- **Cost:** Seven fewer licences save `720,930 KZT`. With the towers from Decision 6 and 15 monitor and keyboard/mouse sets at `60,490 KZT` per desk, the complete workstation budget is `8,120,220 KZT`.

## Decision 8: Storage for Gitea and Staging Backups
- **Author:** Vitalina Shemetova (`@algolot`, Member 3)
- **Considered:**
  1. **Copies on the server's internal SSD** add `0 KZT` but a failed drive would destroy both the repositories and their local copies.
  2. **One external 1 TB Transcend ESD380C** adds `62,390 KZT` and keeps a separate copy if the internal SSD fails.
  3. **Two identical external SSDs in rotation** add `124,780 KZT` and allow one copy to stay offline. Someone must rotate the drives and check backup freshness.
- **Chose:** Include one external SSD in the initial budget for the scheduled job planned in Decision 4. Add an off-site copy before production use.
- **Why:** All 15 desks depend on one Ubuntu host for Gitea and Nginx. A separate drive allows recovery after internal disk failure, although service stays offline during restoration. A connected drive remains exposed to damage affecting the whole host. Before rollout, restore a repository, the Gitea database and configuration, and the Nginx staging configuration on a test host.
- **Cost:** A dedicated A tower (`362,490 KZT`), one backup drive (`62,390 KZT`) and a 24-port switch (`52,990 KZT`) total `477,870 KZT`. Fifteen desks, one server and one router uplink use 17 ports. The seven spare ports allow expansion.
- **Total proposed purchase:** `8,120,220 + 477,870 = 8,598,090 KZT`. The [hardware standard](hardware-standard.md) lists vendor links, quantities and exclusions. Off-site storage is outside this estimate.

## Decision (Member 1): Scheduled Cron Backup, Staging Cleanup & Systemd Auto-Recovery
- **Author:** Kim Amir (`@suffocation25`, Member 1 - Linux & Core Services)
- **Considered:**
  1. Manual tar backups before major releases with no automatic service restart.
  2. Heavy external backup agent (Bacula / Borg server) requiring extra daemons and RAM.
  3. Native `/etc/cron.d/pixelsteppe-backup` running `backup-git-staging.sh` daily at `02:00` (archiving `/var/lib/gitea`, `/etc/gitea`, `/var/www/staging` with 7-day rotation and 3-day staging temp cleanup) paired with `systemd` `Restart=always` on `gitea.service`.
- **Chose:** Native **`cron` nightly backup + staging cleanup script** with timestamped logging (`/var/log/pixelsteppe-backup.log`) and **`systemd` auto-restart**.
- **Why:** Protects all studio Git repositories and staging configs automatically with near-zero idle RAM overhead and provides deterministic archive recovery for Runbook 01.
- **Cost:** `0 KZT` (uses built-in Ubuntu `cron`, `tar`, `find`, and `systemd`).
