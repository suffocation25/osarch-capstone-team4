#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
    echo "Usage: bash onboard-employee.sh <username> [devs|designers|staff] [win_user@win_ip]" >&2
    exit 1
fi

USERNAME="$1"
ROLE="${2:-devs}"
WIN_TARGET="${3:-${WIN_TARGET:-vita@192.168.56.103}}"

[[ "$USERNAME" =~ ^[a-z_][a-z0-9_-]{1,19}$ && "$ROLE" =~ ^[a-zA-Z]+$ ]] || exit 1
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LINUX_SCRIPT="$SCRIPT_DIR/onboard-linux.sh"
WIN_SCRIPT="$SCRIPT_DIR/../powershell/onboard-windows.ps1"

echo "=== [1/2] Running Linux Node Onboarding ==="
sudo bash "$LINUX_SCRIPT" "$USERNAME" "$ROLE"

if [[ "${LOCAL_ONLY:-0}" == "1" ]]; then
    echo "=== [SKIP] LOCAL_ONLY=1; skipping remote Windows SSH step ==="
    exit 0
fi

echo "=== [2/2] Running Windows Node Onboarding via SSH ($WIN_TARGET) ==="
scp "$WIN_SCRIPT" "${WIN_TARGET}:onboard-windows.ps1"
ssh "$WIN_TARGET" "powershell.exe -NoProfile -ExecutionPolicy Bypass -File ./onboard-windows.ps1 -Username $USERNAME -Role $ROLE"

echo "=== [SUCCESS] Employee $USERNAME ($ROLE) onboarded on BOTH nodes ==="
