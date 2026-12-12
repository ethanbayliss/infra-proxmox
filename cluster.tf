locals {
  # Keys are Proxmox node names, not necessarily the short form of the DNS name.
  node_fqdns = {
    pve01   = "pve01.e10.au"
    pve02 = "pve02.e10.au"
  }
}
