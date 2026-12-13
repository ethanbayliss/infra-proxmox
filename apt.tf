# Points apt at the no-subscription Proxmox/Ceph repos (enterprise needs a
# subscription and 401s) and the AU Debian mirror for faster downloads.
# security.debian.org stays as-is: ftp.au.debian.org doesn't carry
# debian-security.
resource "terraform_data" "pve02_apt_sources" {
  triggers_replace = [
    for f in sort(fileset("${path.module}/files/apt", "*.sources")) : filesha256("${path.module}/files/apt/${f}")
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

  # Trailing slash uploads the directory's contents rather than the directory.
  provisioner "file" {
    source      = "${path.module}/files/apt/"
    destination = "/etc/apt/sources.list.d"
  }

  # Error-Mode=any fails the apply if any repo is unreachable or unauthorized.
  provisioner "remote-exec" {
    inline = [
      "chmod 644 /etc/apt/sources.list.d/*.sources",
      "apt-get -q update -o APT::Update::Error-Mode=any",
    ]
  }
}
