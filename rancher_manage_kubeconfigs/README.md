# rancher_manage_kubeconfigs.sh

Manage kubeconfigs from Rancher clusters.

## Usage

```bash
./rancher_manage_kubeconfigs.sh <command>
```

## Commands

### fetch-kubeconfigs
Retrieve kubeconfigs for every Rancher cluster and store them in `~/.kube/`. Requires the Rancher CLI to be installed and authenticated.

```bash
./rancher_manage_kubeconfigs.sh fetch-kubeconfigs
```

### set-env
List all kubeconfig YAML files in `~/.kube/` and emit a shell command to set the `KUBECONFIG` environment variable.

```bash
./rancher_manage_kubeconfigs.sh set-env
```

To apply the environment variable in your current shell:

```bash
eval "$(./rancher_manage_kubeconfigs.sh set-env)"
```

## Requirements

- Bash 4.0+
- Rancher CLI (for `fetch-kubeconfigs`)
- `kubectl` (optional, for using the kubeconfigs)
