# init

Personal configuration repository — dotfiles, NixOS system config, desktop environment, and utility scripts.

> **Public repository:** This repo is and remains **public** — never commit secrets, private keys, internal URLs/IPs, or company/customer internals.

## Structure

```
init/
├── nixos/          NixOS flake: system config, home-manager, hardware
├── dotfiles/       Shell, git, vim, tmux — deploy with install.sh
├── desktop/        Hyprland, waybar, wofi, kitty, solaar configs
├── ai/             Shared AI agent config for Claude Code, OpenCode, Gemini CLI
├── scripts/        Utility scripts (AWS instance launcher)
└── authorized_keys SSH public key
```

## NixOS

Configuration is managed via flakes with home-manager. Host: `NZXT` (x86_64).

```bash
# Apply configuration
sudo nixos-rebuild switch --flake './init/nixos/.#NZXT' --impure

# Upgrade (update flake inputs first)
sudo nixos-rebuild switch --flake './init/nixos/.#NZXT' --impure --upgrade
```

## Dotfiles

For non-NixOS machines. Deploys `.bashrc`, `.gitconfig`, `.tmux.conf`, `.vimrc` to `$HOME`.

```bash
dotfiles/install.sh
```

## AI

Shared instructions and custom agents for Claude Code, OpenCode, and Gemini CLI. See `ai/README.md` for details.

```bash
ai/install.sh
```

## Scripts

### aws_instance.sh

Launches an EC2 instance interactively. Requires a local `scripts/aws_config.sh` (gitignored) with subnet and security group IDs — copy `aws_config.sh.example` to get started.

### hetzner.sh

Provisions a fresh Ubuntu 26.04 Hetzner Cloud instance for 24/7 operation: removes any default `ubuntu` user, creates `knorr` (`chmod 700 /home/knorr`, passwordless `sudo`, `loginctl enable-linger knorr`), installs `dotfiles/install.sh` as `knorr`, sets locale `en_GB.UTF-8` and timezone `Europe/Berlin`, installs `scripts/software.txt`, system Python (`python3-venv`, `python3-pip`), `aws-cli` (snap), and Docker CE, enables `unattended-upgrades`, `fail2ban`, and `ufw` (OpenSSH only), and hardens SSH (`PermitRootLogin no`, `PasswordAuthentication no`, switching from socket-activated `ssh.socket` to `ssh.service`).

## Desktop

Hyprland compositor with waybar, wofi launcher, hyprlock, hyprpaper, kitty terminal, and solaar for Logitech peripherals.
