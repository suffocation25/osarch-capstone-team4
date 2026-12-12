# osarch-capstone-team4 - Pixel Steppe Studio (Variant 2)

Capstone project repository for **Variant 2: Pixel Steppe Studio** (15 staff: 7 web developers, 4 designers, 2 project managers, 1 sales, 1 founder).

## Team & Roles
- **Vitalina Shemetova** (`@algolot`) - **Member 1: Linux & Core Services**
  - Ubuntu Server `26.04 LTS` setup (`lab01-ubuntu`, static IP `192.168.56.10`) with Host-Only + NAT networking.
  - Internal Git server (Gitea) and staging web server (Nginx) deployment.
  - **Bash Script 1:** User onboarding (accounts, SSH keys, role permissions for 7 developers and 4 designers).
  - **Bash Script 2:** Scheduled job via `cron` (automated Git repository backup / staging cleanup with logging).
  - Runbook for Git or staging web server failure + Decision 2 (Git/Web stack) in `docs/decisions.md`.
- **Inzhu Jazylbekova** (`@soeoeoeoeoe`) - **Member 2: Windows & Automation**
  - Windows 11 Enterprise Evaluation (`Build 26300`) workstation setup (`192.168.56.101` on Member 2 lab / `DESKTOP-DOP72VO` `192.168.56.103` via Host-Only DHCP on Member 1 lab) and ICMPv4 firewall rules.
  - Workstation access verification to internal Git and staging web server from Windows.
  - **PowerShell Script:** Automated system inventory (CPU, RAM, disk, OS, IP, installed software -> unified CSV report) and Windows-side onboarding support.
  - Runbook for Windows workstation connectivity/access failure + verification screenshots in `evidence/screenshots/`.
- **Kim Amir** (`@suffocation25`) - **Member 3: Network, Architecture & Docs**
  - Repository assembly (`osarch-capstone-team4`), network topology design for 15 workstations (`docs/architecture.md`), and Decision 1 (Host-Only + NAT) in `docs/decisions.md`.
  - Role-based hardware procurement standard in KZT (`docs/hardware-standard.md`).
  - Clean-machine rebuild guide (`evidence/deployment-walkthrough.md`), network/disk failure runbook, and Week 15 swap-test coordination.

## Client Scope (Variant 2 - Pixel Steppe Studio)
- **Client Problem:** Code is currently shared as ZIP archives over Telegram; developers use mixed
$ErrorActionPreference = "Stop"
Set-Location "C:\work\osarch-capstone-team4"

git fetch origin
git merge origin/main --no-edit -X ours

$readmeLines = @(
    

Capstone project repository for **Variant 2: Pixel Steppe Studio** (15 staff: 7 web developers, 4 designers, 2 project managers, 1 sales, 1 founder).

## Team & Roles
- **Vitalina Shemetova** (`@algolot`) - **Member 1: Linux & Core Services**
  - Ubuntu Server `26.04 LTS` setup (`lab01-ubuntu`, static IP `192.168.56.10`) with Host-Only + NAT networking.
  - Internal Git server (Gitea) and staging web server (Nginx) deployment.
  - **Bash Script 1:** User onboarding (accounts, SSH keys, role permissions for 7 developers and 4 designers).
  - **Bash Script 2:** Scheduled job via `cron` (automated Git repository backup / staging cleanup with logging).
  - Runbook for Git or staging web server failure + Decision 2 (Git/Web stack) in `docs/decisions.md`.
- **Inzhu Jazylbekova** (`@soeoeoeoeoe`) - **Member 2: Windows & Automation**
  - Windows 11 Enterprise Evaluation (`Build 26300`) workstation setup (`192.168.56.101` on Member 2 lab / `DESKTOP-DOP72VO` `192.168.56.103` via Host-Only DHCP on Member 1 lab) and ICMPv4 firewall rules.
  - Workstation access verification to internal Git and staging web server from Windows.
  - **PowerShell Script:** Automated system inventory (CPU, RAM, disk, OS, IP, installed software -> unified CSV report) and Windows-side onboarding support.
  - Runbook for Windows workstation connectivity/access failure + verification screenshots in `evidence/screenshots/`.
- **Kim Amir** (`@suffocation25`) - **Member 3: Network, Architecture & Docs**
  - Repository assembly (`osarch-capstone-team4`), network topology design for 15 workstations (`docs/architecture.md`), and Decision 1 (Host-Only + NAT) in `docs/decisions.md`.
  - Role-based hardware procurement standard in KZT (`docs/hardware-standard.md`).
  - Clean-machine rebuild guide (`evidence/deployment-walkthrough.md`), network/disk failure runbook, and Week 15 swap-test coordination.

## Client Scope (Variant 2 - Pixel Steppe Studio)
- **Client Problem:** Code is currently shared as ZIP archives over Telegram; developers use mixed setups and designers work on Windows without a shared preview server.
- **Special Requirement:** An internal Git server and a staging web server hosted on the Linux node (`lab01-ubuntu`, `192.168.56.10`), reachable from every desk across the studio LAN (`192.168.56.0/24`).
- **Portable Virtual Lab:** Each team member runs the standardized VirtualBox topology locally on their own laptop (`192.168.56.10` static for Linux; `192.168.56.101+` VirtualBox Host-Only DHCP pool for Windows workstations).

## Repository Structure
- `README.md` - project overview, variant brief, role assignments, shell rationale, AI declaration
- `BUILD-LOG.md` - weekly contribution log matching Git commit history
- `docs/architecture.md` - 15-seat studio network design, VirtualBox Host-Only + NAT diagram, and ping evidence
- `docs/hardware-standard.md` - KZT hardware standard for devs, designers, PMs, and server (Milestone 2)
- `docs/decisions.md` - technical decisions (considered, chose, why, cost) and unstated client gap resolution
- `scripts/bash/` - Linux Bash automation scripts (Milestone 2-3)
- `scripts/powershell/` - Windows PowerShell automation scripts (Milestone 2-3)
- `runbooks/` - 3 operational failure runbooks (Milestone 3)
- `evidence/deployment-walkthrough.md` - numbered rebuild steps from an empty laptop (Milestone 3)
- `evidence/screenshots/` - bidirectional ping screenshots (`pingwindows.png`, `pingubuntu.png`)

## AI Usage Declaration
- **Tool:** Gemini
- **Used for:** Formatting Milestone 1 Markdown documentation and reviewing network/IP consistency across files and verification screenshots.
- **Target files:** `README.md`, `docs/architecture.md`, `docs/decisions.md`, `BUILD-LOG.md`.
