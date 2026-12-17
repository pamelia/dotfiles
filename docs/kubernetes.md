# Kubernetes shortcuts

Use the usual login flow first. These commands inherit the current kubeconfig
and pin the context for each invocation. They do not switch contexts or
write kubeconfig. Pass a namespace to limit discovery when cluster-wide
pod listing is unavailable.

| Command | Action |
| --- | --- |
| `kpick [namespace]` or Ctrl-X Ctrl-K | Preview current status, restarts and recent events. Enter prints the last 100 log lines per container. |
| `klog [namespace]` | Select pods with Tab, then Enter to follow their logs with Stern. Select one namespace at a time. |
| `kpodsh [namespace] [shell]` | Choose a pod and container, then start a shell. The default is `/bin/sh`. |
| `kview [namespace]` | Open K9s in read-only mode. |
| `kimages [namespace]` | Search namespace, pod, container and image. Pipe to another command for TSV output. |

The pickers use fzf. Image queries require jq. Escape cancels a picker.
The original `get_pod_images` function remains available to scripts.

For a red Kubernetes segment, set an exact comma-separated list of production
context names in your private `~/.zshrc.local`, for example
`export KUBE_PROD_CONTEXTS='prod-east,prod-west'`. Match the full names from
`kubectl config get-contexts -o name`, including any domain. This color is a
visual cue only. It does not change permissions.
