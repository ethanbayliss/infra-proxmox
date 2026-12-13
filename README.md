# infra-proxmox

## Node init
- add ssh key (`ssh.tf`): the one password-authenticated step; appends `id_ed25519_old` to root's authorized_keys. Everything else uses the Bitwarden SSH agent and depends on it.
- apt sources (`apt.tf`): pve-no-subscription + Ceph no-subscription repos, enterprise disabled, Debian via ftp.au.debian.org
- remove subscription nag (`nag.tf`): installs `files/pve-remove-nag.sh` and a dpkg hook that re-applies it after upgrades

## Usage
```sh
export SSH_AUTH_SOCK=~/.ssh/agent.sock
tofu plan
```

Bootstrapping a freshly installed node (or changing `root_authorized_key`) needs the root password once:
```sh
set -a; . ./.env; set +a
export TF_VAR_proxmox_ssh_password=$PROXMOX_SSH_PASSWORD
tofu apply
```
