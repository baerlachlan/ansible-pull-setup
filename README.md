# Ansible Pull Setup

Public bootstrap script for machines managed by the private `git@github.com:baerlachlan/ansible.git` repo.

The script contains no private keys or credentials. It generates `/root/.ssh/id_ansible_pull` locally, prints the public key, and exits so the key can be added to the private repo as a read-only deploy key.

## Usage

```bash
wget https://raw.githubusercontent.com/baerlachlan/ansible-pull-setup/main/setup-ansible-pull.sh
sudo bash setup-ansible-pull.sh
```

On the first run, add the printed public key to `git@github.com:baerlachlan/ansible.git` as a read-only deploy key, then run the script again.

The second run pulls and applies the private Ansible repo with `ansible-pull`; ongoing runs are handled by the systemd timer installed by that private repo.
