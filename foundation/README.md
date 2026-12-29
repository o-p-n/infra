# Foundation - Basic Infrastructure

Kubernetes cluster environments for `outer-planes.casa`.

This directory contains infrastructure for provisioning and configuring Kubernetes clusters across different environments. The foundation supports two environments:

- **local** — a local KinD cluster with a built-in container registry.
- **public** — a MicroK8s cluster on remote hosts.

## PREREQUISITES

The following must be installed and running on the target host(s) before running the playbooks:

- **SSH** server and agent running
- **Python** version `3.10` or higher

Additionally, each environment has its own prerequisites.

### `local` Environment Prerequisites

- **docker** engine version `29.0.0` or higher 
- **kind** version `0.31.0` or higher
- **kubectl** version `1.34.0` or higher

### `public` Environment Prerequisites

- **snap** installed and configured

## SUPPORT

The **`container`** (./container/) module provisions an Ansible execution environment as a Docker container.

## GETTING STARTED

Build or update the Ansible container then run the playbook for the desired environment:

```bash
cd foundation/container && make build
./run.sh playbook local-main
```

## USING

> [!IMPORTANT]
> The Ansible container cannot prompt for passwords; this can prevent it from connecting to your local development machine (which it does over SSH). Work around this by using SSH keys and preloading your key with `ssh-add`:
>
> ```
> ssh-add ~/.ssh/id_ed25519
> ```

The playbooks, inventories, and group variables are named for their respective environment.

- **inventory**
  - `local` — the local machine
  - `public` — the remote hosts by name
- **playbooks** — named `{environment}-{stage}.yaml`
  - `local-main` — set up the local KinD cluster
  - `public-upgrade` — upgrade outdated MicroK8s installations, one node at a time
  - `public-main` — install, configure, and join MicroK8s on the remote hosts

### Running Playbooks

Apply the playbook for a given environment and stage:

```bash
./run.sh playbook local-main
```

Apply a specific tag or skip certain tasks

```bash
./run.sh playbook public-main --tags microk8s-install
./run.sh playbook public-main --skip-tags microk8s-join
```
Run with extra variables:

```bash
./run.sh playbook local-main -e kind_node_count=2
```

### Running the Full Cluster Set

The `cluster` command runs an environment's stages in order (`upgrade`,
then `main`) as a single run, so a failed upgrade aborts before any
installation or join work begins. Stages without a playbook file are
skipped (`local` has no upgrade stage).

```bash
./run.sh cluster public
./run.sh cluster local
```

Extra `ansible-playbook` arguments pass through:

```bash
./run.sh cluster public -e kubernetes_minor=36
```

### Upgrading MicroK8s

Upgrading is automatic: `./run.sh cluster public` runs the
`public-upgrade` stage first, which detects each node's installed
MicroK8s channel and upgrades only the outdated nodes — drain, `snap
refresh microk8s`, wait for ready, uncordon — strictly one node at a
time so the cluster keeps quorum. Nodes missing MicroK8s or already on
the target channel are skipped; the `public-main` stage that follows
installs missing nodes and reconciles configuration and cluster
membership across the full host list.

The target channel is derived from `kubernetes_version_short` (see
`microk8s_version` in the `public` variables below). To upgrade toward
a new minor version:

```bash
./run.sh cluster public -e kubernetes_minor=36
```

To upgrade only, without the install/config/join stage:

```bash
./run.sh playbook public-upgrade
```

### Running Ad-Hoc Commands

Execute ad-hoc Ansible commands against the inventory:

```bash
./run.sh run all -m ping
./run.sh run local -a "systemctl status docker"
```

### Ansible execution environment shell

Start an interactive shell within the Ansible container:

```bash
./run.sh shell
```

## CONFIGURING

### Global variables

Edit `group_vars/all.yaml` to customize:

| Variable | Description |
|---|-|
| `kubernetes_major` | Major version of Kubernetes |
| `kubernetes_minor` | Minor version of Kubernetes |
| `kubernetes_patch` | Patch version of Kubernetes |
| `kubernetes_version_short` | Short version string of Kubernetes |
| `kubernetes_version_full` | Full version string of Kubernetes |

### `local` variables

Edit `group_vars/local.yaml` to customize:

| Variable | Description |
|---|-|
| `temp_dir` | Temporary directory for intermediate files |
| `remote_path` | Remote PATH for executable locations |
| `kind_cluster_name` | Name of the KinD cluster |
| `kind_kubernetes_version` | Kubernetes version for KinD nodes |
| `kind_node_image` | Image for KinD nodes |
| `kind_node_count` | Number of worker nodes |
| `kubectl_version` | kubectl client version |
| `registry_host` | Hostname for the registry |
| `registry_host_port` | Host port for the registry |
| `registry_container_port` | Internal port of the registry container |
| `registry_container_name` | Name of the registry container |
| `registry_image` | Registry container image |

### `public` variables

Edit `group_vars/public.yaml` to customize:

| Variable | Description |
|---|-|
| `microk8s_domain` | Domain used for MicroK8s configuration |
| `microk8s_version` | MicroK8s version (e.g., `1.34/stable`) |

