# Technical Decision Log

## Decision 1: Virtual Network Architecture - NAT Network (`LabNet`) vs Host-Only + NAT vs Bridged
- **Considered:**
  1. **Host-Only + NAT (dual-NIC setup):** Host-Only adapter for private VM-to-VM traffic plus a second NAT adapter per VM for internet access.
  2. **Bridged Adapter:** Connects VMs directly to the physical Wi-Fi/LAN router.
  3. **VirtualBox NAT Network (`LabNet`, `10.0.2.0/24`):** Single virtual network providing internal VM-to-VM routing/switching on `10.0.2.0/24` and shared outbound NAT internet access.
- **Chose:** VirtualBox NAT Network `LabNet` (`10.0.2.0/24`) (evaluating and simplifying the dual-adapter Host-Only + NAT pattern).
- **Why:** Achieves the exact same isolation + internet capability as `Host-Only + NAT` while requiring only a single network interface per VM, avoiding split-routing issues between two gateways, and keeping IP addressing (`10.0.2.0/24`) completely independent of campus or home Wi-Fi networks during live defence and the Week 15 swap test.
- **Cost:** `0 KZT` (native VirtualBox `7.2.20` feature; trade-off: requires port-forwarding rules if host-to-guest SSH/HTTP access is needed directly from the host browser).

## Decision 2: Compute Allocation for Windows Node (`lab02-windows`) on Single Laptop Host
- **Considered:**
  1. Minimal `2 vCPU` allocation for `lab02-windows` to conserve host CPU cores.
  2. Intermediate `4 vCPU` allocation.
  3. `8 vCPU` allocation on the ASUS TUF F15 host alongside lightweight Ubuntu Server (`KimAmirOSA25`).
- **Chose:** `8 vCPU` for `lab02-windows`.
- **Why:** At `2 vCPU`, Windows 11 Enterprise failed to complete boot reliably; stepping through `4 vCPU` to `8 vCPU` eliminated boot hangs and guaranteed smooth PowerShell automation execution while Ubuntu Server runs headless with minimal CPU overhead.
- **Cost:** `0 KZT` (uses existing ASUS TUF F15 CPU threads; trade-off: higher host CPU utilization and fan load when both VMs run simultaneously).

## Decision 3: Addressing the Client Gap - Repository Backups & Role-Based Access Control
- **Context (Unstated Client Gap):** Pixel Steppe Studio requested a single place for code (Git) and a test web server (staging), but failed to mention **backups of the Git server** (if the Linux disk fails, all studio source code is lost) and **role separation** (designers, PMs, and sales need access to view staging/assets without accidentally pushing to or deleting core Git repositories).
- **Considered:**
  1. Flat shared access for all 15 employees with manual ad-hoc backups.
  2. Role-based OS groups (`devs`, `designers`, `staff`) integrated into onboarding + automated scheduled backups of Git repositories and staging configs with logged verification.
- **Chose:** Role-based groups during onboarding + automated scheduled Git/staging backup job on the Linux node.
- **Why:** Directly protects the studio against single-server data loss and accidental repository corruption while keeping staging previews accessible to non-developer staff.
- **Cost:** `0 KZT` (implemented with native Linux groups, permissions, and `cron` / `systemd` timer scripts + dedicated disk space for backup archives).
