# microk8s-detect

Detect the state of the MicroK8s snap on each host so later stages can
decide what to do. Included at the start of the `public-upgrade` and
`public-main` plays.

## Facts set

| Fact | Description |
|---|---|
| `microk8s_installed` | Whether the `microk8s` snap is installed |
| `microk8s_installed_channel` | The snap's tracking channel (e.g., `1.34/stable`), empty when not installed |
| `microk8s_outdated` | Installed and tracking a channel different from `microk8s_version` (any mismatch, in either direction — the target channel is authoritative) |

`microk8s_version` (the target snap channel) is expected to be provided
by group variables.

The installed channel is read from `snap info` (the `tracking:` line)
because `snap list` can report the tracking channel as `latest/stable`
even when a specific channel is configured.
