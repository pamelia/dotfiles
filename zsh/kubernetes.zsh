# Keep the selected context for the entire operation, including fzf previews.
_dotfiles_pods() {
  emulate -L zsh
  setopt pipefail
  local -x PICK_CONTEXT=$1
  local -a scope=(-A)
  [[ -n $2 ]] && scope=(-n "$2")
  command kubectl --context="$PICK_CONTEXT" get pods "$scope[@]" \
    -o 'custom-columns=NS:.metadata.namespace,POD:.metadata.name,PHASE:.status.phase' |
    fzf --header-lines=1 --prompt="$PICK_CONTEXT > " "$3" --preview '
      kubectl --context="$PICK_CONTEXT" -n {1} get pod {2} -o wide
      kubectl --context="$PICK_CONTEXT" -n {1} events --for pod/{2} | tail -20'
}

kpick() {
  emulate -L zsh
  local ctx row ns pod phase
  ctx=$(command kubectl config current-context) || return
  row=$(_dotfiles_pods "$ctx" "$1" --no-multi) || return
  read -r ns pod phase <<< "$row"
  [[ -n $pod ]] || return 1
  command kubectl --context="$ctx" -n "$ns" logs "$pod" --all-containers --prefix --tail=100
}

klog() {
  emulate -L zsh
  if (( ! $+commands[stern] )); then
    print -u2 'klog requires stern'
    return 1
  fi
  local ctx rows row ns pod phase target
  local -a names
  ctx=$(command kubectl config current-context) || return
  rows=$(_dotfiles_pods "$ctx" "$1" --multi) || return
  for row in "${(@f)rows}"; do
    read -r ns pod phase <<< "$row"
    [[ -n $target ]] || target=$ns
    if [[ $ns != $target || -z $pod ]]; then
      print -u2 'Select pods from a single namespace'
      return 1
    fi
    names+=("${pod//./[.]}")
  done
  (( ${#names} )) || return 1
  command stern --context "$ctx" --namespace "$target" --tail 100 "^(${(j:|:)names})$"
}

# Leave the system KornShell command (ksh) available.
kpodsh() {
  emulate -L zsh
  setopt pipefail
  local ctx row ns pod phase container
  ctx=$(command kubectl config current-context) || return
  row=$(_dotfiles_pods "$ctx" "$1" --no-multi) || return
  read -r ns pod phase <<< "$row"
  [[ -n $pod ]] || return 1
  container=$(command kubectl --context="$ctx" -n "$ns" get pod "$pod" \
    -o 'jsonpath={range .spec.containers[*]}{.name}{"\n"}{end}' |
    fzf --no-multi --prompt="$ctx / $ns / $pod > ") || return
  [[ -n $container ]] || return 1
  command kubectl --context="$ctx" -n "$ns" exec -it "$pod" -c "$container" -- "${2:-/bin/sh}"
}

kview() {
  emulate -L zsh
  local ctx
  local -a scope
  ctx=$(command kubectl config current-context) || return
  [[ -n $1 ]] && scope=(-n "$1")
  command k9s --readonly --context "$ctx" "$scope[@]"
}

kimages() {
  emulate -L zsh
  setopt pipefail
  local ctx
  local -a scope=(-A) display=(cat)
  ctx=$(command kubectl config current-context) || return
  [[ -n $1 ]] && scope=(-n "$1")
  if [[ -t 1 ]]; then
    display=(fzf --multi --prompt="$ctx / images > ")
  fi
  command kubectl --context="$ctx" get pods "$scope[@]" -o json |
    jq -r '.items[] | .metadata as $m |
      (.spec.initContainers[]?, .spec.containers[], .spec.ephemeralContainers[]?) |
      [$m.namespace, $m.name, .name, .image] | @tsv' |
    "$display[@]"
}

_dotfiles_pick_pod() {
  zle push-line
  BUFFER=kpick
  zle accept-line
}
zle -N _dotfiles_pick_pod
bindkey '^X^K' _dotfiles_pick_pod
