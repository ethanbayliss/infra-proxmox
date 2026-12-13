# infra-proxmox

## Node init
- add ssh key
- remove subscription nag (`nag.tf`): installs `files/pve-remove-nag.sh` and a dpkg hook that re-applies it after upgrades

## Usage
```sh
set -a; . ./.env; set +a
export TF_VAR_proxmox_ssh_user=$PROXMOX_SSH_USER TF_VAR_proxmox_ssh_password=$PROXMOX_SSH_PASSWORD
tofu plan
```
