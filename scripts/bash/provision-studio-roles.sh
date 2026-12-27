#!/usr/bin/env bash
set -euo pipefail

if [[ "$(id -u)" -ne 0 ]]; then
    echo "[ERROR] Run as root: sudo bash scripts/bash/provision-studio-roles.sh" >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ONBOARD_SH="$SCRIPT_DIR/onboard-linux.sh"

if [[ ! -f "$ONBOARD_SH" ]]; then
    echo "[ERROR] Missing $ONBOARD_SH" >&2
    exit 1
fi

ensure_ssh_key() {
    local user="$1"
    local grp="$2"
    local home_dir
    home_dir=$(getent passwd "$user" | cut -d: -f6)
    local key_file="$home_dir/.ssh/id_ed25519"
    local auth_file="$home_dir/.ssh/authorized_keys"

    if [[ ! -f "$key_file" ]]; then
        ssh-keygen -t ed25519 -f "$key_file" -N "" -C "${user}@pixelsteppe.local" >/dev/null
        echo "[OK] Generated SSH keypair for $user."
    else
        echo "[SKIP] SSH keypair already exists for $user."
    fi

    local pub_line
    pub_line=$(cat "${key_file}.pub")
    if ! grep -qxF "$pub_line" "$auth_file" 2>/dev/null; then
        echo "$pub_line" >> "$auth_file"
    fi
    chown -R "${user}:${grp}" "$home_dir/.ssh"
    chmod 700 "$home_dir/.ssh"
    chmod 600 "$key_file" "$auth_file"
    chmod 644 "${key_file}.pub"
}

echo "=== Provisioning 7 Web Developers (dev01..dev07) ==="
for idx in 01 02 03 04 05 06 07; do
    u="dev${idx}"
    bash "$ONBOARD_SH" "$u" devs
    ensure_ssh_key "$u" devs
done

echo "=== Provisioning 4 Designers (designer01..designer04) ==="
for idx in 01 02 03 04; do
    u="designer${idx}"
    bash "$ONBOARD_SH" "$u" designers
    ensure_ssh_key "$u" designers
done

if [[ -d /var/www/staging ]] && command -v setfacl >/dev/null 2>&1; then
    setfacl -R -m g:devs:rwx /var/www/staging
    setfacl -R -d -m g:devs:rwx /var/www/staging
    mkdir -p /var/www/staging/assets
    setfacl -R -m g:designers:rwx /var/www/staging/assets
    setfacl -R -d -m g:designers:rwx /var/www/staging/assets
    echo "[OK] Applied staging ACLs (devs: full staging; designers: /var/www/staging/assets)."
fi

echo "=== [DONE] All 7 developers and 4 designers provisioned idempotently ==="
