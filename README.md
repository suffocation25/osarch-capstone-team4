# osarch-capstone-team4 - Pixel Steppe Studio (Variant 2)

Capstone project repository for **Variant 2: Pixel Steppe Studio** (15 staff: 7 web developers, 4 designers, 2 project managers, 1 sales, 1 founder).

## Team & Roles
- **Kim Amir** (`@suffocation25`) - **Member 1: Linux, Core Services & Onboarding Lead**
  - Ubuntu Server `26.04 LTS` node setup (`192.168.56.10`), internal Git server (Gitea) and staging web server (Nginx).
  - **Cross-Node Onboarding (`scripts/`):** Idempotent single-command employee provisioning across Linux (Bash) and Windows (PowerShell) creating accounts, role groups (`devs`, `designers`, `staff`), and folders.
  - Scheduled job (`cron` Git backup / staging cleanup) and Linux service failure runbook (Milestone 3).
- **Inzhu Jazylbekova** (`@soeoeoeoeoe`) - **Member 2: Windows, Connectivity & Inventory Lead**
  - Windows 11 Enterprise Evaluation (`Build 26300`) workstation setup (`192.168.56.101` / `192.168.56.103`), Windows Firewall ICMPv4 & OpenSSH Server configuration, passwordless SSH key integration.
  - **Inventory Automation (`scripts/`):** Multi-node hardware and OS inventory (CPU, RAM, disk, OS) merged into a unified CSV report.
  - Windows connectivity/access failure runbook (Milestone 3).
- **Vitalina Shemetova** (`@algolot`) - **Member 3: Network, Architecture, Hardware Standard & Docs/QA Lead**
  - Studio 15-workstation LAN topology (`docs/architecture.md`), KZT hardware procurement standard from Kazakh vendors (`docs/hardware-standard.md`), and technical decision log (`docs/decisions.md`).
  - Cross-testing automation scripts (idempotency and CSV verification) and maintaining `BUILD-LOG.md`.
  - Clean-machine rebuild guide (`evidence/deployment-walkthrough.md`), network/disk runbook, and Week 15 swap-test coordination (Milestone 3).

## Client Scope (Variant 2 - Pixel Steppe Studio)
- **Client Problem:** Code is shared as ZIP archives over Telegram; developers use mixed setups and designers work on Windows without a shared preview server.
- **Special Requirement:** An internal Git server (Gitea) and a staging web server (Nginx) hosted on the Linux node (`192.168.56.10`), reachable from every desk across the studio LAN (`192.168.56.0/24`).

## Onboarding Automation Usage (Milestone 2)
- **Single command from Windows (PowerShell as Administrator):**
  ```powershell
  .\scripts\powershell\onboard-employee.ps1 -Username aibek -Role devs -LinuxUser vita -LinuxHost 192.168.56.10
  ```
- **Single command from Linux (Ubuntu terminal):**
  ```bash
  bash scripts/bash/onboard-employee.sh aibek devs vita@192.168.56.103
  ```
- **Idempotency verification:** Re-running the exact same command logs `[SKIP]` for existing accounts, groups, and folders and exits with code `0` without errors or duplicate entries.

## Two Shells Rationale (Why Bash vs PowerShell)
- **Why Bash (`scripts/bash/onboard-linux.sh`, `onboard-employee.sh`, and Linux scheduled job):** Ubuntu Server manages POSIX accounts (`useradd`, `usermod`, `groupadd`, `getent`), setgid shared folders (`chmod 2775`), `~/.ssh/authorized_keys`, and `cron` jobs natively in Bash with zero external runtime overhead.
- **Why PowerShell (`scripts/powershell/onboard-windows.ps1`, `onboard-employee.ps1`, and Windows inventory):** Windows 11 manages local accounts (`Microsoft.PowerShell.LocalAccounts`), language-independent `SecurityIdentifier` (SID) group checks, NTFS ACL objects (`Get-Acl` / `Set-Acl`), and hardware telemetry (`Get-CimInstance`) natively as structured PowerShell objects rather than fragile text parsing.

## Repository Structure
- `README.md` - project overview, team roles, onboarding usage, shell rationale, AI declaration
- `BUILD-LOG.md` - weekly contribution log aligned with Git commit history
- `docs/architecture.md` - 15-seat studio network design, VirtualBox Host-Only + NAT diagram, ping evidence
- `docs/hardware-standard.md` - KZT hardware standard for devs, designers, PMs, and server (Milestone 2)
- `docs/decisions.md` - technical decisions (considered, chose, why, cost) and unstated client gap resolution
- `scripts/bash/` - `onboard-linux.sh` and `onboard-employee.sh` (plus Milestone 3 scheduled job)
- `scripts/powershell/` - `onboard-windows.ps1` and `onboard-employee.ps1` (plus Milestone 2 inventory script)
- `runbooks/` - 3 operational failure runbooks (Milestone 3)
- `evidence/` - `deployment-walkthrough.md` (Milestone 3) and `screenshots/` (Milestone 1 ping proof)

## AI Usage Declaration
- **Tool:** Gemini
- **Used for:** Structuring Markdown documentation (`README.md`, `docs/architecture.md`, `docs/decisions.md`, `BUILD-LOG.md`) and scaffolding idempotent cross-node onboarding scripts (`scripts/bash/`, `scripts/powershell/`).
- **Target files:** `README.md`, `BUILD-LOG.md`, `docs/architecture.md`, `docs/decisions.md`, `scripts/bash/onboard-linux.sh`, `scripts/bash/onboard-employee.sh`, `scripts/powershell/onboard-windows.ps1`, `scripts/powershell/onboard-employee.ps1`.

## Member 2: Inventory

Run: `powershell -ExecutionPolicy Bypass -File .\scripts\powershell\inventory.ps1`
Output: `docs/inventory.csv` (copied from the Windows VM after the run).

- PowerShell for Windows: `Get-CimInstance` is built in and returns objects.
- Bash commands for Linux: `lscpu`, `free` and `df` are available on Ubuntu by default.
- Passwordless access: SSH key (ed25519) from Windows to Ubuntu.

The script was tested with my own Ubuntu VM at 10.0.2.4. To use another Linux node, change `$node` in the first line.
