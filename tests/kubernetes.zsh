#!/usr/bin/env zsh
# Exercise the helpers without credentials or network access.
set -eu
source "${0:A:h:h}/zsh/kubernetes.zsh"
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
cd "$sandbox"
export KUBECONFIG="$sandbox/nonexistent"
path=("$sandbox" /usr/bin /bin /opt/homebrew/bin /usr/local/bin)
cat >kubectl <<'STUB'
#!/bin/sh
echo "$*" >>calls
case "$*" in
  'config current-context') echo demo ;;
  '--context=demo get pods '*'-o json')
    echo '{"items":[{"metadata":{"namespace":"dev","name":"app"},"spec":{"containers":[{"name":"web","image":"app:v1"}]}}]}' ;;
  '--context=demo get pods '*) printf 'NS POD PHASE\ndev a.1 Running\n%s b Running\n' "${SECOND_NS:-dev}" ;;
  *'get pod '*jsonpath*) echo web ;;
  *' exec '*|*' logs '*) echo "$*" ;;
  *) exit 2 ;;
esac
STUB
cat >fzf <<'STUB'
#!/bin/sh
if [ "$CANCEL" = yes ]; then cat >/dev/null; exit 130; fi
case "$*" in
  *--no-multi*--preview*) sed -n 2p ;;
  *--multi*--preview*) sed 1d ;;
  *) cat ;;
esac
STUB
printf '%s\n' '#!/bin/sh' 'echo "$*"' > stern
cp stern k9s
chmod +x kubectl fzf stern k9s
[[ $(kpick dev) == '--context=demo -n dev logs a.1 --all-containers --prefix --tail=100' ]]
[[ $(klog) == '--context demo --namespace dev --tail 100 ^(a[.]1|b)$' ]]
[[ $(kpodsh dev) == '--context=demo -n dev exec -it a.1 -c web -- /bin/sh' ]]
[[ $(kview dev) == '--readonly --context demo -n dev' ]]
[[ $(kimages) == $'dev\tapp\tweb\tapp:v1' ]]
if SECOND_NS=other klog 2>/dev/null; then exit 1; fi
: >calls
if CANCEL=yes kpodsh; then exit 1; fi
if grep -q ' exec ' calls; then exit 1; fi
