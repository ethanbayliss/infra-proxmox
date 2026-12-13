variable "pve02_ssh_host" {
  description = "SSH address of the pve02 node."
  type        = string
  default     = "pve02.e10.au"
}

variable "pve02_ssh_host_key" {
  description = "Pinned SSH host public key for pve02, so provisioners refuse to connect to an impersonated host. ECDSA because that's the algorithm Tofu's SSH client negotiates."
  type        = string
  default     = "ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBBlTT+jw1uf/mqXB0BIph4Pu/ULjsGp5sa5xBA6ZOX8efMRjKGoutcZlhLQr1AErG1SzOzHAwXvGU1ApdKKK8aQ="
}

variable "proxmox_ssh_user" {
  description = "SSH user for node provisioning (needs root to write under /usr/local/bin and /etc/apt)."
  type        = string
  default     = "root"
}

variable "proxmox_ssh_password" {
  description = "SSH password for proxmox_ssh_user. Only used to bootstrap root_authorized_key onto a fresh node; everything else authenticates via the SSH agent."
  type        = string
  sensitive   = true
  default     = null
}

variable "root_authorized_key" {
  description = "Public key (id_ed25519_old from the Bitwarden SSH agent) granted root SSH access to the nodes."
  type        = string
  default     = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPzMTlTh4gZzmgGX0PNcJ+DfFTvVtqa7d65zPW4LPVYd id_ed25519_old"
}

variable "ssh_agent_identity" {
  description = "Agent key (by comment) used for SSH once bootstrapped. Pinned so other agent keys don't burn sshd's MaxAuthTries."
  type        = string
  default     = "id_ed25519_old"
}
