# Milestone 2 | Pixel Steppe Studio

**Tester** Vitalina Shemetova · Windows PowerShell 5.1 on DESKTOP-DOP72VO (192.168.56.103) to lab01-ubuntu (192.168.56.10) over Host-Only Ethernet.

**Result** The Windows entry point ran PowerShell locally and Bash on Ubuntu. Both nodes completed the repeated run. Windows folder isolation remains open. Starting the workflow from Ubuntu is unverified.

## Test results

| Test | Result | Observation and evidence |
|---|---|---|
| SSH from Windows | Pass | Batch mode returned lab01-ubuntu and vita without a login prompt. [SSH](screenshots/ssh-passwordless-windows-to-linux.png) |
| Inventory | Pass | Both hosts reported CPU, logical processors, RAM, OS and system volume capacity. [Execution](screenshots/inventory-execution.png) and [CSV](inventory.csv) |
| Inventory repeat | Pass | Import-Csv returned two records after rerunning. The tested inventory-vita.ps1 is included as scripts/powershell/inventory.ps1. [Repeat](screenshots/inventory-rerun.png) |
| Recovery after partial creation | Pass | Windows created the account and group before membership failed. After the fix, the script reused both, added membership, created folders and completed Linux setup. [Recovery](screenshots/onboarding-execution.png) |
| Onboarding repeat | Pass | Both nodes skipped existing accounts, groups, memberships and folders and reported success. [Repeat](screenshots/onboarding-idempotency.png) |
| Windows verification | Pass | Enabled local testemployee, one devs membership and both folders. [Windows](screenshots/onboarding-windows-verification.png) |
| Ubuntu verification | Pass | id showed UID 1001 and primary GID 1001 (devs). Personal directory mode 0750, shared mode 2775. [Ubuntu](<screenshots/onboarding-linux-verification (2).png>) |
| Windows access isolation | Open | icacls showed the intended Modify entries and inherited Modify for Authenticated Users on both folders. See below. |
| Ubuntu entry point | Unverified | Ping succeeded. Windows sshd was missing at the first check. Installation started, but no successful reverse SSH session was recorded. |

## Observed inventory

| Host | OS | CPU | Logical processors | RAM GiB | System volume GiB | Free GiB |
|---|---|---|---:|---:|---:|---:|
| DESKTOP-DOP72VO | Windows 11 Enterprise Evaluation | AMD Ryzen 7 7435HS | 2 | 4 | 62.9 | 17.9 |
| lab01-ubuntu | Ubuntu 26.04.1 LTS | AMD Ryzen 7 7435HS | 2 | 0.9 | 24.4 | 18.9 |

Capacity refers to C: and / respectively. Free space varies. [QA inventory](inventory.csv) covers these two hosts. The [second lab report](../docs/inventory.csv) covers DESKTOP-QFIFD6H and localhost on a separate setup. The two guest clocks displayed different local times and dates during the same run.

## Defects and retest

- Corrected missing separators between username and role in the PowerShell launcher and after -Role in the Bash launcher. Only the Windows entry point was tested end to end.
- Windows PowerShell rejected a SecurityIdentifier as the Member parameter. Passing the local user object to Add-LocalGroupMember resolved the failure.
- Replaced a fixed inventory target with a parameter defaulting to vita@192.168.56.10.
- Windows ACL inheritance remains enabled. The following lines were observed on both folders.

~~~text
NT AUTHORITY\Authenticated Users:(I)(M)
NT AUTHORITY\Authenticated Users:(I)(OI)(CI)(IO)(M)
~~~

Before using real employee data, review parent permissions and test from an unrelated standard account. Linux mode 0750 allows group read/traversal and 2775 allows others read/traversal. Confirm the privacy requirement before deployment.

## Remaining checks

Use the [README demo](../README.md#milestone-2-demo) with a fresh login to confirm a clean first run of the packaged scripts. Retain the original testemployee for repeat testing. Verify the optional reverse launcher separately if demonstrating both starting points.
