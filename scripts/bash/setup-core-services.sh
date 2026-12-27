#!/usr/bin/env bash
set -euo pipefail

if [[ "$(id -u)" -ne 0 ]]; then
    echo "[ERROR] Run as root: sudo bash scripts/bash/setup-core-services.sh" >&2
    exit 1
fi

export DEBIAN_FRONTEND=noninteractive
SERVER_IP="${SERVER_IP:-192.168.56.10}"

echo "=== [1/4] Installing Nginx, Git, SQLite3, ACL, and dependencies ==="
apt-get update -y
apt-get install -y nginx git sqlite3 curl ca-certificates tar acl cron

for grp in devs designers staff; do
    if ! getent group "$grp" >/dev/null 2>&1; then
        groupadd "$grp"
    fi
done

echo "=== [2/4] Configuring Nginx Staging Web Server (port 80) ==="
mkdir -p /var/www/staging/tmp /var/www/staging/assets
if [[ ! -f /var/www/staging/index.html ]]; then
    cat << "EOF" > /var/www/staging/index.html
<!DOCTYPE html>
<html lang="en">
<head><meta charset="UTF-8"><title>Pixel Steppe Studio - Staging</title></head>
<body style="font-family: sans-serif; max-width: 720px; margin: 40px auto; line-height: 1.6;">
  <h1>Pixel Steppe Studio - Internal Staging Server</h1>
  <p>Node: <strong>lab01-ubuntu (192.168.56.10)</strong> | Service: <strong>Nginx</strong></p>
  <ul>
    <li>Staging Document Root: <code>/var/www/staging</code></li>
    <li>Shared Designer Assets: <code>/var/www/staging/assets</code></li>
    <li>Internal Git Server (Gitea): <a href="http://192.168.56.10:3000">http://192.168.56.10:3000</a></li>
  </ul>
</body>
</html>
EOF
fi

chown -R root:devs /var/www/staging
chmod -R 2775 /var/www/staging
if command -v setfacl >/dev/null 2>&1; then
    setfacl -R -m g:devs:rwx -m g:designers:rwx -m g:staff:rx /var/www/staging
    setfacl -R -d -m g:devs:rwx -m g:designers:rwx -m g:staff:rx /var/www/staging
fi

cat << "EOF" > /etc/nginx/sites-available/pixelsteppe-staging
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name _;
    root /var/www/staging;
    index index.html index.htm;
    location / {
        try_files $uri $uri/ =404;
    }
}
EOF

rm -f /etc/nginx/sites-enabled/default
ln -sf /etc/nginx/sites-available/pixelsteppe-staging /etc/nginx/sites-enabled/pixelsteppe-staging
nginx -t
systemctl enable nginx
systemctl restart nginx

echo "=== [3/4] Installing Gitea Internal Git Server (port 3000) ==="
if ! id -u git >/dev/null 2>&1; then
    adduser --system --shell /bin/bash --gecos "Git Version Control" --group --disabled-password --home /home/git git
fi

mkdir -p /var/lib/gitea/custom /var/lib/gitea/data /var/lib/gitea/log /etc/gitea
chown -R git:git /var/lib/gitea
chmod -R 750 /var/lib/gitea
chown root:git /etc/gitea
chmod 770 /etc/gitea

GITEA_VER="${GITEA_VER:-1.22.6}"
ARCH_RAW=$(uname -m)
if [[ "$ARCH_RAW" == "aarch64" || "$ARCH_RAW" == "arm64" ]]; then
    GITEA_ARCH="arm64"
else
    GITEA_ARCH="amd64"
fi

if [[ ! -x /usr/local/bin/gitea ]]; then
    curl -fsSL --retry 2 --connect-timeout 15 -o /usr/local/bin/gitea "https://dl.gitea.com/gitea/${GITEA_VER}/gitea-${GITEA_VER}-linux-${GITEA_ARCH}"
    chmod 755 /usr/local/bin/gitea
else
    echo "[SKIP] /usr/local/bin/gitea already installed."
fi

if [[ ! -f /etc/gitea/app.ini ]]; then
    cat << EOF > /etc/gitea/app.ini
APP_NAME = Pixel Steppe Studio Git
RUN_USER = git
RUN_MODE = prod
WORK_PATH = /var/lib/gitea

[database]
DB_TYPE = sqlite3
PATH = /var/lib/gitea/data/gitea.db

[repository]
ROOT = /var/lib/gitea/data/gitea-repositories

[server]
SSH_DOMAIN = ${SERVER_IP}
DOMAIN = ${SERVER_IP}
HTTP_PORT = 3000
ROOT_URL = http://${SERVER_IP}:3000/
DISABLE_SSH = false

[security]
INSTALL_LOCK = true

[service]
DISABLE_REGISTRATION = false
REQUIRE_SIGNIN_VIEW = false
EOF
    chown root:git /etc/gitea/app.ini
    chmod 660 /etc/gitea/app.ini
fi

cat << "EOF" > /etc/systemd/system/gitea.service
[Unit]
Description=Gitea (Pixel Steppe Studio Internal Git Server)
After=network.target

[Service]
RestartSec=3s
Type=simple
User=git
Group=git
WorkingDirectory=/var/lib/gitea/
ExecStart=/usr/local/bin/gitea web --config /etc/gitea/app.ini
Restart=always
Environment=USER=git HOME=/home/git GITEA_WORK_DIR=/var/lib/gitea

[Install]
WantedBy=multi-user.target
EOF

echo "=== [4/4] Starting and verifying Nginx & Gitea ==="
systemctl daemon-reload
systemctl enable gitea
systemctl restart gitea
systemctl is-active --quiet nginx && echo "[OK] Nginx staging online: http://${SERVER_IP}"
systemctl is-active --quiet gitea && echo "[OK] Gitea server online: http://${SERVER_IP}:3000"
