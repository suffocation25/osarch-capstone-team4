# Build Log - Team 4 (Pixel Steppe Studio, Variant 2)

## Week 10 - Milestone 1 (by 13 December)
- **Kim Amir (`@suffocation25`) - Member 1 (Linux, Core Services & Onboarding Lead):** Initialized repository `osarch-capstone-team4`, invited team members, configured Linux server service plan (Decision 2: Gitea + Nginx), and co-authored baseline project structure.
- **Inzhu Jazylbekova (`@soeoeoeoeoe`) - Member 2 (Windows, Connectivity & Inventory Lead):** Configured Windows 11 Enterprise Evaluation (`Build 26300`) node parameters and documented Windows Defender Firewall ICMPv4 policy (Decision 3).
- **Vitalina Shemetova (`@algolot`) - Member 3 (Network, Architecture, Hardware & Docs/QA Lead):** Designed Host-Only (`192.168.56.0/24`) + NAT (`10.0.2.0/24`) topology (Decision 1), verified bidirectional ping on local lab (`vita@lab01-ubuntu` <-> `DESKTOP-DOP72VO`), and captured `pingubuntu.png` and `pingwindows.png`.

## Weeks 11-12 - Milestone 2 (by 27 December)
- **Kim Amir (`@suffocation25`) - Member 1 (Onboarding Lead):** Implemented idempotent Linux onboarding (`scripts/bash/onboard-linux.sh`), Windows local account/NTFS onboarding (`scripts/powershell/onboard-windows.ps1`), and single-command SSH orchestrators (`scripts/powershell/onboard-employee.ps1`, `scripts/bash/onboard-employee.sh`); added Two Shells Rationale in `README.md` and Decision 5 in `docs/decisions.md`.
- **Inzhu Jazylbekova (`@soeoeoeoeoe`) - Member 2 (Inventory & Integration Lead):** OpenSSH key-based cross-node integration and multi-node hardware/OS CSV inventory script set up passwordless SSH (ed25519) from Windows to Ubuntu (10.0.2.4) and added inventory.ps1, which merges both nodes into one CSV.
- **Vitalina Shemetova (`@algolot`) - Member 3 (Hardware, Docs & QA Lead):** Role-based hardware standard with KZT prices from Kazakh vendors (`docs/hardware-standard.md`), additional procurement decisions in `docs/decisions.md`, and double-run idempotency QA testing.
