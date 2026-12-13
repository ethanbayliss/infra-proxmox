# Repo
This repo is a single user repo. Always push to main and retain git history. Before making any change pull main. Make commit comments meaningful and concise with the "why" of each change.

# Tofu/Terraform
Use the latest Tofu version in this repository and try to update the providers every time you make a change. Always pin the version to a static version and respect lockfiles though.

# pve vs pve02
Do not ever perform any actions on the pve.e10.au node. This is the existing first node running production workloads. During the course of this repository you will be required to migrate workloads over to the pve02 node inside of a cluster then have the first node decommissed and reimaged as pve01 to then join the proxmox cluster again. Do not ever touch production workloads without explicit approval.
