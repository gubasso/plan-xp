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

plan::cmd::epic() { # epic [--json] [--write] [<epic-id>] [<plan-dir>]
  local json=0 write=0
  local -a rest=()
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --json)
        json=1
        shift
        ;;
      --write)
        write=1
        shift
        ;;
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
    plan::epic::list "$json"
    return 0
  }
  plan::epic::resolve "$id"
  # One answer, three renderings. The flags select how it is written out and
  # never what is computed, which is what keeps the terminal, the pipe, and the
  # file in agreement.
  if [ "$write" -eq 1 ]; then
    # A file is a rendering of the same answer, so it carries the machine format
    # whether or not --json was also given: nothing consumes a drawing from a
    # path, and writing one would be a second shape to keep true.
    plan::epic::write "$id" "$(plan::epic::json "$id")"
  elif [ "$json" -eq 1 ]; then
    plan::epic::json "$id"
  else
    plan::epic::draw "$id"
  fi
}

plan::cmd::epic::usage() {
  printf 'usage: plan epic [--json] [<epic-id>] [PLAN_DIR]\n\n'
  printf '  <epic-id>  resolve that epic into its execution plan\n'
  printf '  (no id)    list the epic ids this record carries\n'
  printf '  --json     emit the same answer against share/schema/plan-epic.schema.json\n'
  printf '  --write    write that payload under the user cache and print its path\n\n'
  printf 'See also: plan epics, which rolls up every epic at once and names no\n'
  printf 'members. This verb answers about one; that one answers about all.\n'
}

plan::epic::note() { # note <location> <message>
  plan::helpers::warn "$1: $2"
}

# A bare invocation lists the ids rather than falling back to the rollup, which
# keeps the near-identical name a signpost instead of a trap.
plan::epic::list() { # list <json>
  local id slug first=1
  [ "${1:-0}" -eq 1 ] && printf '['
  while read -r id; do
    [ -n "$id" ] || continue
    slug="$(plan::record::epic_slug "$PLAN_ZONE_DIR" "$id")"
    if [ "${1:-0}" -eq 1 ]; then
      [ "$first" -eq 1 ] || printf ', '
      printf '{"id": "%s", "slug": "%s"}' "$id" "$(plan::render::json_escape "$slug")"
      first=0
    else
      printf '%s  %s\n' "$id" "$slug"
    fi
  done < <(plan::record::epic_ids "$PLAN_ZONE_DIR")
  [ "${1:-0}" -eq 1 ] && printf ']\n'
  return 0
}

# The answer, computed once into these. A rendering reads them and adds nothing,
# so the terminal and the payload cannot report different plans.
PLAN_EPIC_SLUG=""
PLAN_EPIC_CLOSED=0
PLAN_EPIC_TOTAL=0
PLAN_EPIC_OPEN=0
PLAN_EPIC_ELIGIBLE=()
PLAN_EPIC_BLOCKED=()

plan::epic::resolve() { # resolve <epic id>
  local id="$1"
  PLAN_EPIC_SLUG="$(plan::record::epic_slug "$PLAN_ZONE_DIR" "$id")"
  [ -n "$PLAN_EPIC_SLUG" ] || plan::helpers::die -c 2 \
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

  local stats
  stats="$(printf '%s\n' ${members[@]+"${members[@]}"} | plan::record::epic_points)"
  read -r PLAN_EPIC_CLOSED PLAN_EPIC_TOTAL PLAN_EPIC_OPEN <<<"$stats"

  # Ordered by the graph, then partitioned. Both groups keep that order, so an
  # entry's place is the edges' answer and not this verb's.
  local -a ordered=()
  mapfile -t ordered < <(plan::record::topo_order plan::epic::note)

  PLAN_EPIC_ELIGIBLE=()
  PLAN_EPIC_BLOCKED=()
  for entry in ${ordered[@]+"${ordered[@]}"}; do
    [ -n "${inplan[$entry]:-}" ] || continue
    plan::record::is_closed "$entry" && continue
    if plan::record::eligible "$entry"; then
      PLAN_EPIC_ELIGIBLE+=("$entry")
    else
      PLAN_EPIC_BLOCKED+=("$entry")
    fi
  done
}

