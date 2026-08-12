# shellcheck shell=bash
: 'desc: global flag parsing, verb dispatch, and the program entry point'

# Global flags are parsed here and nowhere else. A verb sees only its own
# arguments, so no verb has to know that --help exists at the top level.
plan::main() { # main <args...>
  local verb

  while [ "$#" -gt 0 ]; do
    case "$1" in
      -h | --help)
        plan::loader::load help
        plan::cmd::help
        return 0
        ;;
      -V | --version)
        plan::loader::load version
        plan::cmd::version
        return 0
        ;;
      --)
        shift
        break
        ;;
      -*)
        plan::helpers::die -c 2 \
          "unknown option '$1'; run 'plan help' for usage"
        ;;
      *) break ;;
    esac
  done

  # No verb is not an error. A bare invocation is someone finding out what the
  # program does, and answering that is exactly what help is for.
  if [ "$#" -eq 0 ]; then
    plan::loader::load help
    plan::cmd::help
    return 0
  fi

  verb="$1"
  shift
  plan::loader::load "$verb"
  "plan::cmd::${verb}" "$@"
}
