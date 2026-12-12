# Technical Decision Log

## Decision 1: Virtual Network Topology - Host-Only + NAT vs Bridged vs Single NAT
- **Author:** Kim Amir (`@suffocation25`, Member 3)
- **Considered:**
  1. **Single Standard NAT Adapter:** Gives each VM outbound internet (`10.0.2.0/24`), but isolates guests from each other and from the host unless manual port forwarding is maintained for every service.
  2. **Bridged Adapter:** Puts VMs directly on the physical Wi-Fi/LAN router, causing IP addresses to change or fail across university, home, and hotspot Wi-Fi networks (often blocked by campus AP client isolation).
  3. **Dual-Adapter Host-Only (`192.168.56.0/24`) + NAT (`10.0.2.0/24`):** Adapter 1 (NAT, gateway `10.0.2.1`) handles outbound internet for package installs, while Adapter 2 (Host-Only) provides an isolated, static-IP internal studio LAN (`192.168.56.10` for Linux, `192.168.56.101` for Windows).
- **Chose:** Dual-Adapter **Host-Only (`192.168.56.0/24`) + NAT (`10.0.2.0/24`)**.
- **Why:** Cleanly separates internet uplink from internal studio traffic, guarantees predictable fixed IPs (`192.168.56.10` and `192.168.56.101`) during live defence regardless of external Wi-Fi, and lets the host browser verify staging (`http://192.168.56.10`) directly.
- **Cost:** `0 KZT` (built into VirtualBox `7.2.20`; minor configuration overhead of managing two NICs per VM).

## Decision 2: Internal Git and Staging Web Stack - Gitea + Nginx vs GitLab CE vs Bare Git + Apache
- **Author:** Vitalina Shemetova (`@algolot`, Member 1)
- **Considered:**
  1. **GitLab Community Edition (Omnibus):** Full enterprise DevOps suite, but requires `4-8 GB RAM` minimum alone, overloading a single-laptop virtual lab running alongside Windows 11.
  2. **Bare Git over SSH + Apache HTTP Server:** Very lightweight, but lacks a web UI for non-CLI designers/PMs to inspect repositories, branches, and activity.
  3. **Gitea (self-hosted single binary) + Nginx:** Lightweight web-based Git service (`~100-150 MB RAM`) paired with Nginx for fast static/reverse-proxy staging sites.
- **Chose:** **Gitea + Nginx** on Ubuntu Server `26.04 LTS` (`192.168.56.10`).
- **Why:** Provides Pixel Steppe Studio with a clean GitHub-like web interface and SSH/HTTP Git access plus high-performance Nginx staging previews while consuming minimal RAM/CPU on the shared VirtualBox host.
- **Cost:** `0 KZT` (open-source MIT-licensed Gitea and BSD-licensed Nginx).

## Decision 3: Windows Workstation VM Sizing (8 vCPU) & Firewall ICMP/LAN Policy
- **Author:** Inzhu Jazylbekova (`@soeoeoeoeoe`, Member 2)
- **Considered:**
  1. Keep `lab02-windows` at `2 vCPU` with default Windows Firewall settings (which silently drop inbound ICMP echo requests on non-domain networks).
  2. Allocate `8 vCPU` on the host and explicitly allow inbound ICMPv4 / LAN traffic on the `192.168.56.0/24` Host-Only profile while keeping Windows Firewall active.
- **Chose:** `8 vCPU` allocation for `lab02-windows` + explicit Windows Firewall rule allowing ICMPv4 on `192.168.56.0/24` (instead of disabling the firewall completely).
- **Why:** At `2 vCPU` Windows 11 Enterprise hung during boot; raising to `8 vCPU` ensured stable startup, while scoped firewall rules preserve workstation security and allow network health checks from `192.168.56.10`.
- **Cost:** `0 KZT` (shares physical CPU threads on the ASUS TUF F15 host).

## Decision 4: Resolving the Unstated Client Gap - Automated Git Backups & Role-Based Access
- **Author:** Team 4 (Joint Architectural Decision)
- **Client Gap Identified:** Founder Arman T. asked for "one place where the code lives and a test server", replacing Telegram ZIPs, but omitted **backups** (a single disk failure on the Linux server would wipe all active studio projects) and **access separation** (7 developers push code, 4 designers update assets, while PMs/sales/founder only need read/preview access to staging).
- **Considered:**
  1. Single shared account/folder for all 15 employees with manual backups.
  2. Role-based OS/Git groups (`devs`, `designers`, `staff`) provisioned by the onboarding script + automated nightly `cron` backup of Gitea repositories and staging configs with log verification.
- **Chose:** Role-based group permissions during onboarding + scheduled `cron` backup job on Ubuntu Server.
- **Why:** Eliminates single-point-of-failure data loss and prevents accidental staging/repository breakage by non-developer roles.
- **Cost:** `0 KZT` (uses native Linux groups, SSH keys, and `cron` + local backup storage allocation).
