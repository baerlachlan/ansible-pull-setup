#!/usr/bin/env bash
set -euo pipefail

REPO_SSH="git@github.com:baerlachlan/ansible.git"
BRANCH="main"
CHECKOUT_DIR="/var/lib/ansible-pull/ansible"

sudo apt-get update
sudo apt-get install -y git openssh-client ansible

# Root SSH setup because the systemd service runs as root.
sudo mkdir -p /root/.ssh
sudo chmod 700 /root/.ssh

if [[ ! -f /root/.ssh/id_ansible_pull ]]; then
  sudo ssh-keygen -t ed25519 -N "" -f /root/.ssh/id_ansible_pull
  echo
  echo "Add this public key as a read-only deploy key on git@github.com:baerlachlan/ansible.git, then re-run:"
  sudo cat /root/.ssh/id_ansible_pull.pub
  echo
  exit 1
fi

# Trust GitHub host key and avoid accumulating duplicate entries.
sudo touch /root/.ssh/known_hosts
if ! sudo ssh-keygen -F github.com -f /root/.ssh/known_hosts >/dev/null; then
  sudo ssh-keyscan -H github.com | sudo tee -a /root/.ssh/known_hosts >/dev/null
fi
sudo chmod 600 /root/.ssh/known_hosts

# Initial apply. The private repo installs and enables the ongoing systemd timer.
sudo env GIT_SSH_COMMAND="ssh -i /root/.ssh/id_ansible_pull -o IdentitiesOnly=yes" ansible-pull \
  -U "$REPO_SSH" \
  -C "$BRANCH" \
  -i hosts \
  -d "$CHECKOUT_DIR"
