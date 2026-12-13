# Appends rather than overwrites: root's authorized_keys symlinks to the
# cluster-shared /etc/pve/priv/authorized_keys, which holds the node keys
# Proxmox needs for intra-cluster SSH.
resource "terraform_data" "pve02_root_authorized_key" {
  triggers_replace = [var.root_authorized_key]

  connection {
    type     = "ssh"
    host     = var.pve02_ssh_host
    host_key = var.pve02_ssh_host_key
    user     = var.proxmox_ssh_user
    password = var.proxmox_ssh_password
    agent    = false
    timeout  = "30s"
  }

  provisioner "remote-exec" {
    inline = [
      "grep -qxF '${var.root_authorized_key}' /root/.ssh/authorized_keys || echo '${var.root_authorized_key}' >> /root/.ssh/authorized_keys",
    ]
  }
}
