#!/bin/bash
set -e

# Server Setup Script for EL10 (Rocky/Alma/RHEL 10)
# Run as root

# Prompt for username
read -p "Enter admin username: " USERNAME

if [[ -z "$USERNAME" ]]; then
    echo "Error: Username cannot be empty"
    exit 1
fi

read -p "Confirm username '$USERNAME'? (y/n): " CONFIRM
if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
    echo "Setup cancelled"
    exit 1
fi

echo ""
echo "=== Starting server setup for user: $USERNAME ==="

# 1. Patch server
echo "[1/6] Patching server..."
dnf upgrade -y
echo "Server patched"

# 2. Install git
echo "[2/6] Installing git..."
dnf install -y git
echo "Git installed"
git --version

# 3. Create admin user
echo "[3/6] Creating user $USERNAME..."
if id "$USERNAME" &>/dev/null; then
    echo "User $USERNAME already exists, skipping creation"
else
    useradd -m -G wheel "$USERNAME"
    echo "User $USERNAME created and added to wheel group"
fi

# 4. Copy SSH authorized_keys
echo "[4/6] Setting up SSH keys for $USERNAME..."
USER_SSH_DIR="/home/$USERNAME/.ssh"
mkdir -p "$USER_SSH_DIR"
cp /root/.ssh/authorized_keys "$USER_SSH_DIR/authorized_keys"
chown -R "$USERNAME:$USERNAME" "$USER_SSH_DIR"
chmod 700 "$USER_SSH_DIR"
chmod 600 "$USER_SSH_DIR/authorized_keys"
echo "SSH keys configured"

# 5. Disable root SSH login
echo "[5/6] Disabling root SSH login..."
sed -i 's/^#*PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
systemctl restart sshd
echo "Root SSH login disabled"

# 6. Install Docker CE
echo "[6/6] Installing Docker..."
dnf remove -y docker docker-client docker-client-latest docker-common \
    docker-latest docker-latest-logrotate docker-logrotate docker-engine 2>/dev/null || true

dnf install -y dnf-plugins-core
dnf config-manager --add-repo https://download.docker.com/linux/rhel/docker-ce.repo

dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

systemctl enable --now docker
usermod -aG docker "$USERNAME"

echo "Docker installed successfully"
docker --version
docker compose version

echo ""
echo "=== Setup complete ==="
echo "User $USERNAME can now SSH in and use sudo/docker"
echo "NOTE: Log out and back in for docker group to take effect"
