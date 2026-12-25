#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
    echo "Usage: sudo bash onboard-linux.sh <username> [devs|designers|staff]" >&2
    exit 1
fi

RAW_USER="$1"
RAW_ROLE="${2:-devs}"
USERNAME=$(echo "$RAW_USER" | tr "[:upper:]" "[:lower:]")
ROLE_KEY=$(echo "$RAW_ROLE" | tr "[:upper:]" "[:lower:]")

if [[ ! "$USERNAME" =~ ^[a-z_][a-z0-9_-]{1,19}$ ]]; then
    echo "[ERROR] Invalid username: $USERNAME (use 2-20 chars: a-z, 0-9, _, -)" >&2
    exit 1
fi

case "$ROLE_KEY" in
    dev|devs|developer) GROUP_NAME="devs" ;;
    designer|designers|design) GROUP_NAME="designers" ;;
    staff|pm|sales|founder|office) GROUP_NAME="staff" ;;
    *)
        echo "[ERROR] Unknown role: $RAW_ROLE (allowed: devs, designers, staff)" >&2
        exit 1
        ;;
esac

if [[ "$(id -u)" -ne 0 ]]; then
    echo "[ERROR] Please run onboard-linux.sh as root or via sudo." >&2
    exit 1
fi

LOG_FILE="/var/log/pixelsteppe-onboarding.log"
mkdir -p "$(dirname "$LOG_FILE")"
touch "$LOG_FILE"

log_msg() {
    local ts
    ts=$(date +"%Y-%m-%d %H:%M:%S")
    echo "[$ts] [LINUX] $1" | tee -a "$LOG_FILE"
}

if getent group "$GROUP_NAME" >/dev/null 2>&1; then
    log_msg "[SKIP] Group $GROUP_NAME already exists."
else
    groupadd "$GROUP_NAME"
    log_msg "[OK] Created group $GROUP_NAME."
fi

if id -u "$USERNAME" >/dev/null 2>&1; then
    log_msg "[SKIP] User $USERNAME already exists."
    if id -nG "$USERNAME" | tr " " "\n" | grep -qx "$GROUP_NAME"; then
        log_msg "[SKIP] User $USERNAME is already in group $GROUP_NAME."
    else
        usermod -aG "$GROUP_NAME" "$USERNAME"
        log_msg "[OK] Added existing user $USERNAME to group $GROUP_NAME."
    fi
else
    useradd -m -s /bin/bash -g "$GROUP_NAME" "$USERNAME"
    log_msg "[OK] Created user $USERNAME with primary group $GROUP_NAME."
fi

USER_DIR="/srv/pixelsteppe/users/$USERNAME"
SHARED_DIR="/srv/pixelsteppe/shared/$GROUP_NAME"

if [[ -d "$USER_DIR" ]]; then
    log_msg "[SKIP] Personal directory $USER_DIR already exists."
else
    mkdir -p "$USER_DIR"
    log_msg "[OK] Created personal directory $USER_DIR."
fi
chown "$USERNAME:$GROUP_NAME" "$USER_DIR"
chmod 750 "$USER_DIR"

if [[ -d "$SHARED_DIR" ]]; then
    log_msg "[SKIP] Shared role directory $SHARED_DIR already exists."
else
    mkdir -p "$SHARED_DIR"
    log_msg "[OK] Created shared role directory $SHARED_DIR."
fi
chown "root:$GROUP_NAME" "$SHARED_DIR"
chmod 2775 "$SHARED_DIR"

USER_HOME=$(getent passwd "$USERNAME" | cut -d: -f6)
if [[ -n "$USER_HOME" && -d "$USER_HOME" ]]; then
    mkdir -p "$USER_HOME/.ssh"
    touch "$USER_HOME/.ssh/authorized_keys"
    chown -R "$USERNAME:$GROUP_NAME" "$USER_HOME/.ssh"
    chmod 700 "$USER_HOME/.ssh"
    chmod 600 "$USER_HOME/.ssh/authorized_keys"
fi

log_msg "[DONE] Onboarding finished for $USERNAME (group: $GROUP_NAME)."
exit 0
