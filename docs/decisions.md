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
