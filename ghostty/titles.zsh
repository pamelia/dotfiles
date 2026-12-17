# Keep untrusted branch names and context strings inside the title.
_dotfiles_title() {
  local text=${1//[[:cntrl:]]/}
  printf '\033]2;%s\007' "${text[1,64]}"
}

_dotfiles_prompt_title() {
  emulate -L zsh
  local cluster=$TELEPORT_KUBE_SESSION_CLUSTER region=$TELEPORT_KUBE_SESSION_REGION
  local namespace repo branch label
  local -a info parts
  if [[ -n $cluster || -n $region ]]; then
    label="⎈ ${cluster:-$region}"
    if [[ -n $KUBECONFIG ]] && (( $+commands[kubectl] )); then
      namespace=$(command kubectl config view --minify -o 'jsonpath={.contexts[0].context.namespace}' 2>/dev/null)
      [[ -n $namespace ]] && label+=" / $namespace"
    fi
  elif [[ $PWD == $HOME ]]; then
    label='~'
  elif info=("${(@f)$(command git rev-parse --abbrev-ref HEAD --path-format=absolute --git-common-dir 2>/dev/null)}") &&
       (( ${#info} == 2 )); then
    branch=$info[1]
    repo=${info[2]:h:t}
    if (( ${#repo} >= 30 )) && [[ $repo =~ '^[[:alnum:]]+(-[[:alnum:]]+){2,}$' ]]; then
      parts=("${(@s:-:)repo}")
      repo=
      local part
      for part in "$parts[@]"; do repo+=$part[1]; done
    fi
    label="$repo ⎇ ${branch#*/}"
  else
    label=${PWD:t}
  fi
  _dotfiles_title "${label:-/}"
}

_dotfiles_command_title() {
  # Only display a program and known verbs. Arguments can contain credentials.
  emulate -L zsh
  local -a words
  words=("${(@z)1}")
  [[ $words[1] != *=* ]] || return 0
  local program=${words[1]:t}
  [[ $program == [[:alnum:]_]* && $program != *[^[:alnum:]_.-]* ]] || return 0
  case "$program $words[2]" in
    'go test'|'go build'|'git status'|'git diff'|'cargo test'|'cargo build'|'npm run')
      program+=" $words[2]" ;;
  esac
  _dotfiles_title "⚙ $program"
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _dotfiles_prompt_title
add-zsh-hook preexec _dotfiles_command_title
