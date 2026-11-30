#!/bin/bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

trap 'rm -f /run/nologin' EXIT
echo "Still starting up" > /run/nologin

locale-gen en_GB.UTF-8
timedatectl set-timezone Europe/Berlin || true

# Remove default ubuntu user if present
if id ubuntu >/dev/null 2>&1; then
    pkill -u ubuntu || true
    userdel -r ubuntu 2>/dev/null || userdel ubuntu
fi

# Create knorr user with isolated home and passwordless sudo
if ! id knorr >/dev/null 2>&1; then
    useradd -m -s /bin/bash -c "Moritz Knorr" knorr
fi
chmod 700 /home/knorr

install -d -m 0700 -o knorr -g knorr /home/knorr/.ssh
if [ -f /root/.ssh/authorized_keys ]; then
    cp /root/.ssh/authorized_keys /home/knorr/.ssh/authorized_keys
fi
chown knorr:knorr /home/knorr/.ssh/authorized_keys
chmod 600 /home/knorr/.ssh/authorized_keys

echo 'knorr ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/knorr
chmod 440 /etc/sudoers.d/knorr
visudo -cf /etc/sudoers.d/knorr

loginctl enable-linger knorr || true

# Packages: base tools, Python venv/pip, security hardening
apt-get -yy update
apt-get -yy upgrade

# Clone init & install dotfiles as knorr (needs git installed first)
apt-get -yy install git ca-certificates curl
if [ ! -d /home/knorr/init/.git ]; then
    sudo -u knorr -H git clone https://github.com/moritzknorr/init.git /home/knorr/init
fi
sudo -u knorr -H /home/knorr/init/dotfiles/install.sh

apt-get -yy install $(cat /home/knorr/init/scripts/software.txt) python3-venv python3-pip fail2ban unattended-upgrades ufw

# SSH known_hosts for GitHub (idempotent)
sudo -u knorr -H ssh-keygen -F github.com -f /home/knorr/.ssh/known_hosts >/dev/null 2>&1 || \
    ssh-keyscan -H github.com >> /home/knorr/.ssh/known_hosts
chown knorr:knorr /home/knorr/.ssh/known_hosts
chmod 600 /home/knorr/.ssh/known_hosts

# AWS CLI via snap
if command -v snap >/dev/null 2>&1; then
    snap install aws-cli --classic || snap refresh aws-cli --classic || true
fi

# Docker CE from official repository
apt-get -yy remove docker docker-engine docker.io containerd runc 2>/dev/null || true
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | \
  tee /etc/apt/sources.list.d/docker.list > /dev/null
apt-get -yy update
apt-get -yy install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
usermod -aG docker knorr

# Hardening: unattended-upgrades (no auto-reboot), fail2ban, UFW, SSH (root/password off)
cat > /etc/apt/apt.conf.d/20auto-upgrades <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
EOF
systemctl enable --now fail2ban

ufw default deny incoming
ufw default allow outgoing
ufw allow OpenSSH
ufw --force enable

cat > /etc/ssh/sshd_config.d/99-hardening.conf <<'EOF'
PermitRootLogin no
PasswordAuthentication no
EOF
sshd -t
# Ubuntu 24.04+/26.04 socket-activated ssh.service breaks on SIGHUP reload; switch to standalone ssh.service
systemctl disable --now ssh.socket 2>/dev/null || true
systemctl enable --now ssh.service
systemctl restart ssh.service

touch /home/knorr/ready_user /home/knorr/ready_software
chown knorr:knorr /home/knorr/ready_user /home/knorr/ready_software
