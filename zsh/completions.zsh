# Load the SDK's bash completion bridge only on the first Tab.
[[ -f ~/google-cloud-sdk/path.zsh.inc ]] && source ~/google-cloud-sdk/path.zsh.inc
if [[ -r ~/google-cloud-sdk/completion.zsh.inc ]]; then
  _dotfiles_gcloud_completion() {
    source ~/google-cloud-sdk/completion.zsh.inc || return 1
    local handler=${_comps[$words[1]]}
    [[ -n $handler && $handler != _dotfiles_gcloud_completion ]] && ${(z)handler} "$@"
  }
  compdef _dotfiles_gcloud_completion gcloud bq gsutil
fi

# Prefer packaged completions. For other installs, generate once per binary
# update, on demand. Publish atomically when several shells start together.
_dotfiles_completion() {
  local tool=${words[1]:t} generator=completion
  [[ $tool == argo || $tool == but ]] || return 1
  local dir="${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles/completions"
  local file="$dir/_$tool" tmp
  [[ $tool == but ]] && generator=completions
  if [[ ! -s $file || $commands[$tool] -nt $file ]]; then
    mkdir -p -m 700 "$dir" || return 1
    tmp=$(mktemp "$file.XXXXXX") || return 1
    if ! command "$tool" "$generator" zsh > "$tmp" || [[ ! -s $tmp ]]; then
      rm -f "$tmp"
      return 1
    fi
    mv -f "$tmp" "$file" || return 1
  fi
  source "$file" || return 1
  "_$tool" "$@"
}
for tool in argo but; do
  if (( $+commands[$tool] )) && [[ -z ${_comps[$tool]:-} ]]; then
    compdef _dotfiles_completion "$tool"
  fi
done
unset tool
