#!/bin/bash
set -euo pipefail

exec > >(sudo tee -a /var/log/userdata.log) 2>&1

ZIP=/home/ec2-user/fake-service.zip
BIN=/usr/local/bin/customer-profile-service

# Ensure unzip exists
command -v unzip >/dev/null 2>&1 || sudo dnf install -y unzip

# Wait for the zip to exist and be valid
for i in $(seq 1 120); do
  if [ -f "$ZIP" ] && unzip -tq "$ZIP" >/dev/null 2>&1; then
    echo "zip is ready"
    break
  fi
  sleep 5
done

unzip -tq "$ZIP" >/dev/null 2>&1 || {
  echo "ERROR: zip missing or corrupt"
  exit 1
}

# Extract and install the binary
cd /home/ec2-user
unzip -o fake-service.zip

sudo mv -f fake-service "$BIN"
sudo chmod +x "$BIN"

# Create service user and set ownership
id customer-profile-admin >/dev/null 2>&1 || sudo useradd -r -s /sbin/nologin customer-profile-admin
sudo chown customer-profile-admin:customer-profile-admin "$BIN"

# Create the systemd unit
sudo tee /etc/systemd/system/customer-profile.service <<'EOF'
[Unit]
Description=HashiCorp demo customer-profile-service
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=customer-profile-admin
Group=customer-profile-admin
Environment="LISTEN_ADDR=0.0.0.0:9091"
Environment="MESSAGE=Customer Profile App"
Environment="NAME=Customer Profile App (Fake Service)"
ExecStart=/usr/local/bin/customer-profile-service
Restart=always
RestartSec=2

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable customer-profile.service
sudo systemctl status customer-profile.service --no-pager || true