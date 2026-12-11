# infra-proxmox

OpenTofu checks node membership through the API at `https://pve02.e10.au:8006/`.
The default plan works while `pve02` is standalone; it does not contact or
rename the existing node.

| DNS name | Proxmox node name | Role |
| --- | --- | --- |
| `pve01.e10.au` | `pve` | Existing node; keep its name and workloads |
| `pve02.e10.au` | `pve02` | New node; joins the existing node's cluster |

## Bootstrap pve02

1. Install Proxmox VE on the new host with hostname `pve02.e10.au` and a
   stable management IP. Check that `hostname -s` returns `pve02` and that
   the FQDN resolves to that IP on the node and on the machine running Tofu.
2. Trust the node's API certificate on the Tofu machine (for the default
   certificate, trust the Proxmox CA). Provide a read-only API token on the
   standalone node with audit access to the nodes, e.g. `PVEAuditor` at `/`
   with propagation for both user and privilege-separated token.
3. From this directory, use OpenTofu 1.13.11 and supply the token in
   `user@realm!tokenid=secret` format. In Bash:

   ```bash
   read -rsp 'Proxmox API token: ' PROXMOX_VE_API_TOKEN; echo
   export PROXMOX_VE_API_TOKEN
   tofu init
   tofu validate
   tofu plan
   ```

The `nodes` output in the plan should show `pve02` online. No apply is needed;
this configuration observes the hosts rather than installing or changing them.

## Join the two nodes when ready

Cluster creation and membership use [Proxmox Cluster Manager](https://pve.proxmox.com/pve-docs/pvecm.1.html),
not the OpenTofu provider. Run the following as root on the **indicated host**:

1. **On the existing `pve`:** Run `pvecm status`. If it is already clustered,
   keep that cluster. Only if it is standalone, initialize the cluster there
   with `pvecm create <cluster-name>` (substitute the desired name). Never
   create a separate cluster on `pve02`.
2. **Before joining:** Use matching Proxmox VE versions, synchronized clocks,
   and mutually reachable cluster addresses. Ensure the joining `pve02` has
   no VMs or containers and back up any local configuration you need: joining
   replaces its `/etc/pve` configuration with the existing cluster's.
3. **On `pve02`:** Run `pvecm add <pve-cluster-IP>` using the existing
   node's cluster IP. Verify the peer certificate fingerprint and authenticate
   to the existing node when prompted. If cluster traffic uses a separate
   network, specify `--link0 <pve02-cluster-IP>` for the joining node.
4. **Verify:** Run `pvecm nodes` and `pvecm status`. Expect members `pve` and
   `pve02` and a quorate cluster. With two votes and no external QDevice,
   both nodes must be online for quorum.

On the Tofu machine, trust the cluster CA if it changed and switch to a token
from the existing cluster; standalone credentials on `pve02` are not retained.
Run `tofu plan -var='require_two_node_cluster=true'` to verify both members
through the same endpoint. To keep this check enabled for future plans, put
`require_two_node_cluster = true` in a local `terraform.tfvars`.
