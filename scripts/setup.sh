#!/usr/bin/env bash
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "Run with sudo"; exit 1; }
REPO="$(cd "$(dirname "$0")/.." && pwd)"

echo "[1/6] Installing packages"
apt-get update -y
apt-get install -y nginx python3 python3-venv python3-pip ufw curl dnsutils net-tools

echo "[2/6] Service user and directories"
id appsvc &>/dev/null || useradd --system --create-home --home-dir /opt/myapp --shell /usr/sbin/nologin appsvc
mkdir -p /opt/myapp/app /opt/myapp/logs /etc/myapp

echo "[3/6] Deploying app"
cp "$REPO"/app/app.py "$REPO"/app/requirements.txt /opt/myapp/app/
python3 -m venv /opt/myapp/venv
/opt/myapp/venv/bin/pip install -q -r /opt/myapp/app/requirements.txt
cp "$REPO"/config/myapp.env /etc/myapp/myapp.env
chown root:appsvc /etc/myapp/myapp.env && chmod 640 /etc/myapp/myapp.env
chown -R appsvc:appsvc /opt/myapp && chmod -R 750 /opt/myapp

echo "[4/6] systemd service"
cp "$REPO"/config/myapp.service /etc/systemd/system/
systemctl daemon-reload
systemctl enable myapp
systemctl restart myapp

echo "[5/6] nginx"
cp "$REPO"/config/nginx-myapp.conf /etc/nginx/sites-available/myapp
ln -sf /etc/nginx/sites-available/myapp /etc/nginx/sites-enabled/myapp
rm -f /etc/nginx/sites-enabled/default
nginx -t && systemctl reload nginx

echo "[6/6] Firewall"
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

sleep 3
curl -fs http://localhost/health && echo && echo "Setup complete."
