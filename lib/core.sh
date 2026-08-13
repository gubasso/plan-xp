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

# The plan directory, resolved once for every verb that takes one. A verb calls
# this and reads the two globals; it never walks, joins, or defaults on its own,
# because two implementations of where the zone is would disagree the first time
# one of them was changed.
#
# The argument is where the walk starts and nothing else, so naming another
# project's directory reaches that project's zone by the same mechanism that
# finds this one's. `init` is not a caller: it writes, and a walk there would let
# it scaffold into a parent project by surprise.
#
# Finding no config is a usage error rather than a failed check. Nothing was
# named and nothing was found, so there is no record to judge, and the
# diagnostic names the directory the walk started from — the one fact that
# explains why it found nothing.
PLAN_PROJECT_ROOT=""
PLAN_ZONE_DIR=""
plan::core::resolve_zone() { # resolve_zone [<dir>]
  local start="${1:-$PWD}" plan_dir
  # A verb takes one positional and no flags of its own, so an option reaching
  # here is a mistake worth naming as one rather than a directory that is
  # missing.
  case "$start" in
    -*) plan::helpers::die -c 2 "expected a plan directory, not an option: $start" ;;
  esac
  [ -d "$start" ] || plan::helpers::die -c 2 "not a directory: $start"

  PLAN_PROJECT_ROOT="$(plan::record::find_root "$start")" || plan::helpers::die -c 2 \
    "no $PLAN_RECORD_CONFIG_NAME found from $start upward; name a plan directory or run inside a project"

  plan_dir="$(plan::record::config_value \
    "$PLAN_PROJECT_ROOT/$PLAN_RECORD_CONFIG_NAME" plan_dir)"
  [ -n "$plan_dir" ] || plan::helpers::die \
    "$PLAN_PROJECT_ROOT/$PLAN_RECORD_CONFIG_NAME declares no plan_dir"

  PLAN_ZONE_DIR="$PLAN_PROJECT_ROOT/${plan_dir%/}"
  [ -d "$PLAN_ZONE_DIR" ] || plan::helpers::die \
    "plan_dir '$plan_dir' names no directory under $PLAN_PROJECT_ROOT"
}
