locals {
  # Keys are Proxmox node names, not necessarily the short form of the DNS name.
  node_fqdns = {
    pve   = "pve01.e10.au"
    pve02 = "pve02.e10.au"
  }
}

provider "proxmox" {
  endpoint = "https://${local.node_fqdns.pve02}:8006/"
  insecure = false
}

variable "require_two_node_cluster" {
  description = "Require the API to report exactly pve and pve02 after the cluster join."
  type        = bool
  default     = false
}

data "proxmox_virtual_environment_nodes" "cluster" {
  lifecycle {
    postcondition {
      condition     = contains(self.names, "pve02")
      error_message = "Expected the pve02 API to report node pve02; it returned: ${join(", ", self.names)}."
    }
    postcondition {
      condition     = !var.require_two_node_cluster || toset(self.names) == toset(keys(local.node_fqdns))
      error_message = "Expected cluster members pve and pve02; the API returned: ${join(", ", self.names)}."
    }
  }
}

output "nodes" {
  description = "Nodes actually reported by the pve02 API, keyed by Proxmox node name."
  value = {
    for i, name in data.proxmox_virtual_environment_nodes.cluster.names : name => {
      fqdn   = lookup(local.node_fqdns, name, null)
      online = data.proxmox_virtual_environment_nodes.cluster.online[i]
    }
  }
}
