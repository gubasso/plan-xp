# shellcheck shell=bash
: 'desc: plan epic — resolve one epic into its execution plan'

# The plan is derived on every call and stored nowhere. Everything it reports is
# already in the record: the epic field selects, `needs` orders, `points` sums,
# and the lanes say what is done.
#
# Membership is searched from the entries and never read from the document, which
# is the one direction it runs. The order is the graph's under a filter, so the
# epic contributes selection and nothing else — an order chosen by kinship would
# be priority, and priority is a person's to state.
#
# A prerequisite serving another epic or none appears here, marked by what it
# serves. A plan that hid an entry the work waits on could not be executed.

plan::cmd::epic() { # epic [<epic-id>] [<plan-dir>]
  local -a rest=()
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --help)
        plan::cmd::epic::usage
        return 0
        ;;
      --*) plan::helpers::die -c 2 "epic: unknown option $1" ;;
      *)
        rest+=("$1")
        shift
        ;;
    esac
  done
  [ "${#rest[@]}" -le 2 ] || plan::helpers::die -c 2 \
    "epic takes at most one epic id and one plan directory"

  # A bare id is three digits; anything else is a directory. That keeps the two
  # positionals unambiguous without a flag, because an id and a path cannot be
  # mistaken for one another.
  local id="" zone=""
  local arg
  for arg in ${rest[@]+"${rest[@]}"}; do
    if [[ $arg =~ ^[0-9]{3}$ ]]; then id="$arg"; else zone="$arg"; fi
  done

  plan::core::resolve_zone "$zone"
  plan::record::scan "$PLAN_ZONE_DIR/lanes" plan::epic::note
  plan::record::scan_questions "$PLAN_ZONE_DIR/open-questions.md"

  [ -n "$id" ] || {
    plan::epic::list
    return 0
  }
  plan::epic::render "$id"
}

plan::cmd::epic::usage() {
  printf 'usage: plan epic [<epic-id>] [PLAN_DIR]\n\n'
  printf '  <epic-id>  resolve that epic into its execution plan\n'
  printf '  (no id)    list the epic ids this record carries\n\n'
  printf 'See also: plan epics, which rolls up every epic at once and names no\n'
  printf 'members. This verb answers about one; that one answers about all.\n'
}

plan::epic::note() { # note <location> <message>
  plan::helpers::warn "$1: $2"
}

# A bare invocation lists the ids rather than falling back to the rollup, which
# keeps the near-identical name a signpost instead of a trap.
plan::epic::list() {
  local id slug
  while read -r id; do
    [ -n "$id" ] || continue
    slug="$(plan::record::epic_slug "$PLAN_ZONE_DIR" "$id")"
    printf '%s  %s\n' "$id" "$slug"
  done < <(plan::record::epic_ids "$PLAN_ZONE_DIR")
}

plan::epic::render() { # render <epic id>
  local id="$1" slug
  slug="$(plan::record::epic_slug "$PLAN_ZONE_DIR" "$id")"
  [ -n "$slug" ] || plan::helpers::die -c 2 \
    "no epic $id in $PLAN_ZONE_DIR/epics"

  local -a members=()
  mapfile -t members < <(plan::record::epic_members "$id")

  # The members plus everything they wait on, transitively. Filtering to members
  # alone would produce a plan that cannot be executed.
  local -A inplan=()
  local entry
  for entry in ${members[@]+"${members[@]}"}; do
    plan::epic::close_over "$entry"
  done

  local stats closed total open
  stats="$(printf '%s\n' ${members[@]+"${members[@]}"} | plan::record::epic_points)"
  read -r closed total open <<<"$stats"
  printf '%s  %s   %s/%s pts   %s open\n' "$id" "$slug" "$closed" "$total" "$open"

  # Ordered by the graph, then partitioned. Both groups keep that order, so an
  # entry's place is the edges' answer and not this verb's.
  local -a ordered=()
  mapfile -t ordered < <(plan::record::topo_order plan::epic::note)

  local -a eligible=() blocked=()
  for entry in ${ordered[@]+"${ordered[@]}"}; do
    [ -n "${inplan[$entry]:-}" ] || continue
    plan::record::is_closed "$entry" && continue
    if plan::record::eligible "$entry"; then
      eligible+=("$entry")
    else
      blocked+=("$entry")
    fi
  done

  plan::epic::group "$id" 'eligible now' ${eligible[@]+"${eligible[@]}"}
  plan::epic::group "$id" blocked ${blocked[@]+"${blocked[@]}"}
}

# Depth-first over `needs`, marking everything reachable. A closed prerequisite
# is still part of the answer's shape but not of its work, and is dropped when
# the groups are built rather than here, so the closure stays a pure reachability
# question.
plan::epic::close_over() { # close_over <id>
  local id="$1" need
  [ -n "${LANE_OF[$id]:-}" ] || return 0
  [ -z "${inplan[$id]:-}" ] || return 0
  inplan[$id]=1
  for need in ${NEEDS_OF[$id]:-}; do
    plan::epic::close_over "$need"
  done
}

plan::epic::group() { # group <epic id> <heading> <id...>
  local epic="$1" heading="$2"
  shift 2
  [ "$#" -gt 0 ] || return 0

  printf '\n%s\n' "$heading"
  local id serves waiting need
  for id in "$@"; do
    # What each entry serves, so a prerequisite from outside is visible as such
    # rather than reading as a member.
    serves=""
    if [ "${EPIC_OF[$id]:-}" != "$epic" ]; then
      serves="${EPIC_OF[$id]:-none}"
      [ "$serves" = none ] && serves='serves no epic' || serves="serves $serves"
    fi

    waiting=""
    for need in ${NEEDS_OF[$id]:-}; do
      plan::record::is_closed "$need" || waiting="${waiting:+$waiting }$need"
    done
    [ -z "${BLOCKED_OF[$id]:-}" ] || waiting="${waiting:+$waiting }an open question"

    # Relative to the project root, so the line reads the same from anywhere
    # inside the project and names a path a reader can open from its top.
    local story
    story="$(plan::record::story_path "$PLAN_ZONE_DIR" "$id")"
    printf '  %s  %s  %s  %s  %s' \
      "$id" "${TYPE_OF[$id]:-story}" "${POINTS_OF[$id]:-0}" \
      "${LANE_OF[$id]}" "${story#"$PLAN_PROJECT_ROOT/"}"
    [ -z "$waiting" ] || printf '  needs %s' "$waiting"
    [ -z "$serves" ] || printf '  [%s]' "$serves"
    printf '\n'
  done
}
