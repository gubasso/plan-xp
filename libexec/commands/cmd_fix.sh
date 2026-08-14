# shellcheck shell=bash
: 'desc: plan fix — repair the orders the record can derive'

# The one verb that writes. It changes nothing about what the repair does: the
# four guarantees are the writer's, and this verb is the name it is reached by.
#
# Deterministic, identity-preserving on legal input, idempotent, and
# non-canonical — the repair fixes the orders a rule decides and leaves every
# spelling a person chose. It never moves an entry between lanes, because lane
# membership is a decision and not an order.
#
# No hook invokes it. A gate that repaired what it was measuring could not fail.

plan::cmd::fix() { # fix [--slots] [<plan-dir>]
  local mode=--rank-fix
  local -a rest=()

  while [ "$#" -gt 0 ]; do
    case "$1" in
      --slots)
        mode=--rank-slots
        shift
        ;;
      --help)
        plan::cmd::fix::usage
        return 0
        ;;
      --*) plan::helpers::die -c 2 "fix: unknown option $1" ;;
      *)
        rest+=("$1")
        shift
        ;;
    esac
  done

  [ "${#rest[@]}" -le 1 ] || plan::helpers::die -c 2 "fix takes at most one plan directory"
  plan::core::resolve_zone "${rest[0]:-}"

  plan::fix::lint "$mode" "$PLAN_ZONE_DIR"
}

plan::cmd::fix::usage() {
  printf 'usage: plan fix [--slots] [PLAN_DIR]\n\n'
  printf '  (no flag)  repair the orders the record derives, writing the lane files\n'
  printf '  --slots    report where an entry may legally be placed, writing nothing\n'
}

# The checks live in one place and both this verb and `validate` reach them
# there, so a rule cannot hold for the gate and not for the repair.
plan::fix::lint() { # lint <mode> <zone>
  local linter="$PLAN_XP_LIBEXEC_ROOT/plan-lint"
  [ -x "$linter" ] || plan::helpers::die \
    "no plan-lint beside $PLAN_XP_LIBEXEC_ROOT; the record was not checked"
  "$linter" "$1" "$2"
}
