# Installs pve-remove-nag.sh plus a dpkg hook that re-runs it, so the
# subscription nag stays gone after proxmox-widget-toolkit upgrades.
resource "terraform_data" "pve02_remove_nag" {
  triggers_replace = [
    filesha256("${path.module}/files/pve-remove-nag.sh"),
    filesha256("${path.module}/files/no-nag-script"),
  ]

  depends_on = [terraform_data.pve02_root_authorized_key]

  connection {
    type           = "ssh"
    host           = var.pve02_ssh_host
    host_key       = var.pve02_ssh_host_key
    user           = var.proxmox_ssh_user
    agent          = true
    agent_identity = var.ssh_agent_identity
    timeout        = "30s"
  }

  provisioner "file" {
    source      = "${path.module}/files/pve-remove-nag.sh"
    destination = "/usr/local/bin/pve-remove-nag.sh"
  }

  provisioner "file" {
    source      = "${path.module}/files/no-nag-script"
    destination = "/etc/apt/apt.conf.d/no-nag-script"
  }

  provisioner "remote-exec" {
    inline = [
      "chmod 755 /usr/local/bin/pve-remove-nag.sh",
      "chmod 644 /etc/apt/apt.conf.d/no-nag-script",
      "/usr/local/bin/pve-remove-nag.sh",
    ]
  }
}
