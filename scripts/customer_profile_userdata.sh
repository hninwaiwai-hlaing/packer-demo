#!/bin/bash
set -e

exec > >(sudo tee -a /var/log/userdata.log) 2>&1

REPO="nicholasjackson/fake-service"
DOWNLOAD_FILE="/home/ec2-user/fake-service-download"
BIN="/usr/local/bin/customer-profile-service"
EXTRACT_DIR="/home/ec2-user/fake-service-extracted"

# Install required tools
sudo dnf install -y unzip jq tar

# Get the latest release information
API_JSON=$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest")

# Find the Linux AMD64 archive
ASSET_URL=$(echo "$API_JSON" | jq -r '
  .assets[]
  | select(.name | test("linux.*(amd64|x86_64).*(zip|tar.gz|tgz)"; "i"))
  | .browser_download_url
' | head -n 1)

if [ -z "$ASSET_URL" ] || [ "$ASSET_URL" = "null" ]; then
  echo "ERROR: No Linux AMD64 archive found."
  exit 1
fi

echo "Downloading: $ASSET_URL"

# Download and extract
curl -fL --retry 3 -o "$DOWNLOAD_FILE" "$ASSET_URL"

rm -rf "$EXTRACT_DIR"
mkdir -p "$EXTRACT_DIR"

if [[ "$ASSET_URL" == *.zip ]]; then
  unzip -o "$DOWNLOAD_FILE" -d "$EXTRACT_DIR"
else
  tar -xzf "$DOWNLOAD_FILE" -C "$EXTRACT_DIR"
fi

# Find and install the binary
BINARY_PATH=$(find "$EXTRACT_DIR" -type f -name "fake-service*" | head -n 1)

if [ -z "$BINARY_PATH" ]; then
  echo "ERROR: fake-service binary not found."
  exit 1
fi

sudo mv -f "$BINARY_PATH" "$BIN"
sudo chmod +x "$BIN"

# Create service user
id customer-profile-admin >/dev/null 2>&1 || sudo useradd -r -s /sbin/nologin customer-profile-admin
sudo chown customer-profile-admin:customer-profile-admin "$BIN"

# Create systemd service
sudo tee /etc/systemd/system/customer-profile.service <<'EOF'
[Unit]
Description=Customer Profile Fake Service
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

echo "customer-profile-service installed successfully."