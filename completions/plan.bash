# bash completion for plan.
#
# The verb list is read from the program rather than hard-coded, so a build that
# ships a different set completes that set. A completion that promises a verb the
# binary does not carry is worse than no completion.
_plan_completions() {
  local cur prev verbs
  cur="${COMP_WORDS[COMP_CWORD]}"
  prev="${COMP_WORDS[COMP_CWORD - 1]}"

  if [ "$COMP_CWORD" -eq 1 ]; then
    verbs="$(plan help 2>/dev/null \
      | awk '/^commands in this build:/ { grab = 1; next }
           grab && /^$/ { exit }
           grab { print $1 }')"
    mapfile -t COMPREPLY < <(compgen -W "$verbs --help --version" -- "$cur")
    return 0
  fi

  # A verb's own flags are completed only where they mean something, so the flag
  # set stays a property of the verb rather than of the program.
  if [ "${COMP_WORDS[1]}" = init ]; then
    case "$prev" in
      --root | --plan-dir) mapfile -t COMPREPLY < <(compgen -d -- "$cur") ;;
      --iteration-start) COMPREPLY=() ;;
      *)
        mapfile -t COMPREPLY < <(compgen -W \
          '--root --plan-dir --iteration-start --markdownlint --print-hooks --dry-run' \
          -- "$cur")
        ;;
    esac
    return 0
  fi

  # The plan directory is optional on the verbs that read the record — the zone
  # is discovered when it is absent — so what completes here is a directory, and
  # completing one is an offer rather than a demand.
  case "${COMP_WORDS[1]}" in
    next | validate) mapfile -t COMPREPLY < <(compgen -d -- "$cur") ;;
    *)
      case "$prev" in
        --help | --version) COMPREPLY=() ;;
        *) mapfile -t COMPREPLY < <(compgen -f -- "$cur") ;;
      esac
      ;;
  esac
}

complete -F _plan_completions plan
