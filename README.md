# Droplet Server Setup

Initial setup script for EL10-based servers (Rocky Linux, AlmaLinux, RHEL 10).

## Prerequisites

- Fresh EL10 server with root SSH access
- SSH key already added to root's `authorized_keys`

## Usage

```bash
# SSH into server as root
ssh root@your-server-ip

# Download and run
curl -O https://raw.githubusercontent.com/your-repo/setup.sh
chmod +x setup.sh
./setup.sh
```

## What It Does

The script will prompt for an admin username and ask for confirmation before proceeding.

| Step | Action |
|------|--------|
| 1 | Patch server (`dnf upgrade`) |
| 2 | Install git |
| 3 | Create admin user with sudo access |
| 4 | Copy root's SSH keys to new user |
| 5 | Disable root SSH login |
| 6 | Install Docker CE with Compose plugin |

## Post-Setup

After running the script:

```bash
# SSH in as the new user
ssh your-username@your-server-ip

# Verify sudo access
sudo whoami

# Verify docker (requires re-login for group membership)
docker ps
```
