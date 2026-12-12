terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.125.2"
    }
  }
}

provider "proxmox" {
  endpoint = "https://${local.node_fqdns.pve02}:8006/"
  insecure = false
}