plan::epic::draw() { # draw <epic id>
  local id="$1"
  printf '%s  %s   %s/%s pts   %s open\n' \
    "$id" "$PLAN_EPIC_SLUG" "$PLAN_EPIC_CLOSED" "$PLAN_EPIC_TOTAL" "$PLAN_EPIC_OPEN"
  plan::epic::group "$id" 'eligible now' ${PLAN_EPIC_ELIGIBLE[@]+"${PLAN_EPIC_ELIGIBLE[@]}"}
  plan::epic::group "$id" blocked ${PLAN_EPIC_BLOCKED[@]+"${PLAN_EPIC_BLOCKED[@]}"}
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

plan::epic::json_entry() { # json_entry <epic id> <entry id> <indent>
  local epic="$1" id="$2" pad="$3" story need first=1
  story="$(plan::record::story_path "$PLAN_ZONE_DIR" "$id")"

  printf '%s{\n' "$pad"
  printf '%s  "id": "%s",\n' "$pad" "$id"
  printf '%s  "slug": "%s",\n' "$pad" "$(plan::render::json_escape "${SLUG_OF[$id]:-}")"
  printf '%s  "type": "%s",\n' "$pad" "${TYPE_OF[$id]:-story}"
  printf '%s  "points": %s,\n' "$pad" "${POINTS_OF[$id]:-0}"
  printf '%s  "lane": "%s",\n' "$pad" "${LANE_OF[$id]}"
  printf '%s  "path": "%s",\n' "$pad" "$(plan::render::json_escape "${story#"$PLAN_PROJECT_ROOT/"}")"

  printf '%s  "needs": [' "$pad"
  for need in ${NEEDS_OF[$id]:-}; do
    plan::record::is_closed "$need" && continue
    [ "$first" -eq 1 ] || printf ', '
    printf '"%s"' "$need"
    first=0
  done
  printf '],\n'

  # null rather than an empty string: an entry serving no epic is a different
  # fact from one whose epic is unknown, and a consumer branching on it needs
  # the difference.
  if [ -n "${EPIC_OF[$id]:-}" ]; then
    printf '%s  "serves": "%s"' "$pad" "${EPIC_OF[$id]}"
  else
    printf '%s  "serves": null' "$pad"
  fi
  [ -z "${BLOCKED_OF[$id]:-}" ] || printf ',\n%s  "blocked_by_question": true' "$pad"
  printf '\n%s}' "$pad"
}

plan::epic::json_group() { # json_group <epic id> <id...>
  local epic="$1" id first=1
  shift
  [ "$#" -gt 0 ] || {
    printf '[]'
    return 0
  }
  printf '[\n'
  for id in "$@"; do
    [ "$first" -eq 1 ] || printf ',\n'
    plan::epic::json_entry "$epic" "$id" '    '
    first=0
  done
  printf '\n  ]'
}

plan::epic::json() { # json <epic id>
  local id="$1"
  printf '{\n'
  printf '  "id": "%s",\n' "$id"
  printf '  "slug": "%s",\n' "$(plan::render::json_escape "$PLAN_EPIC_SLUG")"
  printf '  "closed_points": %s,\n' "$PLAN_EPIC_CLOSED"
  printf '  "total_points": %s,\n' "$PLAN_EPIC_TOTAL"
  printf '  "open": %s,\n' "$PLAN_EPIC_OPEN"
  printf '  "eligible": '
  plan::epic::json_group "$id" ${PLAN_EPIC_ELIGIBLE[@]+"${PLAN_EPIC_ELIGIBLE[@]}"}
  printf ',\n  "blocked": '
  plan::epic::json_group "$id" ${PLAN_EPIC_BLOCKED[@]+"${PLAN_EPIC_BLOCKED[@]}"}
  printf '\n}\n'
}

# The cache path: XDG_CACHE_HOME, then the project the plan describes, so two
# projects on one machine do not overwrite each other's rendering.
#
# It is a cache and not a store, and four properties keep it one — each gated
# rather than asserted: it is rewritten on every call, read back by no verb,
# required by no check, and absent from every commit. A contributor who never
# produces one loses no capability, which is the test ADR-0028 argues against
# the charter's second-store no-go.
#
# The directory name carries the project's basename and a digest of its whole
# path. The basename alone names two projects the same the moment a machine
# holds `~/work/a/service` and `~/work/b/service`, and one of them would then be
# handed the other's rendering; the digest is what makes the name the project's
# rather than the directory's. `cksum` is POSIX, so this asks for no tool the
# base runtime does not already carry.
plan::epic::cache_path() { # cache_path <epic id>
  local base="${XDG_CACHE_HOME:-$HOME/.cache}/plan-xp"
  local digest
  digest="$(printf '%s' "$PLAN_PROJECT_ROOT" | cksum | cut -d' ' -f1)"
  printf '%s/%s-%s/epic-%s.json\n' \
    "$base" "$(basename "$PLAN_PROJECT_ROOT")" "$digest" "$1"
}

plan::epic::write() { # write <epic id> <payload>
  local path
  path="$(plan::epic::cache_path "$1")"
  mkdir -p "$(dirname "$path")" || plan::helpers::die \
    "cannot create $(dirname "$path")"
  printf '%s\n' "$2" >"$path"
  # The path on stdout and nothing else, so a caller that wanted a file gets the
  # one fact it did not already have.
  printf '%s\n' "$path"
}
