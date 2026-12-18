# microk8s-upgrade

Upgrade an existing MicroK8s snap installation in place.

For each host, the role:

1. Checks whether the `microk8s` snap is installed; hosts without it are skipped (fresh installs are handled by `microk8s-install`).
2. Drains the node (`kubectl drain`, ignoring daemonsets and force-deleting emptydir data).
3. Upgrades the snap with `sudo snap refresh microk8s --channel={{ microk8s_version }}`.
4. Waits for MicroK8s to become ready again.
5. Uncordons the node.

The `public` playbook engages `serial: 1` (one host per play batch) only
when the `microk8s-upgrade` tag is selected, so nodes are upgraded strictly
one at a time and the cluster retains quorum throughout.

## Variables

| Variable | Description |
|---|---|
| `microk8s_version` | Snap channel to refresh to (e.g., `1.34/stable`) |

## Tags

- `microk8s-upgrade` — all upgrade tasks

Hosts without an existing MicroK8s install skip the upgrade tasks; the
`public` playbook runs the regular `microk8s-install` tasks for
those hosts immediately afterwards.
