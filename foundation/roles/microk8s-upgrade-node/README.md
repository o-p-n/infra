# microk8s-upgrade-node

Upgrade an existing MicroK8s snap installation in place. Included from
the `public-upgrade.yaml` play (after `microk8s-detect`), which runs
with `serial: 1` so nodes are upgraded strictly one at a time and the
cluster retains quorum throughout.

For each host that `microk8s-detect` reports as installed and outdated,
the role:

1. Drains the node (`kubectl drain`, ignoring daemonsets and force-deleting emptydir data).
2. Upgrades the snap with `snap refresh microk8s --channel={{ microk8s_version }}`.
3. Waits for MicroK8s to become ready again.
4. Uncordons the node.

Hosts that are missing MicroK8s or already on the target channel skip
all tasks; `public-main.yaml` handles installing missing nodes.

## Facts consumed

Set by the `microk8s-detect` role:

| Fact | Description |
|---|---|
| `microk8s_installed` | Whether the `microk8s` snap is installed |
| `microk8s_installed_channel` | The snap's tracking channel |
| `microk8s_outdated` | Installed and on a channel different from `microk8s_version` (any mismatch, including hosts on a newer channel) |

## Variables

| Variable | Description |
|---|---|
| `microk8s_version` | Snap channel to refresh to (e.g., `1.36/stable`) |
