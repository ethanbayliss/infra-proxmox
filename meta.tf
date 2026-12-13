provider "proxmox" {
  endpoint = "https://pve02.e10.au:8006/"
  insecure = false

  # Agent auth (socket from SSH_AUTH_SOCK). username comes from the bootstrap
  # resource so any provider SSH action waits until the key is authorized.
  ssh {
    agent    = true
    username = terraform_data.pve02_root_authorized_key.output
  }
}
