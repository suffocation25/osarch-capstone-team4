# osarch-capstone-team4 - Pixel Steppe Studio (Variant 2)

Capstone project repository for **Variant 2: Pixel Steppe Studio** (15 staff: 7 web developers, 4 designers, 2 project managers, 1 sales, 1 founder).

## Team & Roles
- **Vitalina Shemetova** (`@algolot`) - **Member 1: Linux Node, Services & Bash Automation** (Ubuntu Server setup on `KimAmirOSA25`, internal Git server & staging web server configuration, Bash automation scripts, scheduled job via `cron`/`systemd`, Linux service runbook).
- **Inzhu Jazylbekova** (`@soeoeoeoeoe`) - **Member 2: Windows Node, PowerShell Automation & Verification** (Windows 11 workstation setup on `lab02-windows`, users/groups/NTFS permissions, PowerShell onboarding & inventory scripts, Windows runbook & verification evidence).
- **Kim Amir** (`@suffocation25`) - **Member 3: Network, Architecture & Docs** (repository setup, network topology for 15 workstations, `README.md`, `docs/architecture.md`, `docs/decisions.md`, `docs/hardware-standard.md`, `evidence/deployment-walkthrough.md`, network/disk runbook & Week 15 swap-test coordination).

## Client Scope (Variant 2 - Pixel Steppe Studio)
- **Special Requirement:** Internal Git server and staging web server hosted on the Linux node (`KimAmirOSA25`), reachable from every desk.
- **Lab Environment:** VirtualBox `7.2.20` on ASUS TUF F15 FX507ZV4 (Windows 11 host) running `KimAmirOSA25` (Ubuntu Server) and `lab02-windows` (Windows 11 Enterprise evaluation) on NAT Network `LabNet` (`10.0.2.0/24`).

## Repository Structure
- `README.md` - project overview, team roles, variant scope, shell selection rationale, AI usage declaration
- `BUILD-LOG.md` - weekly contribution log aligned with Git commit history
- `docs/architecture.md` - studio topology for 15 workstations + VirtualBox lab diagram
- `docs/hardware-standard.md` - role-based hardware standard in KZT (Milestone 2)
- `docs/decisions.md` - architectural and technical decision log (options, choice, why, cost)
- `scripts/bash/` - Linux Bash automation scripts (Milestone 2-3)
- `scripts/powershell/` - Windows PowerShell automation scripts (Milestone 2-3)
- `runbooks/` - operational failure runbooks (Milestone 3)
- `evidence/deployment-walkthrough.md` - step-by-step clean rebuild guide (Milestone 3)
- `evidence/screenshots/` - verification screenshots and command outputs (Milestone 1 ping proof)

## AI Usage Declaration
- **Tool:** Gemini
- **Used for:** Structuring Milestone 1 repository layout and drafting initial documentation based on team lab parameters.
- **Files:** `README.md`, `docs/architecture.md`, `docs/decisions.md`, `BUILD-LOG.md`.
