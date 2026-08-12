# shellcheck shell=bash
: 'desc: diagnostics, exit-code discipline, and temp-state helpers, sourced eagerly'

# stdout carries data and stderr carries terminal UX. That split is what lets a
# reader pipe a verb into another program without a diagnostic contaminating the
# stream, and it is why nothing below ever writes to stdout.
plan::helpers::log() { # log <message...>
  printf 'plan: %s\n' "$*" >&2
}

plan::helpers::warn() { # warn <message...>
  printf 'plan: warning: %s\n' "$*" >&2
}

plan::helpers::err() { # err <message...>
  printf 'plan: error: %s\n' "$*" >&2
}

# The exit codes are part of the interface, not an implementation detail:
#   0  the command did what was asked
#   1  a check the command performs did not hold
#   2  the invocation itself was wrong
# die defaults to 1 and takes an explicit code, so a usage error is never
# reported as a failed check and a caller can branch on the difference.
plan::helpers::die() { # die [-c CODE] <message...>
  local code=1
  if [ "${1:-}" = -c ]; then
    code="$2"
    shift 2
  fi
  plan::helpers::err "$*"
  exit "$code"
}

# A missing dependency is an invocation error, so it exits 2 and names every
# missing tool at once rather than failing on the first and hiding the rest.
plan::helpers::require() { # require <command...>
  local cmd
  local -a missing=()
  for cmd in "$@"; do
    command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
  done
  [ "${#missing[@]}" -eq 0 ] \
    || plan::helpers::die -c 2 "missing required command(s): ${missing[*]}"
}

# Temp state is always trapped. An interrupted run leaves nothing behind, which
# matters because a verb may build a scratch copy of a plan zone.
plan::helpers::mktemp_dir() {
  local dir
  dir="$(mktemp -d "${TMPDIR:-/tmp}/plan-xp.XXXXXX")"
  # shellcheck disable=SC2064  # expand now: the trap must name this run's directory
  trap "rm -rf -- '$dir'" EXIT INT TERM
  printf '%s\n' "$dir"
}

# The version string has one authoring source, the VERSION file, and two homes:
# beside the checkout root, and under the data directory once installed.
plan::helpers::version_string() {
  local candidate
  for candidate in "$PLAN_XP_SHARE_DIR/VERSION" "$PLAN_XP_ROOT/VERSION"; do
    if [ -f "$candidate" ]; then
      tr -d '[:space:]' <"$candidate"
      printf '\n'
      return 0
    fi
  done
  plan::helpers::die "no VERSION file found beside the program"
}
